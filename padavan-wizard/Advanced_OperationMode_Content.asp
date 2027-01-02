<!DOCTYPE html>
<html>
<head>
<title><#Web_Title#> - <#menu5_6_1#></title>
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
/* 工作模式向导: 只用固件框架样式 (bootstrap.min.css 13px/18px + main.css),
   不自设 font-family/font-size, 与系统管理页同字体同字号同渲染。
   仅模式选择行需要选中态, 尺寸全部继承 table/.btn 原生值。 */
.wz-mode{cursor:pointer}
.wz-mode.sel td{background:rgba(33,150,243,.29)}
.wz-desc{color:rgba(243,251,254,.7)}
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
    <form method="post" name="form" id="ruleForm" action="/start_apply.htm">
    <input type="hidden" name="current_page" value="/Advanced_OperationMode_Content.asp">
    <input type="hidden" name="next_page" value="">
    <input type="hidden" name="sid_list" value="IPConnection;Layer3Forwarding;PPPConnection;LANHostConfig;WLANConfig11a;WLANConfig11b;">
    <input type="hidden" name="group_id" value="">
    <input type="hidden" name="action_mode" value=" Apply ">
    <input type="hidden" name="flag" value="">
    <input type="hidden" name="sw_mode" value="<% nvram_get_x("", "sw_mode"); %>">
    <input type="hidden" name="wan_proto" value="<% nvram_get_x("", "wan_proto"); %>">
    <input type="hidden" name="wan_pppoe_username" value="">
    <input type="hidden" name="wan_pppoe_passwd" value="">
    <input type="hidden" name="lan_ipaddr" value="<% nvram_get_x("", "lan_ipaddr"); %>">
    <input type="hidden" name="lan_netmask" value="255.255.255.0">
    <input type="hidden" name="lan_gateway" value="">
    <input type="hidden" name="lan_proto_x" value="<% nvram_get_x("", "lan_proto_x"); %>">
    <input type="hidden" name="lan_dhcpd_x" value="0">
    <input type="hidden" name="dhcp_enable_x" value="<% nvram_get_x("", "dhcp_enable_x"); %>">
    <input type="hidden" name="rt_ssid" value=""><input type="hidden" name="wl_ssid" value="">
    <input type="hidden" name="rt_wpa_psk" value=""><input type="hidden" name="wl_wpa_psk" value="">
    <input type="hidden" name="rt_mode_x" value="0"><input type="hidden" name="wl_mode_x" value="0">
    <input type="hidden" name="rt_sta_ssid" value=""><input type="hidden" name="wl_sta_ssid" value="">
    <input type="hidden" name="rt_sta_wpa_psk" value=""><input type="hidden" name="wl_sta_wpa_psk" value="">
    <input type="hidden" name="rt_sta_auth_mode" value="open"><input type="hidden" name="wl_sta_auth_mode" value="open">
    <input type="hidden" name="rt_sta_wisp" value="0"><input type="hidden" name="wl_sta_wisp" value="0">
    <input type="hidden" name="rt_HT_80211KV" value="1"><input type="hidden" name="wl_HT_80211KV" value="1">
    <input type="hidden" name="rt_HT_80211R" value="1"><input type="hidden" name="wl_HT_80211R" value="1">
    <input type="hidden" name="wizard_done" value="1">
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
                        <h2 class="box_head round_top"><#menu5_6#> - <#t2OP#></h2>
                        <div class="round_bottom">
                            <div class="row-fluid">
                                <div id="tabMenu" class="submenuBlock"></div>
                                <div class="alert alert-info" style="margin: 10px;">当前模式 sw_mode=<% nvram_get_x("", "sw_mode"); %>，当前管理地址 <% nvram_get_x("", "lan_ipaddr"); %>。选择工作模式后填写参数，提交后整机重启。</div>

                                <table width="100%" cellpadding="4" cellspacing="0" class="table">
                                    <tr><th colspan="2" style="background-color: rgba(171,168,167,0.2);">工作模式</th></tr>
                                    <tr class="wz-mode" id="card-router" onclick="selMode('router')"><th width="50%"><input type="radio" name="wz_mode_radio" id="radio-router"> 路由模式</th><td class="wz-desc">光猫/上级网线插 WAN 口，本机拨号或自动获取，负责 DHCP。适合做主路由。</td></tr>
                                    <tr class="wz-mode" id="card-ap" onclick="selMode('ap')"><th><input type="radio" name="wz_mode_radio" id="radio-ap"> AP 模式（推荐）</th><td class="wz-desc">网线接主路由 LAN 口（WAN/LAN 均可），同网段漫游，支持 KVR。适合多台组网。</td></tr>
                                    <tr class="wz-mode" id="card-relay" onclick="selMode('relay')"><th><input type="radio" name="wz_mode_radio" id="radio-relay"> 中继模式</th><td class="wz-desc">无线连接上级 WiFi 再转发，无需网线。建议有线连接本机进行设置。</td></tr>
                                </table>

                                <table width="100%" cellpadding="4" cellspacing="0" class="table" id="box-router" style="display:none">
                                    <tr><th colspan="2" style="background-color: rgba(171,168,167,0.2);">路由参数</th></tr>
                                    <tr><th width="50%">上网方式</th><td><select id="wz_wan_proto" class="input"><option value="dhcp">自动获取 IP (DHCP)</option><option value="pppoe">宽带拨号 (PPPoE)</option></select></td></tr>
                                    <tr id="pppoe_user_row" style="display:none"><th>宽带账号</th><td><input type="text" id="wz_pppoe_user" class="input" autocomplete="off"></td></tr>
                                    <tr id="pppoe_pass_row" style="display:none"><th>宽带密码</th><td><input type="password" id="wz_pppoe_pass" class="input" autocomplete="off"></td></tr>
                                    <tr><th>本机 LAN 地址</th><td><input type="text" id="wz_router_ip" class="input" value="<% nvram_get_x("", "lan_ipaddr"); %>"></td></tr>
                                </table>

                                <table width="100%" cellpadding="4" cellspacing="0" class="table" id="box-ap" style="display:none">
                                    <tr><th colspan="2" style="background-color: rgba(171,168,167,0.2);">AP 参数</th></tr>
                                    <tr><th width="50%">管理地址方式</th><td><select id="wz_ap_proto" class="input" onchange="apProto()"><option value="0">固定 IP（推荐，重启后地址不变）</option><option value="1">自动获取（去主路由客户端列表按 MAC 查找）</option></select></td></tr>
                                    <tr id="ap_ip_row"><th>本机管理 IP</th><td><input type="text" id="wz_ap_ip" class="input" placeholder="如 192.168.5.2"><br><span class="wz-desc">填主路由网段内空闲地址，避开 DHCP 池</span></td></tr>
                                    <tr id="ap_gw_row"><th>主路由地址（网关）</th><td><input type="text" id="wz_ap_gw" class="input" placeholder="如 192.168.5.1"></td></tr>
                                    <tr><th>开启 KVR 漫游 (802.11K/V/R)</th><td><input type="checkbox" id="wz_kvr" checked></td></tr>
                                </table>

                                <table width="100%" cellpadding="4" cellspacing="0" class="table" id="box-relay" style="display:none">
                                    <tr><th colspan="2" style="background-color: rgba(171,168,167,0.2);">中继参数</th></tr>
                                    <tr><th width="50%">回程频段</th><td><select id="wz_band" class="input"><option value="5">5GHz（推荐）</option><option value="2">2.4GHz</option></select> <input type="button" class="btn" onclick="scanAP()" value="扫描上级 WiFi"></td></tr>
                                    <tr><th>扫描结果</th><td><div id="aplist"></div></td></tr>
                                    <tr><th>上级 SSID</th><td><input type="text" id="wz_sta_ssid" class="input"></td></tr>
                                    <tr><th>上级 WiFi 密码</th><td><input type="password" id="wz_sta_pass" class="input" autocomplete="off"><br><span class="wz-desc">开放网络留空</span></td></tr>
                                    <tr><th>本机管理 IP</th><td><input type="text" id="wz_relay_ip" class="input" placeholder="如 192.168.5.3"></td></tr>
                                    <tr><th>上级网关</th><td><input type="text" id="wz_relay_gw" class="input" placeholder="如 192.168.5.1"></td></tr>
                                    <tr><th></th><td class="wz-desc">中继信道由上级锁定；KVR 漫游建议用有线回程 AP 模式。</td></tr>
                                </table>

                                <table width="100%" cellpadding="4" cellspacing="0" class="table">
                                    <tr><th colspan="2" style="background-color: rgba(171,168,167,0.2);">WiFi 设置</th></tr>
                                    <tr><th width="50%">2.4GHz SSID</th><td><input type="text" id="wz_rt_ssid" class="input" value="<% nvram_get_x("", "rt_ssid"); %>"></td></tr>
                                    <tr><th>5GHz SSID</th><td><input type="text" id="wz_wl_ssid" class="input" value="<% nvram_get_x("", "wl_ssid"); %>"></td></tr>
                                    <tr><th>WiFi 密码</th><td><input type="text" id="wz_wifi_pass" class="input" value="<% nvram_get_x("", "wl_wpa_psk"); %>"><br><span class="wz-desc">至少 8 位，AP/中继建议与主路由相同</span></td></tr>
                                </table>

                                <table width="100%" cellpadding="4" cellspacing="0" class="table">
                                    <tr><th colspan="2" style="background-color: rgba(171,168,167,0.2);">确认</th></tr>
                                    <tr><th width="50%">重启后管理地址</th><td><span id="summary">先选择模式。</span></td></tr>
                                    <tr><th></th><td class="wz-desc">提交后整机重启。若新地址打不开：AP 自动获取时去主路由按 MAC 查找；仍不行长按复位恢复出厂（默认 192.168.2.1）。</td></tr>
                                </table>

                                <table class="table"><tr><td style="border: 0 none;"><center><input class="btn btn-primary" style="width: 219px" onclick="applyWizard();" type="button" value="应用并重启"></center></td></tr></table>
                            </div>
                        </div>
                    </div>
                </div></div>
            </div>
        </div>
    </div>
    </form>
    <div id="footer"></div>
