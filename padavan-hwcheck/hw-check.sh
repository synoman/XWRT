#!/bin/sh
# =====================================================================
#  XTools 硬件全面检测 hw-check v2027.01.02.2 (BusyBox ash 兼容, 只读)
#  适用: Padavan / OpenWrt / ImmortalWrt / LEDE / 原厂固件 (MT7621 K2P 等)
#  场景: 测试阶段仅 LAN 口连电脑, WAN/无线未连接也能测。
#        未插线/未连客户端只报 [未连接], 不判故障; 判的是芯片/驱动/
#        接口是否存在、link/速率协商、错误计数、EEPROM/MAC 是否正常。
#  用法: sh hw-check.sh          菜单
#        sh hw-check.sh full     全面检测并存报告 /tmp/hw-check-report.txt
#        sh hw-check.sh eth|wifi|sys|led   单项检测
#  原则: 默认全部只读, 不改配置/不重启/不刷写; LED 点亮测试单独确认。
# =====================================================================
HW_VER="v2027.01.02.2"
HW_OK=0; HW_WARN=0; HW_BAD=0; HW_NA=0
HW_REPORT=/tmp/hw-check-report.txt
have() { command -v "$1" >/dev/null 2>&1; }
ok()   { HW_OK=$((HW_OK+1));   echo "  [正常] $1"; }
warn() { HW_WARN=$((HW_WARN+1)); echo "  [注意] $1"; }
bad()  { HW_BAD=$((HW_BAD+1));  echo "  [问题] $1"; }
na()   { HW_NA=$((HW_NA+1));    echo "  [未连接] $1"; }
info() { echo "         $1"; }
sec()  { echo ""; echo "--- $1 ---"; }
nv()   { have nvram && nvram get "$1" 2>/dev/null; }
uciq() { have uci && uci -q get "$1" 2>/dev/null; }
rd()   { cat "$1" 2>/dev/null; }

# 环境自动检测
HW_ENV="未知/原厂"
if [ -f /etc/openwrt_release ]; then HW_ENV="OpenWrt"
elif have nvram && [ -d /etc/storage ]; then HW_ENV="Padavan"
elif have nvram; then HW_ENV="Padavan/华硕系(nvram)"; fi

hw_header() {
    echo "========================================"
    echo "  XTools 硬件全面检测 $HW_VER"
    echo "  环境: $HW_ENV  内核: $(uname -r 2>/dev/null)  时间: $(date '+%Y-%m-%d %H:%M:%S' 2>/dev/null)"
    MODEL=$(rd /tmp/sysinfo/model); [ -n "$MODEL" ] || MODEL=$(nv model)
    [ -n "$MODEL" ] || MODEL=$(grep -m1 -iE '^(machine|hardware)[[:space:]]*:' /proc/cpuinfo 2>/dev/null | cut -d: -f2- | sed 's/^ //')
    echo "  设备: ${MODEL:-未知}"
    echo "========================================"
}

