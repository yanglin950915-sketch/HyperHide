#!/system/bin/sh
MODDIR=${0%/*}
LOGDIR=/data/adb/hyperhide
mkdir -p "$LOGDIR"
echo "Running read-only HyperOS diagnostics..."
/system/bin/sh "$MODDIR/scripts/audit.sh" "$LOGDIR/latest-report.txt" || exit $?
/system/bin/sh "$MODDIR/scripts/hyperos_interfaces.sh" "$LOGDIR/hyperos-interface-report.txt" || exit $?
echo "Reports generated:"
echo "  $LOGDIR/latest-report.txt"
echo "  $LOGDIR/hyperos-interface-report.txt"
