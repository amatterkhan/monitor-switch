#!/bin/bash
set -eu
export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"
echo "MX Keys S • Work MacBook → Personal Mac (DP 1)"
echo "Press Return to test Bluetooth only, or enter auto for switching."
read -rp "Mode [test] " mode
if [[ "$mode" == auto ]]; then
  command -v m1ddc >/dev/null || { echo "Install m1ddc first with brew install m1ddc"; exit 1; }
  screens=$(m1ddc display list)
  echo "$screens"
  [[ $(grep -c '^\[' <<< "$screens") == 1 && "$screens" == *"Mi monitor"* ]] || { echo "Couldn't identify a single external Mi monitor."; exit 1; }
  [[ $(m1ddc get input) == 17 ]] || { echo "Unable to confirm HDMI 1. Check the HDMI connection and DDC support."; exit 1; }
  echo "Automatic switching active. Keyboard power loss can also trigger a switch."
fi
echo "Waiting for MX Keys S on Bluetooth. Control-C stops this utility."
linked=0
misses=0
while true; do
  devices=$(hidutil list)
  if grep -Eiq 'Bluetooth.*MX[ _-]*Keys[ _-]*S' <<< "$devices"; then
    if (( !linked )); then echo "MX Keys S connected"; fi
    linked=1
    misses=0
  elif (( linked )); then
    misses=$((misses+1))
    if (( misses >= 2 )); then
      linked=0
      echo "MX Keys S disconnected"
      if [[ "$mode" == auto ]]; then
        if [[ $(m1ddc display list) == "$screens" && $(m1ddc get input) == 17 ]]; then
          m1ddc set input 15 || echo "Switch failed."
        else echo "Couldn't verify the monitor and HDMI 1. Skipping."; fi
      else echo "Test only. No input command sent."; fi
    fi
  fi
  sleep 1
done
