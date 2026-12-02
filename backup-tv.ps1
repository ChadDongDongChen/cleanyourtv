$ErrorActionPreference = 'Stop'
$repo = 'C:\Users\86186\Doubao\chats\2026-11-22\new-chat\cleanyourtv-main'
$py = "$repo\tools\venv\Scripts\python.exe"
$env:TV_HOST = '192.168.1.157'
$bk = 'C:\Users\86186\Doubao\chats\2026-11-22\new-chat\backup'
New-Item -ItemType Directory -Force -Path $bk | Out-Null
$cmds = [ordered]@{
  '00-getprop'            = 'getprop'
  '01-packages'           = 'pm list packages'
  '02-packages-disabled'  = 'pm list packages -d'
  '03-packages-enabled'   = 'pm list packages -e'
  '04-settings-global'    = 'settings list global'
  '05-settings-secure'    = 'settings list secure'
  '06-settings-system'    = 'settings list system'
  '07-home-resolve'       = 'cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME'
  '08-home-claimants'     = 'cmd package query-activities --brief -a android.intent.action.MAIN -c android.intent.category.HOME'
  '09-wm'                 = 'wm size; wm density'
  '10-net'                = 'dumpsys connectivity | grep -o "Transports: [A-Z]*"; dumpsys wifi | grep -o "cname=[^ ]*"'
}
foreach ($k in $cmds.Keys) {
  $out = & $py -I "$repo\tools\tv.py" $cmds[$k] 2>&1
  $out -join "`n" | Out-File -Encoding utf8 "$bk\$k.txt"
  Write-Host "$k -> $($out.Count) lines"
}
Write-Host 'BACKUP DONE'
