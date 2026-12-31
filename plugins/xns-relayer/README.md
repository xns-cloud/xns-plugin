# XNS Relayer MCP

23 tools that let Claude Code set up and manage an XNS Relayer on your machine and work with the files
stored through it. The Relayer is the gateway between your machine and
[XNS](https://xns.tech), our S3-compatible cloud storage.

You can ask Claude to:

- set up XNS storage: check the machine, install the Relayer, link it to your account and test it
- look after the Relayer: health, settings, restarts and configuration backups
- work with your files: list, read, upload, delete, create a bucket and make a time-limited link

The plugin starts `npx @xns-cloud/relayer-mcp@latest`, so each new session has the latest release. It
needs Docker and Node.js 24 or newer. The package's
[README](https://github.com/xns-cloud/relayer-mcp#readme) describes every tool.

[Documentation](https://xns.tech/docs/mcp) · [Privacy policy](https://xns.tech/privacy-policy) ·
[Terms of service](https://xns.tech/tos)
