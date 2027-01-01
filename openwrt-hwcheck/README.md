# OpenWrt 硬件检测入口（预留）
把本目录 usr/ 覆盖进固件 files/ overlay 即可：
- usr/sbin/hw-check.sh 检测脚本（SSH 直接运行 hw-check.sh full）
- LuCI: 系统-硬件全面检测 页面，按钮调用脚本
编译站 OpenWrt 侧尚未接自动注入，手动放 files/ 或等后续接入。
