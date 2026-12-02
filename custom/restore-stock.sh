#!/usr/bin/env bash
# restore-stock.ps1 的 bash 版，逻辑一致：厂商桌面、电视链、广告模块、原版 bootvideo 全部回位。
# 用法：TV_HOST=192.168.1.156 tools 同级运行 bash custom/restore-stock.sh
#       KEEP_AD_BLOCK=1 只还原桌面与开机脚本、继续屏蔽广告；NO_REBOOT=1 只改不重启。
set -eu

: "${TV_HOST:?需要 TV_HOST，例如 TV_HOST=192.168.1.156}"
HERE="$(cd "$(dirname "$0")" && pwd)"
PY="$HERE/../tools/venv/Scripts/python.exe"
[ -x "$PY" ] || PY="$HERE/../tools/venv/bin/python"
[ -x "$PY" ] || { echo "找不到 tools/venv 里的 python，先跑 setup-toolchain"; exit 2; }
TV="$HERE/../tools/tv.py"

tv() { "$PY" -I "$TV" "$1"; }
echo "1/7 放出厂商桌面 com.ktcp.launcher"
tv "pm enable com.ktcp.launcher"
echo "2/7 停用自编译桌面 com.gathin.tvhome"
tv "pm disable-user --user 0 com.gathin.tvhome"
echo "3/7 把默认 HOME 指回厂商桌面"
COMP="$(tv 'cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME' | tr -d '\r' | grep -E '^[A-Za-z][A-Za-z0-9_.]*/[A-Za-z0-9_.$]+' | tail -1)"
case "$COMP" in
  ""|com.gathin.*) echo "解析到的 HOME 组件不对：$COMP，停下来"; exit 1 ;;
esac
tv "cmd package set-home-activity $COMP"
echo "    默认桌面 = $COMP"
echo "4/7 放出电视链 tv.morefun.mfstarter"
tv "pm enable tv.morefun.mfstarter"
if [ "${KEEP_AD_BLOCK:-0}" = "1" ]; then
  echo "5/7 保留广告屏蔽，不动 com.tianci.ad"
else
  echo "5/7 恢复广告模块 com.tianci.ad（开机广告会回来）"
  tv "pm enable com.tianci.ad"
fi
echo "6/7 还原 /system/bin/bootvideo，删掉 clockfix.sh 与 hdmi_auto.sh"
tv "test -f /system/bin/bootvideo.real && echo HASREAL" | grep -q HASREAL || { echo "没有 bootvideo.real，原版找不回来"; exit 1; }
tv "mount -o rw,remount /system 2>/dev/null; cp /system/bin/bootvideo.real /system/bin/bootvideo; chmod 755 /system/bin/bootvideo" >/dev/null
tv "rm -f /system/bin/clockfix.sh /system/bin/hdmi_auto.sh /data/local/tmp/clockfix.log /data/local/tmp/hdmi_auto.log" >/dev/null
tv "settings put global auto_time 1" >/dev/null
if [ "${NO_REBOOT:-0}" = "1" ]; then
  echo "7/7 -NoReboot：已还原但没重启"
else
  echo "7/7 重启电视（adb 会断，属正常）"
  tv "reboot" >/dev/null 2>&1 || true
fi
echo "完成"
