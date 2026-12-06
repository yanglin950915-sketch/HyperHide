#!/system/bin/sh
LOGDIR=/data/adb/hyperhide
mkdir -p "$LOGDIR"
chmod 0700 "$LOGDIR" 2>/dev/null
echo "[$(date '+%F %T')] post-fs-data: initialized v0.4.1" >> "$LOGDIR/hyperhide.log"
