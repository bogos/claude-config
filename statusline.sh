#!/bin/bash
# Claude Code Custom Status Line
# https://github.com/bogos/claude-config
#
# Shows: folder (branch) | cost | tokens in/out | context bar | rate limits ... time | session | model
# Install: cp statusline.sh ~/.claude/statusline.sh && chmod +x ~/.claude/statusline.sh

export LANG=en_US.UTF-8
export LC_ALL=en_US.UTF-8
input=$(cat)

# Parse JSON
MODEL=$(echo "$input" | jq -r '.model.display_name')
PCT=$(echo "$input" | jq -r '.context_window.used_percentage // 0' | cut -d. -f1)
COST=$(echo "$input" | jq -r '.cost.total_cost_usd // 0')
IN_TOK=$(echo "$input" | jq -r '.context_window.total_input_tokens // 0')
OUT_TOK=$(echo "$input" | jq -r '.context_window.total_output_tokens // 0')
CTX_SIZE=$(echo "$input" | jq -r '.context_window.context_window_size // 0')
DURATION_MS=$(echo "$input" | jq -r '.cost.total_duration_ms // 0')
RL5_PCT=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // 0' | cut -d. -f1)
RL7_PCT=$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage // 0' | cut -d. -f1)
BRANCH=$(git branch --show-current 2>/dev/null || echo "-")
FOLDER=$(echo "$input" | jq -r '.workspace.current_dir' | xargs basename)
SESSION_ID=$(echo "$input" | jq -r '.session_id // empty')
SHORT_SID="${SESSION_ID:0:13}"

# Git modified/staged counts
MODIFIED=$(git diff --numstat 2>/dev/null | wc -l | tr -d ' ')
STAGED=$(git diff --cached --numstat 2>/dev/null | wc -l | tr -d ' ')

# Format tokens as K
IN_K=$((IN_TOK / 1000))
OUT_K=$((OUT_TOK / 1000))
CTX_K=$((CTX_SIZE / 1000))

# Format duration
TOTAL_SECS=$((DURATION_MS / 1000))
HOURS=$((TOTAL_SECS / 3600))
MINS=$(( (TOTAL_SECS % 3600) / 60 ))
if [ "$HOURS" -gt 0 ]; then
  TIME="${HOURS}h${MINS}m"
else
  TIME="${MINS}m"
fi

# Git status string
GIT_CHANGES=""
[ "$STAGED" -gt 0 ] && GIT_CHANGES="+${STAGED}"
[ "$MODIFIED" -gt 0 ] && GIT_CHANGES="${GIT_CHANGES}~${MODIFIED}"

# Context progress bar (12 blocks)
FILLED=$((PCT * 12 / 100))
EMPTY=$((12 - FILLED))
BAR=""
for ((i=0; i<FILLED; i++)); do BAR+="▓"; done
for ((i=0; i<EMPTY; i++)); do BAR+="░"; done

# Colors
RESET='\033[0m'
DIM='\033[2m'
GREEN='\033[32m'
RED='\033[31m'
YELLOW='\033[33m'
MAGENTA='\033[35m'

# Context bar color (green < 50%, yellow < 75%, red >= 75%)
if [ "$PCT" -ge 75 ]; then COLOR='\033[31m'
elif [ "$PCT" -ge 50 ]; then COLOR='\033[33m'
else COLOR='\033[32m'; fi

# Rate limit colors
if [ "$RL5_PCT" -ge 75 ]; then RL5_COLOR='\033[31m'
elif [ "$RL5_PCT" -ge 50 ]; then RL5_COLOR='\033[33m'
else RL5_COLOR='\033[32m'; fi

if [ "$RL7_PCT" -ge 75 ]; then RL7_COLOR='\033[31m'
elif [ "$RL7_PCT" -ge 50 ]; then RL7_COLOR='\033[33m'
else RL7_COLOR='\033[32m'; fi

# Build git section: folder (branch) [+staged ~modified]
GIT_SECTION="${FOLDER} ${MAGENTA}(${BRANCH})${RESET}"
GIT_PLAIN="${FOLDER} (${BRANCH})"
[ -n "$GIT_CHANGES" ] && { GIT_SECTION="${GIT_SECTION} ${YELLOW}${GIT_CHANGES}${RESET}"; GIT_PLAIN="${GIT_PLAIN} ${GIT_CHANGES}"; }

# Right side: time | session | model
RIGHT_PLAIN="${TIME} | ${SHORT_SID} | ${MODEL}"
RIGHT="${DIM}${TIME} | ${SHORT_SID} | ${MODEL}${RESET}"

# Left side plain (for padding calc, arrows count as 1 char wide)
LEFT_PLAIN=$(printf "%s | \$%.2f | X%dK X%dK %dK | %s %d%% | 5h:%d%% | 7d:%d%%" "$GIT_PLAIN" "$COST" "$IN_K" "$OUT_K" "$CTX_K" "XXXXXXXXXXXX" "$PCT" "$RL5_PCT" "$RL7_PCT")

# Detect terminal width via pts devices (tput/COLUMNS don't work in statusline context)
COLS=0
for pts in /dev/pts/[0-9]*; do
  W=$(stty size < "$pts" 2>/dev/null | awk '{print $2}')
  if [ -n "$W" ] && [ "$W" -gt "$COLS" ] 2>/dev/null; then
    COLS=$W
  fi
done
[ "$COLS" -eq 0 ] && COLS=150

# Padding to push right side to the edge
USABLE=$((COLS - 4))
GAP=$((USABLE - ${#LEFT_PLAIN} - ${#RIGHT_PLAIN}))
[ "$GAP" -lt 1 ] && GAP=1
PADDING=$(printf '%*s' $GAP)

printf "${GIT_SECTION} | \$%.2f | ${GREEN}↑${RESET}%dK ${RED}↓${RESET}%dK %dK | ${COLOR}${BAR} %d%%${RESET} | ${RL5_COLOR}5h:%d%%${RESET} | ${RL7_COLOR}7d:%d%%${RESET}${PADDING}${RIGHT}\n" "$COST" "$IN_K" "$OUT_K" "$CTX_K" "$PCT" "$RL5_PCT" "$RL7_PCT"
