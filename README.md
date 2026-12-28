# Monitor Switch

Switch a shared monitor between two Macs by pressing the Easy-Switch keys on a Logitech MX Keys S. The keyboard keeps its normal pairing behavior. The mouse switches separately.

**Hardware status** · The Bolt listener detected a real keyboard disconnect and reconnect on an M4 Mac. The Mi monitor switched from DP 1 to HDMI 1. The Bluetooth return path has passed simulated tests and still needs verification on a MacBook.

## How it works

The monitor in this setup stops responding to the Mac on an inactive input. Each Mac therefore sends the switch command **as the keyboard leaves it**. Neither Mac needs a network connection to the other.

| Mac losing the keyboard | Connection | Current input | Command sent |
| --- | --- | --- | --- |
| Personal Mac | Logi Bolt USB receiver | DP 1 | Select HDMI 1 (17) |
| Work MacBook | Bluetooth | HDMI 1 | Select DP 1 (15) |

The Bolt receiver stays plugged in when the keyboard changes channels. The listener watches receiver connection reports and cancels a pending switch if the keyboard returns within 1.2 seconds. The MacBook checks for two consecutive missing Bluetooth samples, one second apart.

> **Before you start** · Powering off the keyboard, losing signal or selecting a third channel can also trigger a switch. Keep the monitor controls accessible until you have tested both directions.

## Check compatibility

This is a small utility for a specific desk setup. The defaults assume one external display named `Mi monitor`, a Bolt receiver with USB ID `046d:c548` and a keyboard in receiver slot 1. The receiver slot is independent of the printed Easy-Switch key number.

On each Mac, select its input manually and run the following with [Homebrew](https://brew.sh) installed.

```sh
brew install m1ddc
m1ddc display list
m1ddc get input
```

Expect one external Mi monitor and input **15** on the personal Mac or **17** on the MacBook. If either read fails, check DDC/CI support on that connection before installing. See [m1ddc](https://github.com/waydabber/m1ddc) for compatible connections and input codes.

## Personal Mac · Bolt

Use an Apple Silicon Mac with Homebrew under `/opt/homebrew` and the Xcode Command Line Tools installed. Keep DP 1 active.

```sh
git clone https://github.com/amatterkhan/monitor-switch.git
cd monitor-switch
./install.sh check
```

The check reads the display, builds the listener and validates a temporary launch agent. To install and start the listener, run the following without sudo.

```sh
./install.sh
```

The installer writes to `/Applications/Monitor Switch`, saves the display identity locally and registers a per-user login service. Reinstalling replaces the existing listener. The repository can be moved after installation.

## Work MacBook · Bluetooth

Copy [MacBook.command](MacBook.command) to the MacBook. From its containing folder, run the following.

```sh
bash MacBook.command
```

1. Press Return for a Bluetooth-only test. This mode sends no display commands.
2. With the keyboard connected to the MacBook, switch away for five seconds and back. Look for **connected → disconnected → connected**. The personal Mac may switch the monitor if its service is running.
3. Press Control-C. Select HDMI 1, rerun the script and enter `auto`. Leave Terminal open. Control-C stops the watcher.

## Troubleshooting and removal

- **No Bluetooth connection detected** — Run `hidutil list | grep -i 'MX Keys'` on the MacBook and compare its device name with the filter in [MacBook.command](MacBook.command).
- **No response on the personal Mac** — Check the service and log below. A link event confirms receiver detection. A successful write alone cannot confirm the visible input.
- **Different hardware** — Review the report filter in [easy.c](src/easy.c), the display checks in [install.sh](install.sh) and both input commands in [to-work.sh](src/to-work.sh) and [MacBook.command](MacBook.command).

```sh
launchctl print "gui/$(id -u)/local.monitor-switch.easy"
tail -f ~/Library/Logs/local.monitor-switch.easy.log
```

To stop the personal Mac service and disable login startup, run the following. Remove the installed files from `/Applications/Monitor Switch` in Finder if no longer needed.

```sh
launchctl bootout "gui/$(id -u)/local.monitor-switch.easy"
rm ~/Library/LaunchAgents/local.monitor-switch.easy.plist
```

## Development

Run `./tests/run.sh` on macOS. It compiles the C listener, validates the launch agent and exercises the shell scripts with simulated devices. It neither installs the service nor switches the real monitor.

[Hardware reports](https://github.com/amatterkhan/monitor-switch/issues) are welcome. Include the Mac model, macOS version, keyboard connection, monitor model and which direction worked. Remove serial numbers and device identifiers from logs before posting.
