$ErrorActionPreference = 'Continue'
$repo = 'C:\Users\86186\Doubao\chats\2026-11-22\new-chat\cleanyourtv-main'
$py = "$repo\tools\venv\Scripts\python.exe"
$env:TV_HOST = '192.168.1.157'
function TV($cmd) { & $py -I "$repo\tools\tv.py" $cmd 2>&1 | Out-String }

Write-Host '== disable stock ktcp launcher =='
TV 'pm disable-user --user 0 com.ktcp.launcher'
Start-Sleep -Seconds 2
TV 'input keyevent 3'
Start-Sleep -Seconds 4
$res = TV 'dumpsys activity activities | grep -i mResumedActivity'
Write-Host $res
if ($res -notmatch 'com\.gathin\.tvhome') {
    Write-Host '!! Home did NOT land on the new launcher, rolling back'
    TV 'pm enable com.ktcp.launcher'
    Start-Sleep -Seconds 2
    TV 'input keyevent 3'
    Start-Sleep -Seconds 3
    Write-Host (TV 'dumpsys activity activities | grep -i mResumedActivity')
} else {
    Write-Host 'OK: Home belongs to com.gathin.tvhome'
}