# ---------- 系统: CPU/内存/Flash/温度/存储 ----------
hw_sys() {
    sec "系统 CPU / 内存 / Flash / 温度"
    CPU=$(grep -m1 -iE 'model name|system type|cpu model' /proc/cpuinfo 2>/dev/null | cut -d: -f2- | sed 's/^ //')
    CORES=$(grep -c '^processor' /proc/cpuinfo 2>/dev/null)
    info "CPU: ${CPU:-未知}  核数: ${CORES:-?}"
    [ -n "$CORES" ] && [ "$CORES" -ge 1 ] 2>/dev/null && ok "CPU 核数 $CORES" || warn "读不到 CPU 核数"
    info "负载: $(awk '{print $1" "$2" "$3}' /proc/loadavg 2>/dev/null)  运行: $(awk '{printf "%d天%d时%d分",$1/86400,($1%86400)/3600,($1%3600)/60}' /proc/uptime 2>/dev/null)"
    MT=$(awk '/^MemTotal:/{print int($2/1024)}' /proc/meminfo 2>/dev/null)
    MA=$(awk '/^MemAvailable:/{print int($2/1024)}' /proc/meminfo 2>/dev/null)
    [ -n "$MA" ] || MA=$(awk '/^MemFree:/{print int($2/1024)}' /proc/meminfo 2>/dev/null)
    if [ -n "$MT" ] && [ "$MT" -gt 0 ] 2>/dev/null; then
        ok "内存 共 ${MT}MB 可用 ${MA:-?}MB"
    else warn "读不到内存信息"; fi
    # Flash: MTD 分区
    if [ -r /proc/mtd ]; then
        info "MTD 分区:"; sed 's/^/           /' /proc/mtd 2>/dev/null
        TOT=$(awk 'NR>1{gsub(/:/,"",$2); s+=strtonum("0x"$2)} END{printf "%d", s/1048576}' /proc/mtd 2>/dev/null)
        # BusyBox awk 可能无 strtonum, 失败则不报总数
        case "$TOT" in ''|*[!0-9]*|0) info "Flash 分区可读 (总数未算)" ;;
            *) ok "Flash MTD 合计约 ${TOT}MB" ;; esac
        grep -qiE 'factory|eeprom|art|permanent' /proc/mtd && ok "EEPROM/Factory 分区存在" \
            || warn "未见 factory/eeprom 分区 (无线校准数据可能在别处)"
    else warn "无 /proc/mtd (eMMC/x86 或权限受限)"; fi
    df -h / /overlay /etc/storage 2>/dev/null | sed 's/^/           /'
    # 温度
    TF=0
    for z in /sys/class/thermal/thermal_zone*/temp; do
        [ -r "$z" ] || continue; TF=1; TV=$(rd "$z")
        case "$TV" in ''|*[!0-9-]*) continue;; esac
        [ "$TV" -gt 1000 ] && TV=$((TV/1000))
        if [ "$TV" -ge 95 ]; then bad "温度 ${TV}C 过高"
        elif [ "$TV" -ge 80 ]; then warn "温度 ${TV}C 偏高"
        else ok "温度 ${TV}C"; fi
    done
    [ "$TF" = 0 ] && info "无温度传感器读数 (MT7621 多数无, 正常)"
    # 内核日志硬件错误
    if have dmesg; then
        ERR=$(dmesg 2>/dev/null | grep -ciE 'I/O error|mtd.*error|nand.*bad|mmc.*error|segfault|Oops')
        [ "${ERR:-0}" -gt 0 ] 2>/dev/null && warn "内核日志有 $ERR 条硬件/崩溃相关记录 (dmesg 查看)" \
            || ok "内核日志无明显硬件错误"
    fi
}

