# claude-config

Custom configurations for [Claude Code](https://docs.anthropic.com/en/docs/claude-code).

## Status Line

A custom status line that shows useful session info at a glance.

```
xfit360 (main) | $4.50 | ↑13K ↓30K 1000K | ▓░░░░░░░░░░░ 8% | 5h:5% | 7d:26%     31m | 0ac6b99d-9a63 | Opus 4.6 (1M context)
```

### What it shows

| Section | Description |
|---------|-------------|
| `xfit360 (main)` | Working directory and git branch (purple) |
| `+N ~N` | Staged (+) and modified (~) files (yellow, when present) |
| `$4.50` | Session cost in USD |
| `↑13K ↓30K` | Input (green) and output (red) tokens |
| `1000K` | Context window size |
| `▓░░░░░░░░░░░ 8%` | Context usage bar (green/yellow/red) |
| `5h:5%` | 5-hour rate limit usage (green/yellow/red) |
| `7d:26%` | 7-day rate limit usage (green/yellow/red) |
| `31m` | Session duration |
| `0ac6b99d-9a63` | Session ID (first 13 chars) |
| `Opus 4.6 (1M context)` | Current model |

### Color coding

- **Context bar & rate limits**: green (< 50%) / yellow (< 75%) / red (>= 75%)
- **Git branch**: purple
- **Git changes**: yellow
- **Input tokens arrow**: green (↑)
- **Output tokens arrow**: red (↓)
- **Right side** (time, session, model): dimmed

### Requirements

- `jq` — for parsing JSON input
- `git` — for branch and status info

### Install

```bash
git clone https://github.com/bogos/claude-config.git
cd claude-config
bash install.sh
```

Or manually:

```bash
cp statusline.sh ~/.claude/statusline.sh
chmod +x ~/.claude/statusline.sh
```

Then add to `~/.claude/settings.json`:

```json
{
  "statusLine": {
    "type": "command",
    "command": "~/.claude/statusline.sh",
    "refreshInterval": 5
  }
}
```

Restart Claude Code to see the status line.

## License

MIT
