#!/bin/bash
# Install Claude Code custom status line
set -e

CLAUDE_DIR="$HOME/.claude"
SETTINGS="$CLAUDE_DIR/settings.json"

# Copy statusline script
cp statusline.sh "$CLAUDE_DIR/statusline.sh"
chmod +x "$CLAUDE_DIR/statusline.sh"
echo "Copied statusline.sh to $CLAUDE_DIR/"

# Add statusLine config to settings.json if not present
if [ -f "$SETTINGS" ]; then
  if grep -q '"statusLine"' "$SETTINGS"; then
    echo "statusLine already configured in $SETTINGS — skipping"
  else
    # Add statusLine to existing settings
    TMP=$(mktemp)
    jq '. + {"statusLine":{"type":"command","command":"~/.claude/statusline.sh","refreshInterval":5}}' "$SETTINGS" > "$TMP" && mv "$TMP" "$SETTINGS"
    echo "Added statusLine config to $SETTINGS"
  fi
else
  cp settings.example.json "$SETTINGS"
  echo "Created $SETTINGS from example"
fi

echo "Done! Restart Claude Code to see the status line."
