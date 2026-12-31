// Checks the files Claude Code reads from this repo. Run: node --test "test/*.test.mjs"
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const read = (file) => readFileSync(path.join(ROOT, file), 'utf8');
const json = (file) => JSON.parse(read(file));

const LIST = '.claude-plugin/marketplace.json';
const PLUGIN = 'plugins/xns-relayer/.claude-plugin/plugin.json';
const SERVER = 'plugins/xns-relayer/.mcp.json';
const DESCRIPTION =
  'XNS Relayer MCP: 23 tools that set up and manage an XNS Relayer on your machine and work with the files stored through it.';

test('the list holds one plugin, xns-relayer', () => {
  assert.deepEqual(json(LIST), {
    name: 'xns',
    owner: { name: 'SCP Corp', url: 'https://xns.tech' },
    description: 'XNS cloud storage for Claude Code.',
    plugins: [{ name: 'xns-relayer', source: './plugins/xns-relayer', description: DESCRIPTION }],
  });
});

test('the plugin describes itself', () => {
  const { version, ...rest } = json(PLUGIN);
  assert.equal(typeof version, 'string');
  assert.deepEqual(rest, {
    name: 'xns-relayer',
    displayName: 'XNS Relayer MCP',
    description: DESCRIPTION,
    author: { name: 'SCP Corp', url: 'https://xns.tech' },
    homepage: 'https://xns.tech/start',
    repository: 'https://github.com/xns-cloud/xns-plugin',
    license: 'Apache-2.0',
    documentationUrl: 'https://xns.tech/docs/mcp',
    privacyPolicyUrl: 'https://xns.tech/privacy-policy',
    termsOfServiceUrl: 'https://xns.tech/tos',
  });
});

// Claude Code reads the plugin's own version first, so a second one in the list could only disagree.
test('the version is in plugin.json alone and is the top one in the change log', () => {
  const top = read('CHANGELOG.md').match(/^## \[([^\]]+)\] - \d{4}-\d{2}-\d{2}$/m);
  assert.ok(top, 'CHANGELOG.md has no "## [version] - date" heading');
  assert.equal(top[1], '1.0.0');
  assert.equal(json(PLUGIN).version, top[1]);
  for (const entry of json(LIST).plugins) {
    assert.ok(!('version' in entry), `${entry.name} has a version in ${LIST}`);
  }
});

// Claude Code loads a server once when two entries have the same command and arguments. The line we
// give people who add the server by hand has no -y, so an extra argument here would start it twice.
test('the server starts with the same command as the one people add by hand', () => {
  const servers = json(SERVER).mcpServers;
  for (const [name, { args }] of Object.entries(servers)) {
    assert.ok(!args.includes('-y') && !args.includes('--yes'), `${name} passes ${args.join(' ')}`);
  }
  assert.deepEqual(json(SERVER), {
    mcpServers: { 'xns-relayer': { command: 'npx', args: ['@xns-cloud/relayer-mcp@latest'] } },
  });
});
