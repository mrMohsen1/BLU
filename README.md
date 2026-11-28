# Blu — Bluetooth Audio Session Guard

**Version:** 0.1.0-beta.5  
**Author:** Mohsen Chehri  
**Platform:** Windows 11 Pro  
**Shell:** Windows PowerShell 5.1  
**License:** MIT

Blu is an experimental Windows command-line utility that monitors paired classic Bluetooth audio devices and attempts to manage their audio profiles. When it detects a monitored device connection, it can show an approval prompt and, if approved, temporarily enable the device's audio profiles for that session.

> **Experimental software — not a verified security boundary.** Bluetooth behavior depends on the Windows version, adapter, driver, and device. Blu does not guarantee that an audio connection will be blocked before it is established. Do not rely on it as a security control or privacy guarantee.

## Quick install (one PowerShell command)

Open **Windows PowerShell 5.1** and run this single command:

~~~powershell
$s=& "$env:SystemRoot\System32\curl.exe" --fail --location --silent --show-error --retry 2 --connect-timeout 20 --max-time 60 'https://raw.githubusercontent.com/mrMohsen1/BLU/main/bootstrap.ps1'; if($LASTEXITCODE -ne 0){$s=& "$env:SystemRoot\System32\curl.exe" --fail --location --silent --show-error --retry 2 --connect-timeout 20 --max-time 60 'https://cdn.jsdelivr.net/gh/mrMohsen1/BLU@main/bootstrap.ps1'}; if($LASTEXITCODE -ne 0){$s=& "$env:SystemRoot\System32\curl.exe" --fail --location --silent --show-error --retry 2 --connect-timeout 20 --max-time 60 --header 'Accept: application/vnd.github.raw+json' 'https://api.github.com/repos/mrMohsen1/BLU/contents/bootstrap.ps1?ref=main'}; if($LASTEXITCODE -ne 0 -or -not $s){throw 'Could not download the Blu installer. Check your Internet connection, VPN, proxy, or firewall.'}; & ([scriptblock]::Create(($s -join [Environment]::NewLine)))
~~~

The command tries GitHub Raw first, then jsDelivr, then GitHub's Contents API. The installer uses the same download fallback. It automatically downloads the package parts, reconstructs the ZIP, verifies its size and SHA-256 hash, extracts it to a temporary folder, and launches the bundled installer. You do not need to manually download, extract, or run any ZIP files.

Approve the Windows UAC prompt when it appears. When setup finishes, open a **new** PowerShell window and run:

~~~powershell
blu help
blu doctor
blu devices
~~~

### Requirements

- Windows 11 Pro
- Windows PowerShell 5.1
- `curl.exe` (included with supported Windows 10/11 versions)
- Internet access during installation
- An account allowed to approve the Windows UAC elevation prompt
- A Bluetooth adapter supported by the Windows Bluetooth APIs used by Blu

### Update

Run the same one-line PowerShell command again. It downloads and installs the currently packaged version. Existing logs are stored under `%LOCALAPPDATA%\Blu\logs\`.

## What the installer changes

- Installs application files under `%LOCALAPPDATA%\Blu`.
- Adds `%LOCALAPPDATA%\Blu\bin` to the current user's PATH.
- Creates the `BluGuard` scheduled task to start the monitor at user sign-in.
- Attempts an initial lock of paired classic Bluetooth audio profiles.

The setup script temporarily reconstructs the ZIP under `%TEMP%` and removes the temporary folder after the installer exits.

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

## Commands

~~~text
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
~~~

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

- [`bootstrap.ps1`](bootstrap.ps1) — one-command online installer
- `dist/package-01.b64` through `dist/package-09.b64` — package transport parts used automatically by the installer; they are not intended for manual installation
- [`BUILD-NOTES.txt`](BUILD-NOTES.txt) — build notes
- [`Install-Quick.txt`](Install-Quick.txt) — quick setup instructions

## License and attribution

This project is distributed under the MIT License. You may use, copy, modify, merge, publish, distribute, sublicense, and sell copies of the software, subject to the license terms. When redistributing the software or substantial portions of it, retain the copyright notice and the MIT License text.

**Copyright (c) 2026 Mohsen Chehri**

## Author

**Mohsen Chehri**
