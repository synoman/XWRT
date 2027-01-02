<!DOCTYPE html>
<html>
<head>
<title><#Web_Title#> - 硬件全面检测</title>
<meta http-equiv="Content-Type" content="text/html; charset=utf-8">
<meta http-equiv="Pragma" content="no-cache">
<meta http-equiv="Expires" content="-1">
<link rel="shortcut icon" href="images/favicon.ico">
<link rel="icon" href="images/favicon.png">
<link rel="stylesheet" type="text/css" href="/bootstrap/css/bootstrap.min.css">
<link rel="stylesheet" type="text/css" href="/bootstrap/css/main.css">
<script type="text/javascript" src="/jquery.js"></script>
<script type="text/javascript" src="/state.js"></script>
<script type="text/javascript" src="/general.js"></script>
<script type="text/javascript" src="/popup.js"></script>
<script>
var $j = jQuery.noConflict();
<% login_state_hook(); %>
function initial(){
	show_banner(2);
	show_menu(5,7,3);
	show_footer();
	load_body();
}
</script>
<style>
/* 硬件检测: 只用固件框架样式 (bootstrap.min.css 13px/18px + main.css),
   不自设 font-family/font-size/背景, 与系统管理页同字体同字号同透明面板。
   仅命令片段需要等宽底色, 尺寸继承。 */
.hw-code{background:rgba(0,0,0,.35);padding:1px 6px;border-radius:3px;color:#a5d6a7}
.hw-desc{color:rgba(243,251,254,.7)}
.hw-warn{color:#ffb74d}
</style>
</head>
<body onload="initial();" onunLoad="return unload_body();">
<div class="wrapper">
    <div class="container-fluid" style="padding-right: 0px">
        <div class="row-fluid">
            <div class="span3"><center><div id="logo"></div></center></div>
            <div class="span9"><div id="TopBanner"></div></div>
        </div>
    </div>
    <div id="Loading" class="popup_bg"></div>
    <iframe name="hidden_frame" id="hidden_frame" src="" width="0" height="0" frameborder="0"></iframe>
    <div class="container-fluid">
        <div class="row-fluid">
            <div class="span3">
                <div class="well sidebar-nav side_nav" style="padding: 0px;">
                    <ul id="mainMenu" class="clearfix"></ul>
                    <ul class="clearfix"><li><div id="subMenu" class="accordion"></div></li></ul>
                </div>
            </div>
            <div class="span9">
                <div class="row-fluid"><div class="span12">
                    <div class="box well grad_colour_dark_blue">
                        <h2 class="box_head round_top">系统管理 - 硬件全面检测</h2>
                        <div class="round_bottom">
                            <div class="row-fluid">
                                <div id="tabMenu" class="submenuBlock"></div>
                                <div class="alert alert-info" style="margin: 10px;">仅 LAN 连电脑即可测。下方为当前状态速览，全面检测在控制台（ttyd）或 SSH 里运行脚本，全部只读，不改配置、不重启。</div>

                                <table width="100%" cellpadding="4" cellspacing="0" class="table">
                                    <tr><th colspan="4" style="background-color: rgba(171,168,167,0.2);">当前状态（nvram）</th></tr>
                                    <tr><th width="25%">工作模式 sw_mode</th><td width="25%"><% nvram_get_x("", "sw_mode"); %></td><th width="25%">管理地址</th><td><% nvram_get_x("", "lan_ipaddr"); %></td></tr>
                                    <tr><th>2.4G SSID / 信道</th><td><% nvram_get_x("", "rt_ssid"); %> / <% nvram_get_x("", "rt_channel"); %></td><th>2.4G KV / R</th><td><% nvram_get_x("", "rt_HT_80211KV"); %> / <% nvram_get_x("", "rt_HT_80211R"); %></td></tr>
                                    <tr><th>5G SSID / 信道</th><td><% nvram_get_x("", "wl_ssid"); %> / <% nvram_get_x("", "wl_channel"); %></td><th>5G KV / R</th><td><% nvram_get_x("", "wl_HT_80211KV"); %> / <% nvram_get_x("", "wl_HT_80211R"); %></td></tr>
                                    <tr><th>LAN MAC</th><td><% nvram_get_x("", "lan_hwaddr"); %></td><th>WAN MAC</th><td><% nvram_get_x("", "wan_hwaddr"); %></td></tr>
                                </table>

                                <table width="100%" cellpadding="4" cellspacing="0" class="table">
                                    <tr><th colspan="2" style="background-color: rgba(171,168,167,0.2);">运行全面检测</th></tr>
                                    <tr><th width="25%">全面检测</th><td><span class="hw-code">hw-check.sh full</span><br><span class="hw-desc">在系统管理-控制台（ttyd）或 SSH 里运行；后台 httpd 不提供任意命令执行，脚本已内置固件。</span></td></tr>
                                    <tr><th>找不到命令时</th><td><span class="hw-code">sh /usr/sbin/hw-check.sh full</span></td></tr>
                                    <tr><th>单项检测</th><td><span class="hw-code">hw-check.sh eth</span> 有线口 / <span class="hw-code">hw-check.sh wifi</span> 无线射频 EEPROM / <span class="hw-code">hw-check.sh sys</span> CPU内存Flash / <span class="hw-code">hw-check.sh led</span> LED按钮</td></tr>
                                    <tr><th>报告位置</th><td><span class="hw-code">/tmp/hw-check-report.txt</span></td></tr>
                                    <tr><th>判读说明</th><td class="hw-desc">未插线口报「未连接」不算故障；逐口插网线看 link/速率从未连接变已连接，即可验每个 WAN/LAN 口。手机搜 SSID 验射频。</td></tr>
                                    <tr><th></th><td class="hw-warn">全部只读，不改配置、不重启。</td></tr>
                                </table>
                            </div>
                        </div>
                    </div>
                </div></div>
            </div>
        </div>
    </div>
    <div id="footer"></div>
</div>
</body>
</html>
