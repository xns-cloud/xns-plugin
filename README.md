# XNS for Claude Code

[XNS](https://xns.tech) is S3-compatible cloud storage for AI agents, apps and backups. This plugin
gives Claude Code the tools to set it up on your machine and to work with the files you store there.

## Install

In a terminal:

```bash
claude plugin marketplace add xns-cloud/xns-plugin
claude plugin install xns-relayer@xns
```

Start a new Claude Code session and say: set up XNS storage

## What you need

- [Docker](https://docs.docker.com/get-started/get-docker/), which runs the Relayer, the gateway
  between your machine and XNS
- [Node.js 24](https://nodejs.org/en/download) or newer, which runs the tools
- [git](https://git-scm.com/downloads), which Claude Code fetches the plugin with

## What you get

`xns-relayer` runs the [XNS Relayer MCP](https://github.com/xns-cloud/relayer-mcp), 23 tools that
install the Relayer, link it to your account, check and change its settings, and list, read, upload
and share your files. Details are in [plugins/xns-relayer](./plugins/xns-relayer/README.md) and in
the [documentation](https://xns.tech/docs/mcp).

To update the plugin, run `claude plugin update xns-relayer@xns`. The tools update by themselves: each
new session starts the latest release.

## Support

Open an issue at <https://github.com/xns-cloud/xns-plugin/issues>, or write to support@xns.tech. That
address takes security reports too.

## License

Apache-2.0 © SCP Corp. See [LICENSE](./LICENSE).
