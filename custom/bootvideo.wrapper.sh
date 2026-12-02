#!/system/bin/sh
# wrapper: HDMI auto-switch daemon + boot clock sync, then the original boot video
setsid sh /system/bin/clockfix.sh >/dev/null 2>&1 &
setsid sh /system/bin/hdmi_auto.sh >/dev/null 2>&1 &
exec /system/bin/bootvideo.real "$@"