# ---------- 有线: WAN/LAN 口 link/速率/错误计数 ----------
hw_eth() {
    sec "有线接口 WAN/LAN (仅 LAN 连电脑时, 其余口未连接属正常)"
    FOUND=0; LINKED=0
    for d in /sys/class/net/*; do
        [ -d "$d" ] || continue; IF=${d##*/}
        # 只查真实物理口 (eth/lan/wan/enp 等); 虚拟/桥/隧道/无线内部接口
        # (mld/soc/ifb/ip_vti/oam/pon/idm/nbif/sw/wifi/br0 等) 不查, 其 MAC 全零/未连接属正常
        case "$IF" in *.*) continue;; esac
        case "$IF" in eth[0-9]*|lan|lan[0-9]*|wan|wan[0-9]*|en[ops][0-9]*|enx[0-9a-f]*|ge[0-9]*|xe[0-9]*|gmac[0-9]*|sfp[0-9]*) : ;; *) continue;; esac
        FOUND=$((FOUND+1))
        MAC=$(rd "$d/address"); CAR=$(rd "$d/carrier"); SPD=$(rd "$d/speed"); DUP=$(rd "$d/duplex")
        RXE=$(rd "$d/statistics/rx_errors"); TXE=$(rd "$d/statistics/tx_errors")
        RXD=$(rd "$d/statistics/rx_dropped"); TXD=$(rd "$d/statistics/tx_dropped")
        RXB=$(rd "$d/statistics/rx_bytes"); TXB=$(rd "$d/statistics/tx_bytes")
        DRV=""; [ -e "$d/device/driver" ] && DRV=$(readlink "$d/device/driver" 2>/dev/null); DRV=${DRV##*/}
        if [ "$CAR" = "1" ]; then
            LINKED=$((LINKED+1))
            ok "$IF 已连接 速率 ${SPD:-?}Mbps ${DUP:-} MAC ${MAC:-?} 驱动 ${DRV:-?}"
            case "$SPD" in 1000|2500|5000|10000) : ;;
                100) warn "$IF 只协商到 100Mbps (查网线/对端/口针脚, 千兆口应为 1000)" ;;
                10) bad "$IF 只协商到 10Mbps, 网线或口有问题" ;; esac
        else
            na "$IF 未插线/无 link MAC ${MAC:-?} 驱动 ${DRV:-?} (测试阶段正常, 插线后应变已连接)"
        fi
        info "     收发字节 rx=${RXB:-?} tx=${TXB:-?} 错误 rx_err=${RXE:-?} tx_err=${TXE:-?} 丢弃 rx_drop=${RXD:-?} tx_drop=${TXD:-?}"
        if [ "${RXE:-0}" -gt 0 ] 2>/dev/null || [ "${TXE:-0}" -gt 0 ] 2>/dev/null; then
            warn "$IF 有错误计数 (换网线复测, 持续增长说明线/口/对端问题)"
        fi
        case "$MAC" in ""|00:00:00:00:00:00) bad "$IF MAC 为空/全零, EEPROM 可能损坏";; esac
    done
    [ "$FOUND" = 0 ] && warn "未识别到常见命名的物理口 (eth/lan/wan/enp 等), 可能命名特殊, 人工核对 /sys/class/net" || info "有线接口共 $FOUND 个, 已连接 $LINKED 个"
    [ "$LINKED" = 0 ] && warn "没有已连接的有线口 (若 LAN 已连电脑, 查网线和电脑网卡)"
    # 交换机端口级状态 (有工具才查)
    if have swconfig; then
        info "swconfig 交换机端口:"; swconfig list 2>/dev/null | sed 's/^/           /'
        for s in $(swconfig list 2>/dev/null | awk '{print $2}'); do
            swconfig dev "$s" show 2>/dev/null | grep -E 'port:|link:' | sed 's/^/           /'
        done
    fi
    if have ethtool; then
        for d in /sys/class/net/eth*; do [ -d "$d" ] || continue; IF=${d##*/}
            info "ethtool $IF:"; ethtool "$IF" 2>/dev/null | grep -E 'Speed|Duplex|Link detected|Auto-negotiation' | sed 's/^/           /'
        done
    fi
    # MT7621 内置交换机提示
    grep -qi 'mt7530\|mt7621' /proc/cpuinfo /proc/device-tree/model 2>/dev/null && \
        info "MT7621 内置 MT7530 交换机: WAN/LAN 共用 eth 口时逐口插线看 carrier 变化验口"
}

