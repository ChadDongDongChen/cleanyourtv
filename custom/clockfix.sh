#!/system/bin/sh
# 开机自动对时：本机无 RTC 电池，靠 HTTP 响应头里的 Date 校准系统时间
PATH=/system/bin:/system/xbin:/sbin:/vendor/bin
LOG=/data/local/tmp/clockfix.log
log() { echo "$(date '+%Y-%m-%d %H:%M:%S') $*" >> $LOG; }

sync_once() {
  raw=$(curl -sI --max-time 8 http://www.baidu.com 2>/dev/null)
  [ -z "$raw" ] && raw=$(curl -sI --max-time 8 http://www.qq.com 2>/dev/null)
  line=$(echo "$raw" | grep -i '^Date:' | head -1)
  [ -z "$line" ] && return 1
  line=${line#*: }
  set -- $line
  dd=$2; mname=$3; yy=$4; tt=$5
  hh=${tt%%:*}; rest=${tt#*:}; mi=${rest%%:*}; ss=${rest#*:}; ss=${ss%% *}
  case "$mname" in
    Jan) mm=1;; Feb) mm=2;; Mar) mm=3;; Apr) mm=4;; May) mm=5;; Jun) mm=6;;
    Jul) mm=7;; Aug) mm=8;; Sep) mm=9;; Oct) mm=10;; Nov) mm=11;; Dec) mm=12;;
    *) return 1;;
  esac
  dd=$((1$dd-100)); hh=$((1$hh-100)); mi=$((1$mi-100)); ss=$((1$ss-100))
  yy=$((yy)); mm=$((mm))
  hh=$((hh+8))
  if [ $hh -ge 24 ]; then
    hh=$((hh-24)); dd=$((dd+1))
    dim=31
    case $mm in 4|6|9|11) dim=30;; 2) dim=28; if [ $((yy%4)) -eq 0 ] && { [ $((yy%100)) -ne 0 ] || [ $((yy%400)) -eq 0 ]; }; then dim=29; fi;; esac
    if [ $dd -gt $dim ]; then dd=1; mm=$((mm+1)); if [ $mm -gt 12 ]; then mm=1; yy=$((yy+1)); fi; fi
  fi
  date $(printf '%02d%02d%02d%02d%04d.%02d' $mm $dd $hh $mi $yy $ss) >/dev/null 2>&1 || return 1
  return 0
}

log "start (boot clock sync)"
i=0
while [ $i -lt 60 ]; do
  if sync_once; then
    settings put global auto_time 0 >/dev/null 2>&1
    log "synced: $(date)"
    exit 0
  fi
  i=$((i+1))
  sleep 10
done
log "failed: no usable network time after retries"
exit 1