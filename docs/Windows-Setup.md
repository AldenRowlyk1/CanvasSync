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

Open Windows PowerShell and run these commands individually (adjust the directory if you chose a different location):

```powershell
cd C:\CanvasSync
Get-ChildItem
Unblock-File .\CanvasSync.ps1
Unblock-File .\InstallSchedule.ps1
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\CanvasSync.ps1 -Setup
```

Review scripts before unblocking. Enter your Canvas origin (blank for ERAU), your actual OneDrive root and the token at the hidden prompt. Copy the token after the prompt appears so copying commands does not overwrite it. Setup starts the initial sync. Wait for the prompt to return, inspect Canvas Course Materials in OneDrive and verify files appear in OneDrive on the web.

## 5. Enable automatic synchronization

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\InstallSchedule.ps1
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
```powershell
Get-ScheduledTaskInfo -TaskName "ERAU Canvas Sync"
Disable-ScheduledTask -TaskName "ERAU Canvas Sync"
Enable-ScheduledTask -TaskName "ERAU Canvas Sync"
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
