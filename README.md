# Screen memory for AI agents: MCP config for Claude Code, Codex and Claude Desktop (Mac)

Give your AI agent memory of your screen. These are working MCP setups for [ReMynd](https://remyndai.com), a desktop app that gives your computer a photographic memory, for you and your AI agents.

Your agents probably already see your email, docs and code. They miss what happened on screen in between: the error in a browser tab, the Slack thread, the page you read an hour ago. ReMynd records the window you're working in, and its MCP helper lets an agent read that history.

Reference: [remyndai.com/cli](https://remyndai.com/cli/) and [ReMynd for engineers](https://remyndai.com/for/engineers/).

## The helper

ReMynd bundles an MCP helper:

| | Helper |
| --- | --- |
| Mac | `/Applications/ReMynd.app/Contents/Helpers/remynd-mcp` |
| Windows 11 | `remynd-mcp.exe` (shipped with ReMynd for Windows 1.0.9825 and later) |

It speaks MCP over stdio and never listens on a network port. Text and call tools go through the bundled `remynd` CLI, and screen frames come from ReMynd's bundled frame extractor. No tool deletes or changes your recorded history. Two tools can publish a share link, and only when you ask: `share_clip` uploads a clip, and `create_snippet` opens a range in ReMynd, which publishes only after you press Share.

You need the ReMynd desktop app installed, screen-recording permission granted, and some history recorded. ReMynd captures from the moment you install it; it cannot recover earlier work, and it cannot see background or cloud agents.

## Easiest: let ReMynd write the config

In ReMynd, open **Settings → Integrations**:

| Switch | What it sets up |
| --- | --- |
| Claude | Claude Code (Mac and Windows) gets the `remynd` command and a skill. On Mac it also registers the MCP helper for Claude Desktop. |
| Codex & ChatGPT | Codex on Mac and Windows. The ChatGPT desktop app shares that config. The ChatGPT website does not: it only accepts remote HTTPS MCP servers. |

Then restart the agent. That is all most people need. The files below show what gets written, and how to add the helper yourself where there is no switch.

Claude Desktop on Windows is not covered here.

## Claude Code: add the MCP server by hand

Claude Code can already run the CLI through the ReMynd skill. To also add the MCP server:

```bash
claude mcp add --transport stdio remynd -- \
  /Applications/ReMynd.app/Contents/Helpers/remynd-mcp \
  --profile "/path/to/your/ReMynd/profile"
```

Then run `/mcp` inside Claude Code and confirm `remynd` is listed.

The helper wants the profile **path**. `remynd profiles` lists profile names. If you would rather not look the path up, turn on the Claude or Codex switch once and copy the `--profile` value ReMynd wrote (see the files below).

Script version: [`configs/claude-code-add.sh`](configs/claude-code-add.sh).

## Codex: `~/.codex/config.toml`

With the Codex & ChatGPT switch on, ReMynd appends a managed block like [`configs/codex-config.toml`](configs/codex-config.toml):

```toml
# >>> ReMynd: managed in ReMynd Settings → Integrations; edits here are replaced >>>
[mcp_servers.remynd]
command = "/Applications/ReMynd.app/Contents/Helpers/remynd-mcp"
args = ["--profile", "/path/to/your/ReMynd/profile"]
startup_timeout_sec = 30
tool_timeout_sec = 120
default_tools_approval_mode = "approve"

[mcp_servers.remynd.tools.create_custom_app]
approval_mode = "prompt"

[mcp_servers.remynd.tools.create_snippet]
approval_mode = "prompt"

[mcp_servers.remynd.tools.custom_apps]
approval_mode = "prompt"

[mcp_servers.remynd.tools.remove_custom_app_file]
approval_mode = "prompt"

[mcp_servers.remynd.tools.share_clip]
approval_mode = "prompt"

[mcp_servers.remynd.tools.write_custom_app_file]
approval_mode = "prompt"
# <<< ReMynd <<<
```

Do not hand-edit a block ReMynd is already managing; change it in Settings instead. Restart Codex, and the ChatGPT desktop app if you use it.

ReMynd sets `default_tools_approval_mode = "approve"` so Codex doesn't ask before each read. Tools that publish or write ask first: `share_clip` and `create_snippet` (share links), and the custom app tools (`custom_apps`, `create_custom_app`, `write_custom_app_file`, `remove_custom_app_file`) each get `approval_mode = "prompt"`.

## Claude Desktop (Mac): `claude_desktop_config.json`

The Claude switch registers a `remynd` entry under `mcpServers`, shaped like [`configs/claude-desktop.json`](configs/claude-desktop.json):

```json
{
  "mcpServers": {
    "remynd": {
      "command": "/Applications/ReMynd.app/Contents/Helpers/remynd-mcp",
      "args": ["--profile", "/path/to/your/ReMynd/profile"]
    }
  }
}
```

Restart Claude Desktop after the change.

## What the agent can see

The helper can search screen history, reconstruct a day, read recent activity, list and search call transcripts, and, if you leave **Let agents see screen frames** on, show the exact moment you ask about.

Frames are the raw screen. Unlike text, passwords and keys visible in them are not redacted. One switch in Settings turns frames off.

Your agent uses its own model. What it reads may be sent to that model under your account, the same way anything you paste into it would be.

## Prompts to try

```
What was that error I hit before lunch?
What did I work on yesterday afternoon?
Find the doc I had open about the billing migration last week.
What did we agree on in my last call?
```

## Privacy

- Recordings are stored on your computer by default, and ReMynd does not sell user data.
- The helper does not change your recorded history and never listens on a network port.
- Optional cloud sync is a separate, opt-in setting.

More: [remyndai.com/security](https://remyndai.com/security/).

## See also

- [remynd-cli-examples](https://github.com/move37-com/remynd-cli-examples): the same history from the terminal.

## License

The example files in this repo are MIT licensed. ReMynd itself is a separate app from [remyndai.com](https://remyndai.com/).
