<!DOCTYPE html>
<html><head><meta charset="utf-8"><title>硬件全面检测</title>
<style>
body{font-family:sans-serif;background:rgba(20,24,32,.92);color:#eee;margin:20px}
.box{border:1px solid #555;border-radius:10px;padding:16px;margin:12px 0;background:rgba(255,255,255,.05)}
code{background:#000;padding:2px 8px;border-radius:4px;color:#81c784}
table{border-collapse:collapse}td{border:1px solid #555;padding:6px 14px}
button{padding:10px 22px;cursor:pointer}.warn{color:#ffb74d}
</style></head><body>
<h2>硬件全面检测（仅 LAN 连电脑可测）</h2>
<p><a href="index.asp" style="color:#90caf9">返回首页</a></p>
<div class="box"><h3>当前状态（nvram）</h3>
<table>
<tr><td>工作模式 sw_mode</td><td><% nvram_get_x("", "sw_mode"); %></td><td>管理地址</td><td><% nvram_get_x("", "lan_ipaddr"); %></td></tr>
<tr><td>2.4G SSID / 信道</td><td><% nvram_get_x("", "rt_ssid"); %> / <% nvram_get_x("", "rt_channel"); %></td><td>2.4G KV / R</td><td><% nvram_get_x("", "rt_HT_80211KV"); %> / <% nvram_get_x("", "rt_HT_80211R"); %></td></tr>
<tr><td>5G SSID / 信道</td><td><% nvram_get_x("", "wl_ssid"); %> / <% nvram_get_x("", "wl_channel"); %></td><td>5G KV / R</td><td><% nvram_get_x("", "wl_HT_80211KV"); %> / <% nvram_get_x("", "wl_HT_80211R"); %></td></tr>
<tr><td>LAN MAC</td><td><% nvram_get_x("", "lan_hwaddr"); %></td><td>WAN MAC</td><td><% nvram_get_x("", "wan_hwaddr"); %></td></tr>
</table></div>
<div class="box"><h3>运行全面检测</h3>
<p>Padavan 后台 httpd 不提供任意命令执行，检测脚本已内置固件。在系统管理-控制台（ttyd）或 SSH 里运行：</p>
<p><code>hw-check.sh full</code></p>
<p>找不到命令时：</p>
<p><code>sh /usr/sbin/hw-check.sh full</code></p>
<p>单项：<code>hw-check.sh eth</code> 有线口 / <code>hw-check.sh wifi</code> 无线射频 EEPROM / <code>hw-check.sh sys</code> CPU内存Flash / <code>hw-check.sh led</code> LED按钮</p>
<p>报告存 <code>/tmp/hw-check-report.txt</code>。未插线口报「未连接」不算故障；逐口插网线看 link/速率从未连接变已连接，即可验每个 WAN/LAN 口。手机搜 SSID 验射频。</p>
<p class="warn">全部只读，不改配置、不重启。</p></div>
</body></html>
