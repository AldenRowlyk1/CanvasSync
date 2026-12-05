# Command reference

Run commands on your own computer. Never paste an access token into a command, chat, or screenshot.

## macOS installation

Download and extract the GitHub ZIP using Finder. If extracted in Downloads and not already in Documents:

```bash
mv ~/Downloads/CanvasSync-main ~/Documents/
```

```bash
cd ~/Documents/CanvasSync-main/macos
```

```bash
ls
```

```bash
python3 --version
```

```bash
ls ~/Library/CloudStorage
```

```bash
id -u
```

```bash
python3 canvas_sync.py --setup
```

Python 3.9+ is required. If macOS requests Command Line Tools, install them or install Python from python.org. Enter your actual Canvas HTTPS origin and local cloud folder. Use the setup recovery prompt if Keychain is empty.

## macOS diagnostics

Check the credential metadata without displaying its secret:

```bash
security find-generic-password -s CanvasSync -a "$(id -u)"
```

Check its byte count without printing the token:

```bash
security find-generic-password -s CanvasSync -a "$(id -u)" -w | wc -c
```

A result of 1 normally indicates an empty password plus newline. To check clipboard length, run this command FIRST, then copy the actual token when prompted and press Enter without pasting:

```bash
python3 -c 'import subprocess; input("Copy token from Canvas, then press Enter: "); print("Clipboard length:",len(subprocess.check_output(["pbpaste"]).strip()))'
```

Use the built-in setup recovery option c to validate and store the token. It clears the clipboard after successful storage. The optional recovery method briefly exposes the token to local process arguments; use only on a trusted Mac. Do not use a password generator for Canvas tokens.

## macOS sync and schedule

Run only the commands needed for your chosen action. Installing the schedule is optional.

```bash
cd ~/Documents/CanvasSync-main/macos
```

```bash
python3 canvas_sync.py
```

```bash
python3 install_schedule.py
```

```bash
launchctl print gui/$(id -u)/org.canvassync.agent
```

```bash
tail -n 30 "$HOME/Library/Application Support/CanvasSync/sync.log"
```

To count files, replace the example path with your actual OneDrive root:

```bash
find "$HOME/Library/CloudStorage/OneDrive-WidenerUniversity/Canvas Course Materials" -type f | wc -l
```

Stop the schedule:

```bash
launchctl bootout gui/$(id -u) ~/Library/LaunchAgents/org.canvassync.agent.plist
```

For updates, download the new repository ZIP, review the changes, stop the scheduler and wait for any manual sync to finish before replacing scripts. Local Keychain credentials and configuration are separate.

## Windows PowerShell

From your installed Windows script directory (for example C:\CanvasSync), choose only the commands needed for your task. Scheduling is optional. Disable and enable are alternative actions.

```powershell
Unblock-File .\CanvasSync.ps1
```

```powershell
Unblock-File .\InstallSchedule.ps1
```

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\CanvasSync.ps1 -Setup
```

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\CanvasSync.ps1
```

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\InstallSchedule.ps1
```

```powershell
Get-ScheduledTaskInfo -TaskName "ERAU Canvas Sync"
```

```powershell
Disable-ScheduledTask -TaskName "ERAU Canvas Sync"
```

```powershell
Enable-ScheduledTask -TaskName "ERAU Canvas Sync"
```

```powershell
Start-ScheduledTask -TaskName "ERAU Canvas Sync"
```

```powershell
Get-Content "$env:LOCALAPPDATA\ERAUCanvasSync\sync.log" -Tail 30
```

Repeat setup to renew credentials. Do not publish logs, configuration or course files. HTTP 401 indicates rejected authentication; 403/404 can reflect endpoint restrictions. Do not attempt to bypass university permissions.

See the platform setup guides for prerequisites and uninstall instructions. These commands are a reference, not a script to run all at once.

## Optional automatic sync and token expiration

Automatic synchronization is entirely optional. You can skip the scheduler installation and run a manual sync whenever you want. Previously downloaded files remain available in OneDrive even when the computer is off or the token expires. New downloads require a valid token and a running computer; cloud uploads require OneDrive connectivity.

ERAU tokens may expire after 30 days; other universities may have different limits. Check the actual expiration date in Canvas and renew before it expires if possible. An expired token can cause HTTP 401 errors. Open Canvas → Account → Settings → Approved Integrations, generate a replacement token with an allowed expiration, and follow the renewal steps below. Do not share the token. No reinstallation or deletion of downloaded files is needed.

### Windows renewal and manual sync

Open PowerShell in your installed script folder (for example C:\CanvasSync). Renew using:

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\CanvasSync.ps1 -Setup
```

Enter the same Canvas origin and OneDrive root and the new token at the hidden prompt. For ordinary manual sync, run:

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\CanvasSync.ps1
```

If automatic sync was already installed, you do not need to reinstall it. Avoid running setup during an active sync.

### macOS renewal and manual sync

Open Terminal in your installed script folder (for example ~/Documents/CanvasSync or ~/Documents/CanvasSync-main/macos). Update the existing CanvasSync generic password in the login Keychain (account is your numeric user ID from id -u) with the new token, then run:

```bash
python3 canvas_sync.py --setup
```

Enter the same Canvas origin and OneDrive root. If the old credential is rejected or empty, use the updated setup's clipboard recovery option c, following its prompts. For ordinary manual sync, run:

```bash
python3 canvas_sync.py
```

If automatic sync was already installed, you do not need to reinstall it. Avoid running setup during an active sync.

After confirming the replacement token works, revoke the old token if it is still active. Consider setting a personal reminder a few days before expiration; CanvasSync does not automatically renew tokens.
