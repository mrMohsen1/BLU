# Blu — Bluetooth Audio Session Guard

**Version:** 0.1.0-beta.5  
**Author:** Mohsen Chehri  
**Platform:** Windows 11 Pro  
**Shell:** Windows PowerShell 5.1

Blu is an experimental Windows command-line utility that monitors paired classic Bluetooth audio devices and attempts to manage their audio profiles. When it detects a monitored device connection, it can show an approval prompt and, if approved, temporarily enable the device's audio profiles for that session.

> **Experimental software — not a verified security boundary.** Bluetooth behavior depends on the Windows version, adapter, driver, and device. Blu does not guarantee that an audio connection will be blocked before it is established. Do not rely on it as a security control or privacy guarantee.

## Features

- Adds the `blu` command to the user's PATH.
- Provides command-line status, device, diagnostics, logging, and profile-management commands.
- Registers a scheduled task to start the monitor at user sign-in.
- Attempts to disable classic Bluetooth audio profiles (including A2DP, HFP, and HSP) for paired devices using Windows Bluetooth APIs.
- Displays an approval dialog when a monitored classic Bluetooth audio device connection is detected.
- Can temporarily enable profiles for an approved session and attempt to lock them again after disconnection.
- Stores logs at `%LOCALAPPDATA%\Blu\logs\blu.log`.

## Important limitations

- Pre-connection blocking is **not guaranteed**. Depending on the adapter, driver, and device, audio may connect before Blu detects it or displays the approval prompt.
- New Bluetooth pairing is not globally blocked before Windows registers the device.
- LE Audio and vendor-specific audio paths are not guaranteed to be covered.
- Blu does not automatically turn off the Bluetooth radio. The idle-radio shutdown behavior is not implemented in this version.
- The approval dialog cannot appear above secure Windows screens such as UAC or the sign-in screen.
- Re-enabling profiles does not guarantee that every headset will reconnect automatically.
- The software has not been independently security-audited.

## Requirements

- Windows 11 Pro
- Windows PowerShell 5.1
- A Bluetooth adapter supported by the Windows Bluetooth APIs used by Blu

## Installation

1. Download the project files or the packaged ZIP from the repository.
2. Extract the archive.
3. Open PowerShell as Administrator.
4. In the extracted `Blu-Guardian` directory, run:

   ```powershell
   Set-ExecutionPolicy -Scope Process Bypass -Force
   .\Install.ps1
   ```

5. Open a new terminal and run:

   ```powershell
   blu help
   blu doctor
   blu devices
   ```

The terminal interface is in English for reliable display in Windows PowerShell 5.1. The connection approval dialog remains in Persian.

## Commands

```text
blu help
blu version
blu status
blu devices
blu lock
blu allow <MAC>
blu deny <MAC>
blu restore
blu logs
blu doctor
blu start
blu stop
blu disable
blu enable
blu uninstall
blu services <MAC>
```

Use the 12-character hexadecimal MAC address shown by `blu devices`.

- `blu allow <MAC>`: attempts to enable the device's audio profiles for the current connection/session; it does not create permanent authorization.
- `blu deny <MAC>`: attempts to lock the device's audio profiles again.
- `blu restore`: attempts to restore audio profiles for paired classic audio devices. Run `blu stop` first if the monitor would otherwise immediately try to lock them again.
- `blu stop`: stops the monitor for the current session and attempts to lock audio profiles. It starts again at the next sign-in if scheduled startup remains enabled.
- `blu disable`: disables automatic startup and stops the current monitor.
- `blu enable`: re-enables automatic startup and starts the monitor.
- `blu uninstall`: removes the scheduled task and attempts to restore audio profiles before cleanup.
- `blu services <MAC>`: lists service GUIDs that the Windows API reports as installed for the device. This list alone does not prove that every audio path is blocked.

## Safe initial test

1. Install Blu and confirm the target headset appears in `blu devices`.
2. Turn the headset off and run `blu lock`.
3. Turn the headset on and observe whether Windows can activate its audio profile without approval.
4. If Blu displays an approval prompt, test both approval and denial behavior.
5. Disconnect and reconnect the headset to repeat the test.
6. If audio reaches the headset without an approval prompt, Blu is not sufficient for that device/driver combination. Do not rely on it to prevent unwanted audio routing.

## Uninstall and recovery

- Stop the monitor: `blu stop`
- Start it again: `blu start`
- Disable automatic startup: `blu disable`
- Re-enable automatic startup: `blu enable`
- Restore audio profiles: `blu restore`
- Uninstall: `blu uninstall`

Installed application directory: `%LOCALAPPDATA%\Blu`  
Scheduled task: `BluGuard`  
Log file: `%LOCALAPPDATA%\Blu\logs\blu.log`

## Project files

- `Blu.ps1` — main application
- `Install.ps1` — installer
- `Uninstall.ps1` — standalone uninstaller
- `Start-Blu.cmd` — command launcher
- `README.fa.md` — Persian documentation
- `BUILD-NOTES.txt` — build notes
- `Install-Quick.txt` — quick installation notes

## License and attribution

This project is distributed under the MIT License. You may use, copy, modify, merge, publish, distribute, sublicense, and sell copies of the software, subject to the license terms. When redistributing the software or substantial portions of it, retain the copyright notice and the MIT License text.

**Copyright (c) 2026 Mohsen Chehri**

## Author

**Mohsen Chehri**
