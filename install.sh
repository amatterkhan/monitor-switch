#!/bin/bash
set -eu
cd "$(dirname "$0")"
case "${1:-}" in
    ""|check) ;;
    *) echo "Usage: ./install.sh [check]" >&2; exit 2 ;;
esac
dir="/Applications/Monitor Switch"
label=local.monitor-switch.easy
domain="gui/$(id -u)"
plist="$HOME/Library/LaunchAgents/$label.plist"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
/opt/homebrew/bin/m1ddc display list > "$tmp/display.local"
[[ $(grep -c '^\[' "$tmp/display.local") == 1 ]] && grep -q 'Mi monitor' "$tmp/display.local" || {
    echo "Expected one Mi monitor. Check m1ddc display list." >&2
    exit 1
}
cp src/to-work.sh "$tmp/"
bash "$tmp/to-work.sh" check || {
    echo "Could not verify DP 1. Check m1ddc get input." >&2
    exit 1
}
clang -Wall src/easy.c -framework IOKit -framework CoreFoundation -o "$tmp/EasySwitch"
cat > "$tmp/agent.plist" <<PLIST
<plist version="1.0"><dict>
<key>Label</key><string>$label</string>
<key>ProgramArguments</key><array><string>$dir/EasySwitch</string></array>
<key>KeepAlive</key><true/>
<key>StandardOutPath</key><string>$HOME/Library/Logs/$label.log</string>
</dict></plist>
PLIST
plutil -lint "$tmp/agent.plist"
if [[ ${1:-} == check ]]; then
    echo "Checks passed. No service installed."
    exit 0
fi
mkdir -p "$dir" "$HOME/Library/LaunchAgents"
if launchctl print "$domain/$label" >/dev/null 2>&1; then
    launchctl bootout "$domain/$label"
fi
cp "$tmp/display.local" src/to-work.sh src/easy.c MacBook.command "$dir/"
install -m 755 "$tmp/EasySwitch" "$dir/EasySwitch"
cp "$tmp/agent.plist" "$plist"
launchctl bootstrap "$domain" "$plist"
