$ErrorActionPreference='Stop'
$script=Join-Path $PSScriptRoot 'CanvasSync.ps1'
$action=New-ScheduledTaskAction -Execute 'powershell.exe' -Argument ('-NoProfile -ExecutionPolicy RemoteSigned -File "'+$script+'"')
$trigger=New-ScheduledTaskTrigger -Once -At (Get-Date).AddMinutes(5) -RepetitionInterval (New-TimeSpan -Hours 6)
$settings=New-ScheduledTaskSettingsSet -StartWhenAvailable -MultipleInstances IgnoreNew
Register-ScheduledTask -TaskName 'ERAU Canvas Sync' -Action $action -Trigger @($trigger,(New-ScheduledTaskTrigger -AtLogOn -User ([System.Security.Principal.WindowsIdentity]::GetCurrent().Name))) -Settings $settings -User ([System.Security.Principal.WindowsIdentity]::GetCurrent().Name) -Force
