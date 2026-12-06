#!/system/bin/sh
ui_print "************************************"
ui_print " HyperHide v0.3.0"
ui_print " HyperOS 系统状态只读审计模块"
ui_print "************************************"
ui_print "- 采集设备与启动状态信息"
ui_print "- 检查 HyperOS / Android 系统接口"
ui_print "- 自动生成中文说明的审计报告"
ui_print "- 只读操作，不修改系统安全状态"
set_perm_recursive "$MODPATH" 0 0 0755 0644
set_perm "$MODPATH/service.sh" 0 0 0755
set_perm "$MODPATH/post-fs-data.sh" 0 0 0755
set_perm "$MODPATH/action.sh" 0 0 0755
