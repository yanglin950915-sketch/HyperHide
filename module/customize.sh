#!/system/bin/sh
ui_print "************************************"
ui_print " HyperHide v0.5.0"
ui_print " HyperOS 系统状态只读审计模块（含兼容性诊断）"
ui_print "************************************"
ui_print "- 采集设备与启动状态信息"
ui_print "- 深度检查 HyperOS / Android 系统接口与安全服务注册"
ui_print "- 生成中文审计报告并区分注册、读取和输出状态"
ui_print "- 增加 Root / 应用兼容性可见性审计\n- 只读操作，不修改或伪装系统安全状态"
set_perm_recursive "$MODPATH" 0 0 0755 0644
set_perm "$MODPATH/service.sh" 0 0 0755
set_perm "$MODPATH/post-fs-data.sh" 0 0 0755
set_perm "$MODPATH/action.sh" 0 0 0755
