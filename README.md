# Monitor Switch

Use the MX Keys S Easy-Switch buttons to move a Mi monitor between two Macs. Each Mac sends a DDC/CI command when the keyboard disconnects. The keys retain their usual pairing behavior. The mouse is independent.

| Mac | Keyboard link | Active input | On disconnect |
| --- | --- | --- | --- |
| Personal M4 | Logi Bolt receiver 046d:c548, receiver slot 1 | DP 1 (15) | HDMI 1 (17) |
| Work MacBook | Bluetooth | HDMI 1 (17) | DP 1 (15) |

The listener cannot tell a channel change from a power-off, signal loss or switching to a third device. Keep the monitor joystick available for recovery. Both computers must be awake and able to control the monitor over the active cable.

## Personal Mac

Install Xcode Command Line Tools and Homebrew, then run from the repo with DP 1 active and just the Mi monitor attached.

```sh
brew install m1ddc
./install.sh check
./install.sh
```

The check builds the listener, validates the launch agent and reads the current input. The installer expects Apple Silicon Homebrew under /opt/homebrew. It captures the display identity locally, installs under /Applications/Monitor Switch and starts a per-user launch agent. A reconnect within 1.2 seconds cancels the pending switch.

```sh
launchctl print "gui/$(id -u)/local.monitor-switch.easy"
tail -f ~/Library/Logs/local.monitor-switch.easy.log
```

To stop and disable automatic startup, run the following. Run the installer again to restore it.

```sh
launchctl bootout "gui/$(id -u)/local.monitor-switch.easy"
rm ~/Library/LaunchAgents/local.monitor-switch.easy.plist
```

## Work MacBook

Copy only MacBook.command to the MacBook. Run it with Bash and press Return for a Bluetooth-only test. Switch away for five seconds and back. Look for connected, disconnected and connected again. If no connection appears, check the device name in hidutil list.

For automatic mode, install m1ddc with Homebrew. With HDMI 1 selected, verify that m1ddc display list shows one Mi monitor and m1ddc get input returns 17. Run the script again and type auto. Leave Terminal open. Control-C stops it. This side checks for two consecutive missing samples about a second apart. Bluetooth detection and HDMI control still need verification on the physical MacBook.

## Tests

Run ./test.sh on macOS. It compiles the listener, validates the generated plist and uses simulated display and Bluetooth responses to check both switching directions and display guards. It does not install a service or change the live input.
