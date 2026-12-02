$repo = 'C:\Users\86186\Doubao\chats\2026-11-22\new-chat\cleanyourtv-main'
$py = "$repo\tools\venv\Scripts\python.exe"
$env:TV_HOST = '192.168.1.157'
$pkgs = @(
  'com.tv.morefun.mfstarter','com.tpv.launcherpartner','com.zeasn.tv.assistant',
  'com.coocaa.appShell','com.ktcp.aiagent','com.tpv.tou','com.tpv.smart.control.service',
  'com.tpv.functionadjust','com.tpv.othermenufunction','com.tpv.setting',
  'com.tpv.contextualSetting','com.tpv.ebony2K15_AppSource','com.xmic.sourcechangeservice',
  'com.tpv.xmic.recordersreminders.ebony2k15','com.tpv.xmic.dbcservice','com.tpv.btrc.ota',
  'com.ktcp.autoupgrade','com.huawei.aiservice','com.tpv.xmic.epg.ebony2k15'
)
$lines = foreach ($p in $pkgs) { "echo @@$p"; "dumpsys package $p | head -40" }
$file = 'C:\Users\86186\Doubao\chats\2026-11-22\new-chat\backup\11-pkg-dumps.txt'
$lines -join "`n" | Out-File -Encoding utf8 "$repo\pkgdumps.cmds"
Get-Content -Encoding utf8 "$repo\pkgdumps.cmds" | & $py -I "$repo\tools\tv.py" --batch 2>&1 | Out-File -Encoding utf8 $file
Write-Host "written: $file"
