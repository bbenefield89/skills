---
name: android-wireless-debug
description: Runs a Godot game on the user's Android phone over Wi-Fi. Connects the paired phone to adb, builds the debug APK, installs it, and opens the app. Pairs with a QR code only on request. Use when the user asks to run, test, or install a Godot build on the phone, to connect or reconnect a phone for wireless debugging or adb over Wi-Fi, or to pair a phone.
---

# Android Wireless Debug

## Shared writing standard

Before you write user-facing prose or artifact prose, read and apply
[the shared ASD-STE100 skill](../asd-ste100/SKILL.md). Preserve this skill's required output contract.

If the shared skill or profile is unavailable, state that limit in the response.
This notice is the only exception to an exact-output rule.
Then apply ASD-STE100 as closely as possible from the available context.

## How this skill works

The script `scripts/connect-android.ps1` does all of the work. `<skill-dir>` is the folder of this `SKILL.md`. The script runs on Windows only.

```bash
powershell -NoProfile -ExecutionPolicy Bypass -File "<skill-dir>/scripts/connect-android.ps1"
```

A run with no options does these steps:

1. It starts the adb server.
2. It finds the Godot project, its Android export preset, and the Godot executable.
3. It connects the paired phone. If no phone connects, it restarts the adb server and waits 30 seconds for mDNS discovery.
4. It exports the debug APK with Godot in headless mode. Godot opens no window. Godot can stop the adb server at the end of the export. Then the script connects the phone again at its last address.
5. It installs the APK with `adb install -r`. This keeps the app data on the phone.
6. It opens the app.

The script shows a pairing QR code only with `-Pair`. The script never reads keyboard input. The last line of a good run is `ANDROID WIRELESS DEBUG OK`.

The script finds the project in the current folder or in a parent folder. It reads the preset name, the package name, and the export path from `export_presets.cfg`. If the preset has no export path, the APK goes to `build/android/<app name>-debug.apk` in the project.

## Options

| Condition | Option |
|---|---|
| The user asks only to connect or reconnect the phone. | `-ConnectOnly` |
| The user asks to install the last build again, without a new build. | `-NoBuild` |
| The user asks to install the app, but not to open it. | `-NoLaunch` |
| The user asks to pair the phone, or agrees to pair after exit code 5. | `-Pair` |
| The current folder is not in the Godot project. | `-ProjectPath <folder>` |
| The project has more than one Android preset, and the user names one. | `-Preset <name>` |
| The user gives the path to the Godot executable. | `-GodotPath <exe>` |
| The user gives the connect address from the phone. | `-ConnectAddress <ip:port>` |

## Steps

1. Select the options from the table, from the user's request.
2. If you add `-Pair`, tell the user before the run: "Open **Settings > Developer options > Wireless debugging > Pair device with QR code** on the phone. Scan the QR code that opens on the PC."
3. Run the command from the Godot project folder. Give the command a tool timeout of 600 seconds. With `-Pair`, run the command in the background, because the QR wait can add 180 seconds.
4. Read the exit code, and do the action in the table.
5. Report the `DEVICE:`, `BUILD:`, `INSTALL:`, and `LAUNCH:` lines, and each `WARNING:` line.

| Exit | Meaning | Action |
|---|---|---|
| 0 | The run is complete. | Report. |
| 2 | adb was not found. | Tell the user to install Android SDK Platform-Tools. Stop. |
| 5 | No paired phone connected, the connection failed after a good pairing, or `-ConnectAddress` is not IP:port. | Show the check items from the error line to the user. When the user is ready, run the command again. If the user gives a connect address, add `-ConnectAddress <ip:port>`. If the error line says that the PC is not paired, ask the user to pair, and add `-Pair` only when the user agrees. |
| 6 | The QR pairing failed. | Show the error line. If no device scanned the code in time, ask the user to keep the QR screen open on the phone, and run again with `-Pair`. If the user did scan it, the network blocks mDNS: tell the user to turn off AP or client isolation on the router, or to use the phone hotspot. |
| 7 | More than one device is connected. | Show the device list. Ask which devices to disconnect. |
| 8 | Python or the `qrcode` package is not available. | Show the error line. Tell the user to install Python 3, or to run the pip command in the error line. |
| 9 | No Godot project, no usable Android export preset, or no package name. | Show the error line. If the project is in a different folder, add `-ProjectPath`. Otherwise, tell the user to fix the preset in Godot, in **Project > Export**. Stop. |
| 10 | The Godot executable was not found. | Ask the user for the path to the Godot `.exe`, and add `-GodotPath`. |
| 11 | The Godot export failed. | Show the error lines and the log paths. Report missing export templates and keystore errors to the user as Godot setup problems. Stop. |
| 12 | The install failed, or the APK does not exist with `-NoBuild`. | Show the error lines. If the APK does not exist, run without `-NoBuild`. If the error is `INSTALL_FAILED_UPDATE_INCOMPATIBLE`, ask the user before an uninstall, because an uninstall deletes the app data on the phone. |
| 13 | The app did not open. | Show the error lines. Stop. |

## Where the user finds the values

On the phone, open **Settings > Developer options > Wireless debugging**, and turn it on. The phone and the PC must use the same Wi-Fi network.

- **QR pairing** (only with `-Pair`): tap **Pair device with QR code**.
- **Connect address** (only when mDNS discovery fails): "IP address & Port" on the main Wireless debugging screen, for example `192.168.1.42:41567`. On a network with two address ranges, such as a mesh system, this address can be wrong. mDNS discovery finds the real address.

Pairing is necessary only one time for each phone and PC. When a paired phone does not connect, the usual cause is that the adb server has not found the phone by mDNS yet. If the phone does not connect, turn Wi-Fi on the phone off and on, and run the command again. The first QR pairing installs the Python package `qrcode` into `%LOCALAPPDATA%\android-wireless-debug\pylib`.

## Values

Use each connect address for one run only. The addresses change, so do not save them in a file or in memory.

## Godot check

The script reads `android_sdk_path` in each Godot `editor_settings-*.tres` file. It reads the files in `%APPDATA%\Godot` and in the `editor_data` folder of a Steam install. A `WARNING:` line shows a file whose path is empty or points to a different SDK. The script does not change these files. If the user wants a change, tell the user to set **Editor Settings > Export > Android > Android SDK Path** in Godot.

The script finds the Godot executable in this order: `-GodotPath`, the `GODOT` environment variable, `godot` on PATH, and the Steam libraries. For a `.cmd` or `.bat` wrapper, the script starts the `.exe` that the wrapper names. A `WARNING:` line shows a Godot version that is different from the version in `project.godot`.

## Out of scope

This skill makes debug builds only. Release builds, signed release builds, and USB debugging are separate tasks. The skill does not read or change the Godot setting **Shutdown ADB on Exit**. Each run connects the phone again.