</div>
<script>
var mode='';
function $(id){return document.getElementById(id);}
function selMode(m){mode=m;['router','ap','relay'].forEach(function(x){$('card-'+x).className='wz-mode'+(x===m?' sel':'');$('radio-'+x).checked=(x===m);$('box-'+x).style.display=(x===m?'':'none');});summary();}
function apProto(){var f=($('wz_ap_proto').value==='0');$('ap_ip_row').style.display=f?'':'none';$('ap_gw_row').style.display=f?'':'none';summary();}
$('wz_wan_proto').onchange=function(){var f=(this.value==='pppoe');$('pppoe_user_row').style.display=f?'':'none';$('pppoe_pass_row').style.display=f?'':'none';};
function validIP(s){var p=s.split('.');if(p.length!==4)return false;for(var i=0;i<4;i++){if(!/^\d+$/.test(p[i])||+p[i]>255)return false;}return true;}
function newIP(){if(mode==='router')return $('wz_router_ip').value;if(mode==='ap')return $('wz_ap_proto').value==='1'?'自动获取（主路由分配）':$('wz_ap_ip').value;if(mode==='relay')return $('wz_relay_ip').value;return '';}
function summary(){if(!mode)return;$('summary').textContent=newIP();}
document.addEventListener('input',summary);
function scanAP(){var band=$('wz_band').value;var url=(band==='5'?'wds_aplist.asp':'wds_aplist_2g.asp');$('aplist').innerHTML='扫描中…';
 fetch(url).then(function(r){return r.text();}).then(function(t){
  var items=[],m,re=/\[\s*"([^"]+)"[^\]]*\]/g;while((m=re.exec(t))!==null){if(items.indexOf(m[1])<0)items.push(m[1]);}
  if(!items.length){$('aplist').innerHTML='未扫到（或扫描接口返回格式不同），请手动填写上级 SSID。';return;}
  $('aplist').innerHTML=items.map(function(s){return '<div style="cursor:pointer" onclick="pickAP(this)">'+s.replace(/</g,'&lt;')+'</div>';}).join('');
 }).catch(function(){$('aplist').innerHTML='扫描失败，请手动填写上级 SSID。';});}
