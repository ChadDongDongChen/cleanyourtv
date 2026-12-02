# 本机（飞利浦 70PUF7295/T3）落地改动的归档

目标机型：Philips 70PUF7295_T3，Android 8.0（API 26），HiSilicon V810，1920x1080 / 320dpi。
本目录只放**电视端**（/system、/data）才存在的文件与配置，launcher 的源码改动直接在仓库 `launcher/` 里。

## 一、桌面（launcher）改动要点

- `launcher/app/src/main/res/values/config.xml`
  - `dock_apps` 换成这台机器实际用的 6 个：电视中心 / 手机投屏 / 应用商城 / 语音助手 / SmartTube / Jellyfin
  - `hidden_apps` 只保留 `com.tpv.jdwl.showqrcode`（小京鱼）
  - `live_tv_package` 留空（海思板没有 tuner 应用）
  - `source_panel_service` / `source_panel_action` 指向新增的 `SourceSwitchActivity`
- `launcher/app/src/main/AndroidManifest.xml`：注册 `SourceSwitchActivity`、`UserDictionaryProvider`
- `launcher/app/src/main/java/com/gathin/tvhome/SourceSwitchActivity.java`：信号源切换面板
- `launcher/app/src/main/java/com/gathin/tvhome/UserDictionaryProvider.java`：输入法用户词典提供者
- `res/values/strings.xml`、`res/values-zh-rCN/strings.xml`：中文文案补充

## 二、电视端脚本

| 文件 | 电视端路径 | 说明 |
| --- | --- | --- |
| `clockfix.sh` | `/system/bin/clockfix.sh` | 开机对时。本机没有 RTC 电池，关机后系统时间归零（1970/2021），桌面读不到有效日期就不显示时钟。脚本开机后每 10 秒重试，联网后从 HTTP 响应头的 `Date` 取标准时间，换算成北京时间（+8）后 `date` 写回系统时间，并关掉 `auto_time` 避免厂商 NTP 把时间改乱。日志：`/data/local/tmp/clockfix.log` |
| `bootvideo.wrapper.sh` | `/system/bin/bootvideo` | 开机脚本包装层：后台拉起 `clockfix.sh` 和 `hdmi_auto.sh`，然后 `exec /system/bin/bootvideo.real`。原版在 `/system/bin/bootvideo.real` |
| `hdmi_auto.sh` | `/system/bin/hdmi_auto.sh` | HDMI 信号自动切换：轮询 `/proc/hisi/msp/hdmirx` 与 `/proc/hisi/hippo/sourceManage`，信号稳定 2 秒后拉起 `com.xmic.sourcechangeservice`。日志：`/data/local/tmp/hdmi_auto.log`（该文件未归档，电视在线时可 `adb pull /system/bin/hdmi_auto.sh` 取回） |
| `theme/config.json` | `/data/data/com.gathin.tvhome/files/config.json` | 可爱风主题配置（无 `hidden_apps`，dock 6 个，`source_panel_service` 指向 SourceSwitchActivity） |
| `theme/wallpaper.jpg` | `/data/data/com.gathin.tvhome/files/wallpaper.jpg` | 主界面背景图（`preview.jpg` 是低码率预览，仅供查看） |

推送方式（本机 root adb 可用）：

```sh
adb push clockfix.sh /data/local/tmp/ && adb shell "cp /data/local/tmp/clockfix.sh /system/bin/ && chmod 755 /system/bin/clockfix.sh"
adb push bootvideo.wrapper.sh /data/local/tmp/ && adb shell "cp /data/local/tmp/bootvideo.wrapper.sh /system/bin/bootvideo && chmod 755 /system/bin/bootvideo"
adb push theme/config.json /data/local/tmp/ && adb shell "cp /data/local/tmp/config.json /data/data/com.gathin.tvhome/files/config.json && chown u0_a5 /data/data/com.gathin.tvhome/files/config.json && chmod 600 /data/data/com.gathin.tvhome/files/config.json"
adb push theme/wallpaper.jpg /data/local/tmp/ && adb shell "cp /data/local/tmp/wallpaper.jpg /data/data/com.gathin.tvhome/files/wallpaper.jpg && chown u0_a5 /data/data/com.gathin.tvhome/files/wallpaper.jpg && chmod 600 /data/data/com.gathin.tvhome/files/wallpaper.jpg"
adb shell "am force-stop com.gathin.tvhome; am start -n com.gathin.tvhome/.MainActivity"
```

整份主题也可以直接用上游脚本推送（会一并处理 config 与 wallpaper）：`tools\theme.ps1 -TvHost <ip> custom\theme`。

> 背景图由我们俩的合影生成，源素材（`kawaii-theme/source/us-photo.jpg`）属于私人照片，**没有**放进这个公开仓库；仓库里只有成图 `wallpaper.jpg`。

## 三、本机停用的包（`pm list packages -d`）

```
com.tianci.ad               # 广告模块（APP_CCAD），开机广告就是它，禁掉后不再弹
com.ktcp.launcher           # 腾讯厂商桌面，与自编译桌面抢 HOME 会导致开机黑屏，必须保持禁用
tv.morefun.mfstarter        # 电视链（推荐/广告启动器），同上，必须保持禁用
```

**千万不要禁用：** `com.hisilicon.android.hiRMService`（电视中心）——遥控器电源键/待机由它处理，禁用后电源键失效。
`com.hisilicon.miracast`（手机投屏）、`com.ktcp.aiagent`（语音助手）、`com.tpv.jdwl.showqrcode`（小京鱼）也不要禁用，图标要留在桌面。

恢复：

```sh
adb shell "pm enable com.tianci.ad"                  # 恢复广告模块（会重新开始弹开机广告）
adb shell "pm enable com.ktcp.launcher tv.morefun.mfstarter"  # 恢复会黑屏，需再禁用回去
```

## 四、默认 HOME

```sh
adb shell "cmd package set-home-activity com.gathin.tvhome/.MainActivity"
adb shell "cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME"
```

必须唯一解析到 `com.gathin.tvhome/.MainActivity`；同时存在多个 HOME 候选时，Android 8 的 PMS `chooseBestActivity` 会抛 `IndexOutOfBoundsException`，开机直接黑屏。

## 五、其它

- `电视整理记录.md`：整机梳理过程与踩坑记录
- `debloat-*.txt`：各批次停用清单与对应标签
- 电视 DHCP 地址会漂移，本文记录的 `192.168.1.157` 现已变为 `192.168.1.156`，建议在路由器上做静态绑定

## 六、还原出厂

```powershell
powershell -ExecutionPolicy Bypass -File custom\restore-stock.ps1 -TvHost 192.168.1.156
```

会依次：放出厂商桌面 → 停用自编译桌面 → 把默认 HOME 指回厂商桌面 → 放出电视链 → 恢复广告模块 → 用 `bootvideo.real` 覆盖回开机脚本并删掉 `clockfix.sh`/`hdmi_auto.sh` → `auto_time 1` → 重启。加 `-KeepAdBlock` 就只还原桌面和开机脚本、继续屏蔽广告；加 `-NoReboot` 只改不重启。细节和手动兜底见 `restore-stock.md`，bash 版是 `restore-stock.sh`。