# ---------- 无线: 芯片/驱动/射频/EEPROM ----------
hw_wifi() {
    sec "无线芯片 / 驱动 / 射频 (未连客户端属正常, 测的是射频是否起得来)"
    # 驱动模块
    if [ -r /proc/modules ]; then
        MODS=$(awk '{print $1}' /proc/modules 2>/dev/null | grep -iE 'mt76|mt7615|mt7621|mt7622|mt7915|mt7996|ath|brcm|rt2860|ralink|mac80211|cfg80211' | tr '\n' ' ')
        [ -n "$MODS" ] && ok "无线相关模块已加载: $MODS" || warn "未见无线模块 (可能编进内核或驱动未加载)"
    fi
    # phy / 接口
    PHY=0; for p in /sys/class/ieee80211/*; do [ -d "$p" ] || continue; PHY=$((PHY+1)); info "phy: ${p##*/}"; done
    WIF=""
    for d in /sys/class/net/*; do IF=${d##*/}
        case "$IF" in ra*|rai*|apcli*|wlan*|wl*) WIF="$WIF $IF";; esac
    done
    if [ -n "$WIF" ]; then ok "无线接口存在:$WIF"
    elif [ "$PHY" -gt 0 ]; then warn "有 phy 但无无线接口 (无线可能被关闭, 后台开启后复测)"
    else bad "无无线接口也无 phy, 无线芯片/驱动异常 (先确认后台无线已开启)"; fi
    for IF in $WIF; do
        MAC=$(rd "/sys/class/net/$IF/address"); CAR=$(rd "/sys/class/net/$IF/carrier")
        OP=$(rd "/sys/class/net/$IF/operstate"); FL=$(rd "/sys/class/net/$IF/flags")
        case "$FL" in 0x[0-9a-fA-F]*) : ;; *) FL=0 ;; esac
        info "$IF MAC ${MAC:-?} carrier=${CAR:-?} 状态 ${OP:-?}"
        # 未启用接口 (访客 ra1/rax1、down 的 wlan 等) MAC 全零属正常, 只查已启用 (up) 的
        if [ "$OP" = "up" ] || [ $((FL & 1)) -ne 0 ]; then
            case "$MAC" in ""|00:00:00:00:00:00) bad "$IF MAC 全零, EEPROM/校准数据可能损坏";; esac
        fi
        if have iwconfig; then iwconfig "$IF" 2>/dev/null | grep -E 'ESSID|Mode|Frequency|Access Point|Tx-Power|Bit Rate' | sed 's/^/           /'; fi
        if have iw; then iw dev "$IF" info 2>/dev/null | grep -E 'ssid|channel|type|txpower' | sed 's/^/           /'; fi
    done
    [ -r /proc/net/wireless ] && { info "/proc/net/wireless:"; sed 's/^/           /' /proc/net/wireless; }
    # 射频开关
    if have rfkill; then rfkill list 2>/dev/null | sed 's/^/           /'
        rfkill list 2>/dev/null | grep -qi 'blocked: yes' && warn "rfkill 射频被软/硬关闭" || ok "rfkill 未阻断射频"
    fi
    # 配置侧: Padavan nvram / OpenWrt uci
    if [ "$HW_ENV" != "OpenWrt" ] && have nvram; then
        info "2.4G SSID=$(nv rt_ssid) 信道=$(nv rt_channel) KV=$(nv rt_HT_80211KV) R=$(nv rt_HT_80211R) 加密=$(nv rt_auth_mode)/$(nv rt_crypto)"
        info "5G   SSID=$(nv wl_ssid) 信道=$(nv wl_channel) KV=$(nv wl_HT_80211KV) R=$(nv wl_HT_80211R) 加密=$(nv wl_auth_mode)/$(nv wl_crypto)"
        info "工作模式 sw_mode=$(nv sw_mode) LAN=$(nv lan_ipaddr) WAN MAC=$(nv wan_hwaddr) LAN MAC=$(nv lan_hwaddr)"
    fi
    if [ "$HW_ENV" = "OpenWrt" ]; then
        uci show wireless 2>/dev/null | grep -E 'ssid=|channel=|disabled=|htmode=|encryption=' | sed 's/^/           /'
    fi
    # EEPROM/Factory 内容抽查 (只读前 64 字节, 全 FF/全 00 为坏)
    for m in /dev/mtd*; do
        [ -c "$m" ] || continue
        NAME=$(awk -v d="${m#/dev/}" '$1==d":"{gsub(/"/,"",$4); print $4}' /proc/mtd 2>/dev/null)
        case "$NAME" in *factory*|*eeprom*|*art*|*permanent*|*Factory*|*EEPROM*)
            HEX=$(dd if="$m" bs=64 count=1 2>/dev/null | od -An -tx1 2>/dev/null | tr -d ' \n')
            if [ -z "$HEX" ]; then warn "$m ($NAME) 读不出数据"
            elif echo "$HEX" | grep -qE '^(ff)+$|^(00)+$'; then bad "$m ($NAME) 内容全 FF/全 00, EEPROM 已损坏/未写入"
            else ok "$m ($NAME) EEPROM 有数据 (前64字节非空)"; info "     ${HEX}"; fi ;;
        esac
    done
    # 无线相关内核日志
    if have dmesg; then
        dmesg 2>/dev/null | grep -iE 'mt7615|mt76|80211|wifi|wlan|ra0|rai0' | tail -5 | sed 's/^/           /'
        dmesg 2>/dev/null | grep -qiE 'firmware.*fail|failed to load.*firmware|eeprom.*(fail|invalid|corrupt)' \
            && bad "内核日志有无线固件/EEPROM 加载失败" || ok "内核日志无无线固件加载失败"
    fi
    info "射频实测: 手机搜 SSID 能看到且信号随距离变化 = 射频正常; 搜不到先查无线开关/信道/国家码"
}

