<# :
@echo off
set "SELF=%~f0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "iex (Get-Content -LiteralPath $env:SELF -Raw)"
pause
exit /b
#>
# Process names: check them in Task Manager > Details (without .exe).
$names = 'TaskBarHero', 'TaskBarChronicle'

$limitMB = 500
$answer = Read-Host "RAM limit per game in MB (Enter = $limitMB)"
if ($answer -match '^\d+$' -and [int]$answer -ge 100) { $limitMB = [int]$answer }

Add-Type -Namespace Win32 -Name Mem -MemberDefinition @'
[DllImport("kernel32.dll", SetLastError = true)]
public static extern bool SetProcessWorkingSetSizeEx(IntPtr h, IntPtr min, IntPtr max, uint flags);
'@

Write-Host "Waiting for games. Keep this window open."
$done = @{}
while ($true) {
    foreach ($p in Get-Process -Name $names -ErrorAction SilentlyContinue) {
        if ($done[$p.Id]) { continue }
        $ok = [Win32.Mem]::SetProcessWorkingSetSizeEx($p.Handle, [IntPtr]50MB, [IntPtr]($limitMB * 1MB), 6)
        if ($ok) { $done[$p.Id] = $true; Write-Host "$($p.Name): limit $limitMB MB" }
        else { Write-Warning "$($p.Name): failed, run the bat as administrator"; $done[$p.Id] = $true }
    }
    Start-Sleep -Seconds 30
}
