#!/bin/sh
# Keeps LG Developer Mode from expiring. Unofficial method, as used by webosbrew's devmode-reset.sh.
#   sh tools/renew-devmode.sh token       read the token from the TV (TV on, Key Server set up)
#   sh tools/renew-devmode.sh             renew now
#   sh tools/renew-devmode.sh schedule    renew every day at 12:00
#   sh tools/renew-devmode.sh unschedule  stop
set -eu
DIR="$HOME/.config/tv-home"   # outside the repo: the token must never be committed
TOKEN_FILE="$DIR/devmode-token"
LABEL="com.example.tvhome.renew"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"

fail() {
  echo "$1" >&2
  command -v osascript >/dev/null && osascript -e "display notification \"$1\" with title \"TV Home\"" || true
  exit 1
}

case "${1:-renew}" in
  token)
    # the CLI prints an [Info] line too, so keep only the line that looks like a token
    token=$(ares-novacom -d "${TV_NAME:-tv}" --run "cat /var/luna/preferences/devmode_enabled" |
      tr -d '\r' | grep -E '^[A-Za-z0-9]{20,}$' | head -n 1) || fail "No token read. Is the TV on with Developer Mode on?"
    umask 077
    mkdir -p "$DIR"
    printf '%s\n' "$token" > "$TOKEN_FILE"
    echo "Token saved to $TOKEN_FILE"
    ;;
  renew)
    [ -s "$TOKEN_FILE" ] || fail "No saved token. Run: sh tools/renew-devmode.sh token"
    # passed on stdin so the token does not show in the process list
    reply=$(printf 'data-urlencode = "sessionToken=%s"\n' "$(cat "$TOKEN_FILE")" |
      curl -sS --max-time 20 -G -K - https://developer.lge.com/secure/ResetDevModeSession.dev) ||
      fail "Developer Mode renewal could not reach LG"
    case "$reply" in
      *'"result":"success"'*) echo "$(date '+%F %T') renewed" ;;
      *) echo "$reply" >&2; fail "Developer Mode renewal failed. Check the TV." ;;
    esac
    ;;
  schedule)
    [ -s "$TOKEN_FILE" ] || fail "Get the token first: sh tools/renew-devmode.sh token"
    # a copy, because macOS may block background jobs from reading ~/Documents
    cp "$0" "$DIR/renew-devmode.sh"
    mkdir -p "$(dirname "$PLIST")"
    cat > "$PLIST" <<PLISTEND
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>$LABEL</string>
  <key>ProgramArguments</key><array><string>/bin/sh</string><string>$DIR/renew-devmode.sh</string></array>
  <key>StartCalendarInterval</key><dict><key>Hour</key><integer>12</integer><key>Minute</key><integer>0</integer></dict>
  <key>StandardOutPath</key><string>$DIR/renew.log</string>
  <key>StandardErrorPath</key><string>$DIR/renew.log</string>
</dict></plist>
PLISTEND
    launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null || true
    launchctl bootstrap "gui/$(id -u)" "$PLIST"
    echo "Scheduled daily at 12:00. Log: $DIR/renew.log"
    ;;
  unschedule)
    launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null || true
    rm -f "$PLIST"
    echo "Schedule removed"
    ;;
  *) fail "Use: token, renew, schedule or unschedule" ;;
esac
