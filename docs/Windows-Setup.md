# Windows installation and maintenance

## 1. Download and extract the scripts

1. Open https://github.com/AldenRowlyk1/CanvasSync and choose **Code → Download ZIP**.
2. In File Explorer, open Downloads, right-click CanvasSync-main.zip and select **Extract All**.
3. Open the extracted CanvasSync-main folder, then its **windows** subfolder.
4. In File Explorer, open This PC → Local Disk (C:). Create a folder named **CanvasSync**. If you cannot create a folder there, use a permanent folder under your user profile instead.
5. Copy **CanvasSync.ps1** and **InstallSchedule.ps1** from the extracted windows subfolder into C:\CanvasSync. These are local copies, not uploads to Canvas or GitHub. Do not copy tokens or configuration files.
6. Confirm both files are directly inside C:\CanvasSync, not inside another nested folder.

## 2. Install OneDrive and find your own path

Install the OneDrive desktop client if needed and sign in with your school account. Open File Explorer and select your university OneDrive in the sidebar. Click the address bar (Ctrl+L) and copy the full local folder path. Alternatively, in PowerShell run:

```powershell
Get-ChildItem -LiteralPath $env:USERPROFILE -Directory -Filter 'OneDrive*' | Select-Object -ExpandProperty FullName
```

Example: C:\Users\YourName\OneDrive - Your University. Select the correct school folder, not a personal account or web URL. Confirm it exists and is syncing. CanvasSync creates the Canvas Course Materials subfolder automatically; do not create it or use it as the root input. Keep the scripts outside OneDrive.

## 3. Create a Canvas token

If school policy permits, sign in to Canvas, open Account → Settings → Approved Integrations → New Access Token. Use CanvasSync – Personal course material synchronization as the purpose and choose an allowed expiration date. Copy the actual generated token only when ready to enter it. Never share it. If approval is required, wait for approval. Note your Canvas HTTPS origin (for example https://erau.instructure.com), without dashboard or course paths.

## 4. Run setup

To open Windows PowerShell:

1. Click the Windows Start button or press the Windows key.
2. Type **Windows PowerShell** into the search box.
3. Click **Windows PowerShell** (not PowerShell ISE or Command Prompt). A normal window is sufficient; administrator access is not normally required.
4. Alternatively, press Windows+R, type `powershell`, and press Enter.

Run the following commands individually, pressing Enter after each one (adjust the directory if you chose a different location):

```powershell
cd C:\CanvasSync
```

```powershell
Get-ChildItem
```

```powershell
Unblock-File .\CanvasSync.ps1
```

```powershell
Unblock-File .\InstallSchedule.ps1
```

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\CanvasSync.ps1 -Setup
```

Once the setup command runs, follow the prompts in Terminal or PowerShell. When asked for the Canvas website, use the following example.

**Example: finding your Canvas URL**

Open any course in Canvas and look at the browser address bar. For example, a course URL might be `https://yourschool.instructure.com/courses/123456` (illustrative course ID).

Enter only the website origin in CanvasSync:

```text
https://yourschool.instructure.com
```

Do not include `/courses/123456`, `/dashboard`, or `/api/v1`. Keep `https://`. Replace `yourschool` with your actual university's Canvas domain. This is a placeholder, not a working school URL. Some universities use custom domains; copy the actual origin from your browser. CanvasSync discovers your accessible courses automatically; you do not need to enter individual course URLs.

Review scripts before unblocking. Enter your Canvas origin (blank for ERAU), your actual OneDrive root and the token at the hidden prompt. Copy the token after the prompt appears so copying commands does not overwrite it. Setup starts the initial sync. Wait for the prompt to return, inspect Canvas Course Materials in OneDrive and verify files appear in OneDrive on the web.

## 5. Optional: enable automatic synchronization

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\InstallSchedule.ps1
```

```powershell
Get-ScheduledTaskInfo -TaskName "ERAU Canvas Sync"
```

The task name is retained for compatibility even at other universities. Optionally connect your school SharePoint account in ChatGPT if permitted and verify retrieval of a known lecture.

## Manual sync
```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\CanvasSync.ps1
```

## Token renewal
Repeat the setup command with your own OneDrive root and new token. Revoke the old token. Use the actual Canvas expiration date; the script's 25-day warning is only a heuristic.

## Scheduler

Choose only the command for the action you want; do not run all of these in sequence.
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
Verify the triggers and missed-run setting in Task Scheduler. The computer and cloud client must be available for new uploads. Existing cloud files can be accessed while the PC is off.

## Troubleshooting
- 401: check token expiration and account.
- 403/404: respect restrictions; other authorized endpoints may still work.
- 429 or transient server errors: API requests retry with backoff.
- Long paths: choose a shorter local cloud root where possible.
- Missing search results: wait for cloud indexing, then verify actual file content.
- Inspect the local log at %LOCALAPPDATA%\ERAUCanvasSync\sync.log. Do not publish it.

## Uninstall
Stop any running sync, then unregister the task:
```powershell
Unregister-ScheduledTask -TaskName "ERAU Canvas Sync" -Confirm:$false
```
Revoke the Canvas token and remove the local ERAUCanvasSync state folder under LOCALAPPDATA. Delete the extracted scripts if desired. Downloaded materials remain separate; manage them according to university policy.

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

After confirming the replacement token works, revoke the old token if it is still active. Consider setting a personal reminder a few days before expiration; CanvasSync does not automatically renew tokens.