function pickAP(el){$('wz_sta_ssid').value=el.textContent;summary();}
function setF(n,v){document.form.elements[n].value=v;}
function applyWizard(){
 if(!mode){alert('先选择模式');return;}
 var pass=$('wz_wifi_pass').value;if(pass.length<8){alert('WiFi 密码至少 8 位');return;}
 setF('rt_ssid',$('wz_rt_ssid').value);setF('wl_ssid',$('wz_wl_ssid').value);
 setF('rt_wpa_psk',pass);setF('wl_wpa_psk',pass);
 setF('rt_mode_x','0');setF('wl_mode_x','0');
 if(mode==='router'){
  var ip=$('wz_router_ip').value;if(!validIP(ip)){alert('LAN 地址格式不对');return;}
  setF('sw_mode','1');setF('wan_proto',$('wz_wan_proto').value);setF('lan_ipaddr',ip);setF('dhcp_enable_x','1');setF('lan_proto_x','0');
  if($('wz_wan_proto').value==='pppoe'){if(!$('wz_pppoe_user').value){alert('填宽带账号');return;}setF('wan_pppoe_username',$('wz_pppoe_user').value);setF('wan_pppoe_passwd',$('wz_pppoe_pass').value);}
 }else if(mode==='ap'){
  setF('sw_mode','3');setF('lan_dhcpd_x','0');setF('lan_proto_x',$('wz_ap_proto').value);
  var kvr=$('wz_kvr').checked?'1':'0';setF('rt_HT_80211KV',kvr);setF('wl_HT_80211KV',kvr);setF('rt_HT_80211R',kvr);setF('wl_HT_80211R',kvr);
  if($('wz_ap_proto').value==='0'){var ip2=$('wz_ap_ip').value,gw=$('wz_ap_gw').value;
   if(!validIP(ip2)||!validIP(gw)){alert('管理 IP 或网关格式不对');return;}
   if(ip2===gw){alert('管理 IP 不能和网关相同');return;}
   setF('lan_ipaddr',ip2);setF('lan_gateway',gw);}
 }else{
  var ip3=$('wz_relay_ip').value,gw3=$('wz_relay_gw').value;
  if(!$('wz_sta_ssid').value){alert('填上级 SSID');return;}
  if(!validIP(ip3)||!validIP(gw3)){alert('管理 IP 或网关格式不对');return;}
  setF('sw_mode','3');setF('lan_dhcpd_x','0');setF('lan_proto_x','0');setF('lan_ipaddr',ip3);setF('lan_gateway',gw3);
  var pre=($('wz_band').value==='5'?'wl':'rt');
  setF(pre+'_mode_x','4');setF(pre+'_sta_ssid',$('wz_sta_ssid').value);
  setF(pre+'_sta_wpa_psk',$('wz_sta_pass').value);
  setF(pre+'_sta_auth_mode',$('wz_sta_pass').value?'psk':'open');setF(pre+'_sta_wisp','0');
 }
 if(!confirm('确认应用？整机将重启，新管理地址：'+newIP()))return;
 showLoading();
 document.form.submit();
}
</script>
</body>
</html>