# ---------- LED / 按钮 ----------
hw_led() {
    sec "LED / 按钮"
    N=0
    for l in /sys/class/leds/*; do [ -d "$l" ] || continue; N=$((N+1))
        info "LED ${l##*/} 亮度=$(rd $l/brightness) 触发=$(rd $l/trigger | sed 's/.*\[\([^]]*\)\].*/\1/')"
    done
    [ "$N" -gt 0 ] && ok "LED 共 $N 个可控" || info "无 /sys/class/leds (Padavan 多由驱动直控, 看实物灯)"
    if [ -r /proc/interrupts ]; then
        grep -iE 'button|reset|wps|gpio' /proc/interrupts | sed 's/^/           /'
    fi
    for e in /sys/class/input/event*/device/name; do [ -r "$e" ] && info "输入设备: $(rd $e)"; done
    [ -d /sys/class/gpio ] && info "GPIO: $(ls /sys/class/gpio 2>/dev/null | tr '\n' ' ')"
    info "按钮实测: 短按 WPS/复位看灯或日志变化; 长按复位会恢复出厂, 测试阶段慎用"
}

hw_led_test() {
    echo "LED 点亮测试: 每个 LED 依次亮 1 秒 (只改亮度, 测完恢复)"
    for l in /sys/class/leds/*; do [ -d "$l" ] || continue
        OLD=$(rd "$l/brightness"); MAX=$(rd "$l/max_brightness"); [ -n "$MAX" ] || MAX=255
        echo "  ${l##*/} 亮"; echo "$MAX" > "$l/brightness" 2>/dev/null; sleep 1
        echo "${OLD:-0}" > "$l/brightness" 2>/dev/null
    done
    echo "LED 测试完成"
}

hw_summary() {
    echo ""; echo "========================================"
    echo "  汇总: 正常 $HW_OK / 注意 $HW_WARN / 问题 $HW_BAD / 未连接 $HW_NA"
    if [ "$HW_BAD" -gt 0 ]; then echo "  结论: 有问题项, 先看上面 [问题] 行"
    elif [ "$HW_WARN" -gt 0 ]; then echo "  结论: 硬件基本正常, [注意] 项逐个确认"
    else echo "  结论: 硬件检测通过 (未连接项插线/连客户端后复测)"; fi
    echo "========================================"
}

hw_full() {
    HW_OK=0; HW_WARN=0; HW_BAD=0; HW_NA=0
    hw_header; hw_sys; hw_eth; hw_wifi; hw_led; hw_summary
}

hw_menu() {
    while true; do
        hw_header
        echo "  1) 全面检测 (系统+有线+无线+LED/按钮)"
        echo "  2) 全面检测并保存报告到 $HW_REPORT"
        echo "  3) 有线 WAN/LAN 口"
        echo "  4) 无线芯片/驱动/射频/EEPROM"
        echo "  5) 系统 CPU/内存/Flash/温度"
        echo "  6) LED/按钮信息"
        echo "  7) LED 点亮测试 (依次亮1秒)"
        echo "  0) 返回"
        printf "请选择: "; read c
        case "$c" in
            1) hw_full ;;
            2) hw_full | tee "$HW_REPORT"; echo "报告已存 $HW_REPORT" ;;
            3) HW_OK=0;HW_WARN=0;HW_BAD=0;HW_NA=0; hw_eth; hw_summary ;;
            4) HW_OK=0;HW_WARN=0;HW_BAD=0;HW_NA=0; hw_wifi; hw_summary ;;
            5) HW_OK=0;HW_WARN=0;HW_BAD=0;HW_NA=0; hw_sys; hw_summary ;;
            6) HW_OK=0;HW_WARN=0;HW_BAD=0;HW_NA=0; hw_led; hw_summary ;;
            7) printf "确认点亮测试? 输入 y: "; read a; [ "$a" = "y" ] && hw_led_test ;;
            0) return ;;
            *) echo "请输入 0-7" ;;
        esac
    done
}

# 被 xtools.sh source 时只定义函数 (HWCHECK_LIB=1), 直接运行时进菜单/单项
if [ "${HWCHECK_LIB:-0}" != "1" ]; then
    case "${1:-menu}" in
        full) hw_full | tee "$HW_REPORT"; echo "报告已存 $HW_REPORT" ;;
        eth) hw_header; hw_eth; hw_summary ;;
        wifi) hw_header; hw_wifi; hw_summary ;;
        sys) hw_header; hw_sys; hw_summary ;;
        led) hw_header; hw_led; hw_summary ;;
        ledtest) hw_led_test ;;
        *) hw_menu ;;
    esac
fi
