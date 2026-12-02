# 把电视还原成出厂样子（撤销本仓库 custom/ 里的所有改动）

只撤本机的定制，不动上游的其它东西。执行完会重启电视。

```powershell
powershell -ExecutionPolicy Bypass -File custom\restore-stock.ps1 -TvHost 192.168.1.156
```

默认会把广告模块 `com.tianci.ad` 也恢复（即开机广告重新出现，这是出厂状态）。如果只想还原桌面/开机脚本、继续屏蔽广告：

```powershell
powershell -ExecutionPolicy Bypass -File custom\restore-stock.ps1 -TvHost 192.168.1.156 -KeepAdBlock
```

加了 `-NoReboot` 就只改不重启，方便自己先看一眼。

## 脚本做了什么（顺序不能乱）

1. `pm enable com.ktcp.launcher`：先把厂商桌面放出来（此时桌面上有两个 HOME 候选，先不解析）
2. `pm disable-user com.gathin.tvhome`：撤掉自编译桌面，现在 HOME 只剩厂商桌面
3. `cmd package resolve-activity -a MAIN -c HOME` 拿到厂商桌面的组件名，`set-home-activity` 设为默认
4. `pm enable tv.morefun.mfstarter`：最后才放电视链，避免 Android 8 的 `chooseBestActivity` 因三个候选抛 `IndexOutOfBoundsException` 导致开机黑屏
5. 如果没给 `-KeepAdBlock`，`pm enable com.tianci.ad`
6. `/system/bin/bootvideo.real` 覆盖回 `/system/bin/bootvideo`，再删掉 `/system/bin/clockfix.sh`、`/system/bin/hdmi_auto.sh`（开机不再自动对时、不再自动切信号源）
7. `settings put global auto_time 1`：交还给系统自带 NTP
8. 重启

## 之后想重新打开定制

- 自编译桌面还在（只是被 disable）：`adb shell "pm enable com.gathin.tvhome"`，再 `cmd package set-home-activity com.gathin.tvhome/.MainActivity`，然后 `pm disable-user com.ktcp.launcher`、`pm disable-user tv.morefun.mfstarter`
- 开机对时：`adb push custom/clockfix.sh /data/local/tmp/` → `cp /data/local/tmp/clockfix.sh /system/bin/ && chmod 755`
- 主题：`tools\theme.ps1 -TvHost <ip> custom\theme`（`custom\theme` 里是 `config.json` + `wallpaper.jpg`）

## 停用/恢复包级别的兜底

纯粹按包清单恢复，用上游脚本即可（`custom/debloat-70puf7295.txt` 就是本机的清单）：

```powershell
powershell -ExecutionPolicy Bypass -File tools\restore.ps1 -TvHost 192.168.1.156 custom\debloat-70puf7295.txt
```
