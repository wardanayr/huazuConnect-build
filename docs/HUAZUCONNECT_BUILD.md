# huazuConnect build

This private build keeps the DeskMCP runtime and installer file names internally so existing data, updates and uninstall behavior remain compatible. Visible control-panel, installer and tray branding use **huazuConnect** and the supplied icon.

The GitHub Actions workflow builds an unsigned Windows x64 installer and publishes it as an Actions artifact. It runs compile, typecheck and the stable fast test group before packaging.

The upstream release script normally refuses packaging when npm reports any audit findings. The current dependency tree still contains findings with no automatic fix, including transitive packages used by `@wonderwhy-er/desktop-commander`. This workflow passes `-AllowAuditFindings` explicitly for this unsigned test build and prints the audit result in the job log. A signed production release should resolve or formally review those findings first.
