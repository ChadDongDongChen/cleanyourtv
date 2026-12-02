# 把本仓库 custom/ 的定制从电视上撤掉，恢复出厂样子（厂商桌面、电视链、广告模块、原版 bootvideo）。
# 只撤本机的定制，不碰上游的其它东西。用法见 custom\restore-stock.md：
#   powershell -ExecutionPolicy Bypass -File custom\restore-stock.ps1 -TvHost 192.168.1.156
#   powershell -ExecutionPolicy Bypass -File custom\restore-stock.ps1 -TvHost 192.168.1.156 -KeepAdBlock
# 退出码：0 已还原并重启；1 中途有一步没成功；2 参数或 tools\venv 缺失，什么都没发出去。
param(
    [string]$TvHost = $env:TV_HOST,
    [switch]$KeepAdBlock,
    [switch]$NoReboot
)

if (-not $TvHost) {
    [Console]::Error.WriteLine('需要 -TvHost 192.168.1.x，或者先设环境变量 TV_HOST。什么都没做。')
    exit 2
}

$py = Join-Path $PSScriptRoot '..\tools\venv\Scripts\python.exe'
$tvpy = Join-Path $PSScriptRoot '..\tools\tv.py'
if (-not (Test-Path $py)) {
    [Console]::Error.WriteLine("找不到 $py，先跑 setup-toolchain.ps1。什么都没做。")
    exit 2
}

$env:TV_HOST = $TvHost
function Tv([string]$Cmd) { & $py -I $tvpy $Cmd 2>&1 | Out-String }

# 1 厂商桌面先放出来。主动能起来，但 HOME 此时有两个候选，先别解析。
Write-Host '1/7 放出厂商桌面 com.ktcp.launcher'
$out = Tv 'pm enable com.ktcp.launcher'
if ($out -notmatch 'new state: enabled') {
    [Console]::Error.WriteLine("启用 com.ktcp.launcher 没成功：$out")
    exit 1
}

# 2 撤掉自编译桌面，HOME 只剩厂商桌面，第 3 步才能唯一解析。
Write-Host '2/7 停用自编译桌面 com.gathin.tvhome'
$out = Tv 'pm disable-user --user 0 com.gathin.tvhome'
if ($out -notmatch 'new state: disabled-user') {
    [Console]::Error.WriteLine("停用 com.gathin.tvhome 没成功：$out")
    exit 1
}

# 3 把默认 HOME 指回厂商桌面。
Write-Host '3/7 把默认 HOME 指回厂商桌面'
$out = Tv 'cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME'
$comp = ($out -split "`n" | ForEach-Object { $_.Trim() } | Where-Object { $_ -match '^[A-Za-z][A-Za-z0-9_.]*/[A-Za-z0-9_.$]+' } | Select-Object -Last 1)
if (-not $comp) {
    [Console]::Error.WriteLine("解析不到 HOME 组件，什么都没设：$out")
    exit 1
}
if ($comp -like 'com.gathin.*') {
    [Console]::Error.WriteLine("解析到的还是自编译桌面 $comp，先别动，检查一下 pm list packages -e。")
    exit 1
}
$out = Tv "cmd package set-home-activity $comp"
if ($out -notmatch 'Success') {
    [Console]::Error.WriteLine("设默认桌面 $comp 没成功：$out")
    exit 1
}
Write-Host "    默认桌面 = $comp"

# 4 最后才放电视链。三个 HOME 候选同时在会让 Android 8 的 chooseBestActivity 抛 IndexOutOfBounds，开机黑屏。
Write-Host '4/7 放出电视链 tv.morefun.mfstarter'
$out = Tv 'pm enable tv.morefun.mfstarter'
if ($out -notmatch 'new state: enabled') {
    [Console]::Error.WriteLine("启用 tv.morefun.mfstarter 没成功：$out")
    exit 1
}

# 5 广告模块：出厂状态是启用的，-KeepAdBlock 就不动它。
if ($KeepAdBlock) {
    Write-Host '5/7 保留广告屏蔽，不动 com.tianci.ad'
} else {
    Write-Host '5/7 恢复广告模块 com.tianci.ad（开机广告会回来）'
    $out = Tv 'pm enable com.tianci.ad'
    if ($out -notmatch 'new state: enabled') {
        [Console]::Error.WriteLine("启用 com.tianci.ad 没成功：$out")
        exit 1
    }
}

# 6 开机脚本还原：原版 bootvideo 覆盖包装层，删掉自建的开机对时与 HDMI 自动切换。
Write-Host '6/7 还原 /system/bin/bootvideo，删掉 clockfix.sh 与 hdmi_auto.sh'
$has = Tv 'test -f /system/bin/bootvideo.real && echo HASREAL'
if ($has -notmatch 'HASREAL') {
    [Console]::Error.WriteLine('电视上没有 /system/bin/bootvideo.real，原版开机视频找不回来，停在这一步，其余改动已生效。')
    exit 1
}
Tv 'mount -o rw,remount /system 2>/dev/null; cp /system/bin/bootvideo.real /system/bin/bootvideo; chmod 755 /system/bin/bootvideo' | Out-Null
Tv 'rm -f /system/bin/clockfix.sh /system/bin/hdmi_auto.sh /data/local/tmp/clockfix.log /data/local/tmp/hdmi_auto.log' | Out-Null
Tv 'settings put global auto_time 1' | Out-Null
$out = Tv 'cmp -s /system/bin/bootvideo /system/bin/bootvideo.real && echo SAME'
if ($out -notmatch 'SAME') {
    [Console]::Error.WriteLine('bootvideo 覆盖后跟原版不一致，检查 /system 是否还是只读。')
    exit 1
}

# 7 重启生效。
if ($NoReboot) {
    Write-Host '7/7 -NoReboot：已还原但没有重启，重启后生效'
} else {
    Write-Host '7/7 重启电视（adb 会断，属正常）'
    try { Tv 'reboot' | Out-Null } catch { }
}

Write-Host '完成。自编译桌面只是被停用，想再开：pm enable com.gathin.tvhome + set-home-activity com.gathin.tvhome/.MainActivity'
exit 0
