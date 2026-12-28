#!/bin/bash
set -eu
cd "$(dirname "$0")"
dir="/Applications/Monitor Switch"
label=local.monitor-switch.easy
domain="gui/$(id -u)"
plist="$HOME/Library/LaunchAgents/$label.plist"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
/opt/homebrew/bin/m1ddc display list > "$tmp/display.local"
[[ $(grep -c '^\[' "$tmp/display.local") == 1 ]] && grep -q 'Mi monitor' "$tmp/display.local" || exit 1
cp to-work.sh "$tmp/"
bash "$tmp/to-work.sh" check
clang -Wall easy.c -framework IOKit -framework CoreFoundation -o "$tmp/EasySwitch"
cat > "$tmp/agent.plist" <<PLIST
<plist version="1.0"><dict>
<key>Label</key><string>$label</string>
<key>ProgramArguments</key><array><string>$dir/EasySwitch</string></array>
<key>KeepAlive</key><true/>
<key>StandardOutPath</key><string>$HOME/Library/Logs/$label.log</string>
</dict></plist>
PLIST
plutil -lint "$tmp/agent.plist"
[[ ${1:-} == check ]] && exit 0
mkdir -p "$dir" "$HOME/Library/LaunchAgents"
if launchctl print "$domain/$label" >/dev/null 2>&1; then
    launchctl bootout "$domain/$label"
fi
cp "$tmp/display.local" to-work.sh easy.c MacBook.command "$dir/"
install -m 755 "$tmp/EasySwitch" "$dir/EasySwitch"
cp "$tmp/agent.plist" "$plist"
launchctl bootstrap "$domain" "$plist"
