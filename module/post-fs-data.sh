#!/system/bin/sh
LOGDIR=/data/adb/hyperhide
mkdir -p "$LOGDIR"
chmod 0700 "$LOGDIR" 2>/dev/null
echo "[$(date '+%F %T')] post-fs-data: initialized v0.6.0" >> "$LOGDIR/hyperhide.log"
