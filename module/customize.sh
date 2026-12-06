#!/system/bin/sh
ui_print "*******************************"
ui_print "       HyperHide v0.2.0"
ui_print "*******************************"
ui_print "- Xiaomi 17 Pro / HyperOS diagnostics"
ui_print "- Read-only; no device state changes"
set_perm_recursive "$MODPATH" 0 0 0755 0644
set_perm "$MODPATH/service.sh" 0 0 0755
set_perm "$MODPATH/post-fs-data.sh" 0 0 0755
set_perm "$MODPATH/action.sh" 0 0 0755
