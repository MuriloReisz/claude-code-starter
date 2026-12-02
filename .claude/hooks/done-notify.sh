#!/bin/bash
# Stop hook: a desktop notification when Claude finishes and is waiting for you.
# macOS: Notification Centre. Linux: notify-send if installed. Otherwise a terminal bell.
cat >/dev/null   # the hook gets JSON on stdin; this one doesn't need it
project=$(basename -- "${CLAUDE_PROJECT_DIR:-$PWD}")
msg="Claude is done in $project and waiting for you."
if command -v osascript >/dev/null; then
  # The message goes in as an argument, never inside the script text, so a folder name with quotes can't run code.
  osascript -e 'on run argv' -e 'display notification (item 1 of argv) with title "Claude Code" sound name "Glass"' -e 'end run' "$msg" >/dev/null 2>&1
elif command -v notify-send >/dev/null; then
  notify-send "Claude Code" "$msg"
else
  printf '\a' >/dev/tty 2>/dev/null
fi
exit 0
