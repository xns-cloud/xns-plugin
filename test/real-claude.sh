#!/usr/bin/env bash
# Adds this list and installs the plugin with the real Claude Code, from the files in this folder.
# Claude Code gets an empty profile of its own, and git finds a local copy at this repo's GitHub
# addresses, so nothing is read from GitHub and your own Claude Code is not touched.
#
#   bash test/real-claude.sh          runs the check and removes what it made
#   bash test/real-claude.sh --keep   leaves the profile in place and prints how to use it
set -euo pipefail

CLAUDE_CODE=2.1.358
ROOT=$(cd "$(dirname "$0")/.." && pwd)
KEEP=no
[ "${1:-}" != --keep ] || KEEP=yes

WORK=$(mktemp -d)
finish() {
  local code=$?
  if [ "$KEEP" = yes ]; then
    printf '\nThe profile is still there. To use it, run these in a new shell:\n  . %s/env.sh\n  claude plugin list\nTo remove it:\n  rm -rf %s\n' "$WORK" "$WORK"
  else
    rm -rf "$WORK"
  fi
  exit "$code"
}
trap finish EXIT

# The local copy: the files as they are now, committed or not, in a repo of its own.
COPY="$WORK/github/xns-plugin.git"
mkdir -p "$COPY" "$WORK/profile" "$WORK/home" "$WORK/bin"
git -C "$ROOT" ls-files -z --cached --others --exclude-standard |
  while IFS= read -r -d '' file; do
    [ -e "$ROOT/$file" ] || continue
    mkdir -p "$COPY/$(dirname "$file")"
    cp "$ROOT/$file" "$COPY/$file"
  done
git -C "$COPY" init --quiet --initial-branch=main
git -C "$COPY" add --all
git -C "$COPY" -c user.name=test -c user.email=test@example.invalid commit --quiet --message=files

# Claude Code asks GitHub over SSH whether you have a key there. This ssh answers no, offline.
printf '#!/bin/sh\nexit 255\n' >"$WORK/bin/ssh"
chmod +x "$WORK/bin/ssh"

cat >"$WORK/env.sh" <<EOF
export HOME='$WORK/home' CLAUDE_CONFIG_DIR='$WORK/profile' DISABLE_AUTOUPDATER=1
export PATH='$WORK/bin:$WORK/claude/node_modules/.bin':"\$PATH"
export GIT_TERMINAL_PROMPT=0 GIT_CONFIG_COUNT=2
export GIT_CONFIG_KEY_0='url.file://$WORK/github/.insteadOf' GIT_CONFIG_VALUE_0='https://github.com/xns-cloud/'
export GIT_CONFIG_KEY_1='url.file://$WORK/github/.insteadOf' GIT_CONFIG_VALUE_1='git@github.com:xns-cloud/'
EOF
# shellcheck source=/dev/null
. "$WORK/env.sh"

case "$(claude --version 2>/dev/null || true)" in
  "$CLAUDE_CODE "*) ;;
  *) npm install --silent --no-fund --no-audit --prefix "$WORK/claude" "@anthropic-ai/claude-code@$CLAUDE_CODE" ;;
esac
hash -r
echo "Claude Code $(claude --version)"

cd "$WORK/home"
claude plugin marketplace add xns-cloud/xns-plugin </dev/null
claude plugin install xns-relayer@xns </dev/null
claude plugin list --json </dev/null >"$WORK/plugins.json"

node - "$WORK/plugins.json" <<'EOF'
const assert = require('node:assert/strict');
const { readFileSync } = require('node:fs');
const plugins = JSON.parse(readFileSync(process.argv[2], 'utf8'));
const ours = plugins.filter(({ id }) => id.startsWith('xns'));
assert.deepEqual(
  ours.map(({ id, version, scope, enabled, mcpServers }) => ({ id, version, scope, enabled, mcpServers })),
  [
    {
      id: 'xns-relayer@xns',
      version: '1.0.0',
      scope: 'user',
      enabled: true,
      mcpServers: { 'xns-relayer': { command: 'npx', args: ['@xns-cloud/relayer-mcp@latest'] } },
    },
  ],
);
console.log('xns-relayer@xns 1.0.0 is installed and on, with the command npx @xns-cloud/relayer-mcp@latest');
EOF
