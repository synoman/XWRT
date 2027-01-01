#!/bin/sh
# Padavan SSH 登录横幅增强 v2027.01.02.1 (BusyBox ash, 只读, 快速)
# 显示: 工作模式 / SSID(2.4G/5G)+信道+KVR / WAN口速率 / LAN口数量及各口速率 /
#       温度 / 网关DNS / DHCP租约数 / storage剩余。无传感器/无数据时明说, 不编造。
# 端口速率: 本机 httpd 的 status_lanlink.asp (idx0=WAN, idx1-4=LAN1-4,
#   Padavan 交换机页同源数据); 取不到时退回 /sys/class/net eth* carrier/speed。
[ -n "$MOTD_EXTRA_DONE" ] && return 0 2>/dev/null
MOTD_EXTRA_DONE=1; export MOTD_EXTRA_DONE
case "$-" in *i*) ;; *) [ "$1" = "force" ] || exit 0 ;; esac

nv() { nvram get "$1" 2>/dev/null; }
onoff() { [ "$1" = "1" ] && echo "开" || echo "关"; }

# 工作模式 sw_mode: 1=路由 3=AP/中继(向导同口径, apcli 开=中继) 4=AP(sysinfo.sh 口径)
MODE=$(nv sw_mode)
case "$MODE" in
  1) MODE_T="路由模式" ;;
  3) if [ "$(nv rt_mode_x)" = "3" ] || [ "$(nv wl_mode_x)" = "3" ] || [ "$(nv apcli_enable)" = "1" ]; then
       MODE_T="中继模式"; else MODE_T="AP模式"; fi ;;
  4) MODE_T="AP模式" ;;
  2) MODE_T="中继模式" ;;
  *) MODE_T="模式${MODE:-未知}" ;;
esac

# 温度: thermal_zone (MT7621 多数无传感器)
TEMP=""
for z in /sys/class/thermal/thermal_zone*/temp; do
  [ -r "$z" ] || continue
  TV=$(cat "$z" 2>/dev/null)
  case "$TV" in ''|*[!0-9-]*) continue ;; esac
  [ "$TV" -gt 1000 ] && TV=$((TV/1000))
  TEMP="${TV}°C"; break
done
[ -n "$TEMP" ] || TEMP="无传感器"

# 端口速率
PORTS=""
if command -v wget >/dev/null 2>&1; then
  PORTS=$(wget -q -T 2 -O - http://127.0.0.1/status_lanlink.asp 2>/dev/null)
fi
port_st() {
  # $1=idx; 输出如 1000Mbps / No Link; 取不到输出空
  echo "$PORTS" | sed -n "s/.*ether_link_status.*idx==$1) return '\([^']*\)'.*/\1/p" | head -1
}
WAN_ST=$(port_st 0)
LAN_LINE=""; LAN_N=0; LAN_UP=0
i=1
while [ $i -le 4 ]; do
  ST=$(port_st $i)
  if [ -n "$ST" ]; then
    LAN_N=$((LAN_N+1))
    case "$ST" in
      *"No Link"*|*"No link"*) LAN_LINE="$LAN_LINE LAN$i:未连接" ;;
      *) LAN_UP=$((LAN_UP+1))
         SPD=$(echo "$ST" | sed 's/[^0-9].*//')
         LAN_LINE="$LAN_LINE LAN$i:${SPD}Mbps" ;;
    esac
  fi
  i=$((i+1))
done
if [ -z "$WAN_ST" ] && [ "$LAN_N" = 0 ]; then
  # 退回 sysfs (交换机机型只能看到 CPU 口聚合状态)
  WAN_ST=""
  for d in /sys/class/net/eth*; do
    [ -d "$d" ] || continue
    IF=${d##*/}; CAR=$(cat "$d/carrier" 2>/dev/null); SPD=$(cat "$d/speed" 2>/dev/null)
    if [ "$CAR" = "1" ]; then LAN_LINE="$LAN_LINE $IF:${SPD:-?}Mbps"; LAN_UP=$((LAN_UP+1));
    else LAN_LINE="$LAN_LINE $IF:未连接"; fi
    LAN_N=$((LAN_N+1))
  done
  WAN_T="见有线口"
else
  case "$WAN_ST" in
    *"No Link"*|*"No link"*|"") WAN_T="未连接" ;;
    *) WAN_T="$(echo "$WAN_ST" | sed 's/[^0-9].*//')Mbps" ;;
  esac
fi

# DHCP 租约数 / storage 剩余
LEASES=0
[ -r /tmp/dnsmasq.leases ] && LEASES=$(grep -c . /tmp/dnsmasq.leases 2>/dev/null)
STOR=$(df -h /etc/storage 2>/dev/null | awk 'NR==2{print $4}')
GW=$(nv lan_gateway); [ -n "$GW" ] || GW=$(route -n 2>/dev/null | awk '$1=="0.0.0.0"{print $2; exit}')
DNS=$(nv lan_dns); [ -n "$DNS" ] || DNS=$(awk '/^nameserver/{print $2; exit}' /etc/resolv.conf 2>/dev/null)

G='\033[0;32m'; C='\033[0;36m'; Y='\033[0;33m'; N='\033[0m'
printf "${C}工作模式  :${N} %s    ${C}温度:${N} %s    ${C}DHCP租约:${N} %s    ${C}storage剩余:${N} %s\n" \
  "$MODE_T" "$TEMP" "${LEASES:-0}" "${STOR:-未知}"
printf "${C}无线 2.4G :${N} SSID=%s 信道=%s KV=%s R=%s\n" \
  "$(nv rt_ssid)" "$(nv rt_channel)" "$(onoff "$(nv rt_HT_80211KV)")" "$(onoff "$(nv rt_HT_80211R)")"
printf "${C}无线 5G   :${N} SSID=%s 信道=%s KV=%s R=%s\n" \
  "$(nv wl_ssid)" "$(nv wl_channel)" "$(onoff "$(nv wl_HT_80211KV)")" "$(onoff "$(nv wl_HT_80211R)")"
printf "${C}WAN口     :${N} %s    ${C}网关:${N} %s    ${C}DNS:${N} %s\n" \
  "$WAN_T" "${GW:-未知}" "${DNS:-未知}"
printf "${C}LAN口     :${N} 共%s个 已连接%s个:%s\n" "$LAN_N" "$LAN_UP" "$LAN_LINE"
printf "${Y}提示: hw-check.sh full 硬件全面检测 | 工作模式向导在后台 系统管理-工作模式${N}\n"
