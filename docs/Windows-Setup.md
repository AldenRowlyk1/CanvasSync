# Windows maintenance

Run commands from the extracted windows folder using Windows PowerShell.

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
