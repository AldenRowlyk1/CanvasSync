# CanvasSync

Local, read-only Canvas LMS course-material synchronization for Windows. Windows and macOS preview implementations, with configurable Canvas HTTPS origins. ERAU is the Windows default.

Canvas → PowerShell → OneDrive → optional ChatGPT SharePoint connection.

## Start here: installation guides

- [Windows: download files, create C:\\CanvasSync, find OneDrive and configure setup](docs/Windows-Setup.md)
- [macOS: download files, create a CanvasSync folder, find OneDrive and configure setup](docs/macOS-Setup.md)

The CanvasSync folder holds the scripts locally. The separate Canvas Course Materials folder is created automatically inside your chosen cloud root.

## Windows quick start

1. Download the repository using **Code → Download ZIP** and extract it to a permanent local folder.
2. Sign in to ERAU OneDrive and confirm it is syncing.
3. If university policy permits, generate a Canvas access token under Account → Settings → Approved Integrations.
4. Open Windows PowerShell in the extracted `windows` folder. Review the scripts before unblocking them.
5. Run:

```powershell
Unblock-File .\CanvasSync.ps1
Unblock-File .\InstallSchedule.ps1
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\CanvasSync.ps1 -Setup
```

Enter your Canvas website (blank for ERAU), your own cloud storage root path and token at the hidden prompt. Do not paste your token into a chat. Setup also runs the initial synchronization.

6. Inspect the Canvas Course Materials folder and wait for OneDrive to upload it.
7. Optionally enable automatic synchronization:

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\InstallSchedule.ps1
Get-ScheduledTaskInfo -TaskName "ERAU Canvas Sync"
```

8. Optionally connect your school SharePoint account in ChatGPT Plugins, if permitted. Ask ChatGPT to open and summarize a known lecture PDF to verify actual content access.

## macOS

See [macOS setup](docs/macOS-Setup.md) for the Python and Keychain implementation.

## Features

- Active course discovery and paginated API requests.
- Files, modules, assignments, pages, syllabus and announcements where accessible.
- Course-organized folders, attachment IDs and modification stamps.
- Local DPAPI-encrypted token, API host validation and no bearer header on attachment downloads.
- API retry backoff and exclusive local run lock.
- Scheduled six-hour runs and login trigger, with missed-run catch-up.

## Status and limitations

The original V3 workflow was verified on one ERAU Windows computer, including retrieval of a lecture through SharePoint. The repository revision adds reliability changes that have not yet been live-tested on Windows. Treat it as a preview. Course coverage is not guaranteed; 403/404 errors can be normal. External links are cataloged, not independently authenticated. HTML conversion is approximate. Cloud indexing can lag. The original macOS implementation completed a Widener sync reporting 630 local files across six courses. Newer recovery and logging changes, cloud uploads and macOS scheduling still need verification.

See [maintenance and troubleshooting](docs/Windows-Setup.md) and [security](SECURITY.md).

No paid hosting is required. Cloud storage and ChatGPT connector access depend on your accounts. This is an independent project, not an official university or Canvas product.

## License

MIT (see LICENSE). The license applies to the software, not downloaded course materials.

## Command reference

See the [complete installation and diagnostic command reference](docs/Command-Reference.md) for Windows PowerShell and macOS Terminal commands.

## Optional automatic sync and token expiration

Automatic synchronization is entirely optional. You can skip the scheduler installation and run a manual sync whenever you want. Previously downloaded files remain available in OneDrive even when the computer is off or the token expires. New downloads require a valid token and a running computer; cloud uploads require OneDrive connectivity.

ERAU tokens may expire after 30 days; other universities may have different limits. Check the actual expiration date in Canvas and renew before it expires if possible. An expired token can cause HTTP 401 errors. Open Canvas → Account → Settings → Approved Integrations, generate a replacement token with an allowed expiration, and follow the renewal steps below. Do not share the token. No reinstallation or deletion of downloaded files is needed.

### Windows renewal and manual sync

Open PowerShell in your installed script folder (for example C:\CanvasSync). Renew using:

    powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\CanvasSync.ps1 -Setup

Enter the same Canvas origin and OneDrive root and the new token at the hidden prompt. For ordinary manual sync, run:

    powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\CanvasSync.ps1

If automatic sync was already installed, you do not need to reinstall it. Avoid running setup during an active sync.

### macOS renewal and manual sync

Open Terminal in your installed script folder (for example ~/Documents/CanvasSync or ~/Documents/CanvasSync-main/macos). Update the existing CanvasSync generic password in the login Keychain (account is your numeric user ID from id -u) with the new token, then run:

    python3 canvas_sync.py --setup

Enter the same Canvas origin and OneDrive root. If the old credential is rejected or empty, use the updated setup's clipboard recovery option c, following its prompts. For ordinary manual sync, run:

    python3 canvas_sync.py

If automatic sync was already installed, you do not need to reinstall it. Avoid running setup during an active sync.

After confirming the replacement token works, revoke the old token if it is still active. Consider setting a personal reminder a few days before expiration; CanvasSync does not automatically renew tokens.
