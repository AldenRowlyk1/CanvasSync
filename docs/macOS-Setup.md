# macOS installation

## 1. Download and organize files

Open https://github.com/AldenRowlyk1/CanvasSync, select Code → Download ZIP, then open Finder → Downloads and double-click the ZIP. Open the extracted CanvasSync-main folder and locate the **macos** subfolder containing **canvas_sync.py** and **install_schedule.py**.

Create a permanent **CanvasSync** folder in Documents (Finder → Documents → File → New Folder). Copy both Python files from the macos subfolder into Documents/CanvasSync. These are local copies, not uploads. Alternatively, move the entire CanvasSync-main folder to Documents and use its macos subfolder, as in the original walkthrough. Do not keep scripts in OneDrive.

## 2. Install Python and OneDrive

Open Terminal (Command+Space, search Terminal) and run:

```bash
python3 --version
```

Python 3.9+ is required. If prompted to install Apple Command Line Tools, install them and wait, or install Python from python.org. Install the OneDrive desktop app and sign in to your university account. Accept its default folder location.

## 3. Find the OneDrive path

In Terminal run:

```bash
ls ~/Library/CloudStorage
```

Find the school OneDrive folder name. For example, if it is OneDrive-WidenerUniversity, run:

```bash
echo "$HOME/Library/CloudStorage/OneDrive-WidenerUniversity"
```

Use your actual folder name, not the example. You can also open Finder, press Command+Shift+G, enter ~/Library/CloudStorage, and locate the school folder. Drag that folder into an empty Terminal command line to see its path (do not execute it). Use the existing local OneDrive root, not a web URL. CanvasSync creates Canvas Course Materials automatically.

## 4. Create a token and start setup

If permitted, open Canvas → Account → Settings → Approved Integrations → New Access Token. Purpose: CanvasSync – Personal course material synchronization. Choose an allowed expiration and wait for approval if required. Note your actual HTTPS Canvas origin without extra page paths.

Run these commands individually:

```bash
cd ~/Documents/CanvasSync
```

```bash
ls
```

```bash
python3 canvas_sync.py --setup
```

Once the setup command runs, follow the prompts in Terminal or PowerShell. When asked for the Canvas website, use the following example.

**Example: finding your Canvas URL**

Open any course in Canvas and look at the browser address bar. For example, a course URL might be `https://yourschool.instructure.com/courses/123456` (illustrative course ID).

Enter only the website origin in CanvasSync:

```text
https://yourschool.instructure.com
```

Do not include `/courses/123456`, `/dashboard`, or `/api/v1`. Keep `https://`. Replace `yourschool` with your actual university's Canvas domain. This is a placeholder, not a working school URL. Some universities use custom domains; copy the actual origin from your browser. CanvasSync discovers your accessible courses automatically; you do not need to enter individual course URLs.

If you moved the entire extracted repository instead, use cd ~/Documents/CanvasSync-main/macos. Verify both Python files appear in ls.

Enter your Canvas HTTPS origin and the existing local cloud root. Follow the prompt to create a generic password in Keychain Access named CanvasSync with your numeric user ID as the account. Never put the token in a shell command or chat. Keychain may prompt for access; unattended access depends on your Keychain configuration.

After verifying downloaded files, optionally install automatic synchronization. Skip this command if you prefer manual sync:

```bash
python3 install_schedule.py
```

This installs a user LaunchAgent with login and six-hour triggers. To stop it:

```bash
launchctl bootout gui/$(id -u) ~/Library/LaunchAgents/org.canvassync.agent.plist
```

Delete that plist to uninstall the schedule. Revoke the token in Canvas and delete the Keychain item to remove credentials. Renew by updating the Keychain item and rerunning setup. Logs and configuration are in ~/Library/Application Support/CanvasSync. Do not share them.

This implementation is a preview. The original macOS sync completed on Widener; newer changes and scheduling still require live verification. It requires an accessible unlocked Keychain and cloud client. External resource link cataloging is less complete than Windows. Individual endpoint and attachment failures are handled, but some filesystem or unexpected response errors can stop a run.

## Token troubleshooting
If setup cannot retrieve a nonempty Keychain password or Canvas returns 401, choose c at the recovery prompt. Copy the actual generated token in Canvas after the prompt appears, return to Terminal and press Enter without pasting. Setup validates the clipboard token against the configured Canvas origin, updates Keychain, checks the saved value and clears the clipboard. This optional fallback briefly passes the token in local process arguments; use only on a trusted Mac. The manual Keychain method remains available.

To check whether a credential is empty without revealing it:

```bash
security find-generic-password -s CanvasSync -a "$(id -u)" -w | wc -c
```

A result of 1 indicates an empty value plus newline. Never share tokens or screenshots showing them. A 401 means authentication failed; a 403 means access was forbidden. Endpoint-specific errors during synchronization need not stop other downloads.

The first Widener macOS trial authenticated successfully and reported 630 local files across six courses after clipboard-based credential recovery. The initial run completed; complete course coverage, cloud upload and scheduled execution were not yet verified. The integrated recovery flow is newly implemented and not yet live-tested.

## Optional automatic sync and token expiration

Automatic synchronization is entirely optional. You can skip the scheduler installation and run a manual sync whenever you want. Previously downloaded files remain available in OneDrive even when the computer is off or the token expires. New downloads require a valid token and a running computer; cloud uploads require OneDrive connectivity.

ERAU tokens may expire after 30 days; other universities may have different limits. Check the actual expiration date in Canvas and renew before it expires if possible. An expired token can cause HTTP 401 errors. Open Canvas → Account → Settings → Approved Integrations, generate a replacement token with an allowed expiration, and follow the renewal steps below. Do not share the token. No reinstallation or deletion of downloaded files is needed.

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
