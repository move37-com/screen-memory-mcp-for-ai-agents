#!/usr/bin/env bash
# Add ReMynd's bundled MCP helper to Claude Code (Mac).
# Usage: ./claude-code-add.sh "/path/to/your/ReMynd/profile"
# Tip: turn on the Claude or Codex switch in ReMynd Settings > Integrations once,
# then copy the --profile value it wrote into ~/.codex/config.toml or
# ~/Library/Application Support/Claude/claude_desktop_config.json.
set -euo pipefail
profile="${1:?usage: claude-code-add.sh /path/to/your/ReMynd/profile}"
helper="/Applications/ReMynd.app/Contents/Helpers/remynd-mcp"
[[ -x "$helper" ]] || { echo "ReMynd helper not found at $helper. Install ReMynd from https://remyndai.com/" >&2; exit 1; }
claude mcp add --transport stdio remynd -- "$helper" --profile "$profile"
echo "Added. Open Claude Code and run /mcp to confirm remynd is listed."
