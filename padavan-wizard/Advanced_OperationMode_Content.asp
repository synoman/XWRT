<!DOCTYPE html>
<html><head><meta charset="utf-8"><title>工作模式向导</title>
<style>
/* 与固件透明主题统一: wood.jpg 背景 + 深蓝玻璃面板 (同 yuos-bit 主题) */
body{font-family:"Helvetica Neue",Arial,"Microsoft YaHei",sans-serif;color:#dbe6f2;margin:20px;
background:linear-gradient(135deg,rgba(26,42,74,.88),rgba(58,90,122,.82) 55%,rgba(122,74,106,.85)) fixed,url(bootstrap/img/bg/wood.jpg) center/cover fixed}
h2{color:#fff;text-shadow:0 1px 3px rgba(0,0,0,.6)}a{color:#90caf9}
.card{display:inline-block;width:29%;min-width:200px;vertical-align:top;border:1px solid rgba(255,255,255,.18);border-radius:10px;padding:14px;margin:6px;cursor:pointer;background:rgba(13,27,46,.72);box-shadow:0 4px 18px rgba(0,0,0,.35);backdrop-filter:blur(6px)}
.card:hover{background:rgba(23,43,70,.8)}
.card.sel{border-color:#5b9bd5;background:rgba(46,84,130,.78);box-shadow:0 0 0 1px #5b9bd5,0 4px 18px rgba(0,0,0,.4)}
.card h3{margin:4px 0;color:#fff}.box{border:1px solid rgba(255,255,255,.15);border-radius:10px;padding:16px;margin:12px 6px;background:rgba(13,27,46,.72);box-shadow:0 4px 18px rgba(0,0,0,.35);backdrop-filter:blur(6px)}
.box h3{color:#fff;margin-top:0}
label{display:block;margin:10px 0 4px;color:#b9cadd}
input,select{padding:7px;width:280px;max-width:90%;background:rgba(0,0,0,.35);border:1px solid rgba(255,255,255,.22);border-radius:4px;color:#fff}
input:focus,select:focus{outline:none;border-color:#5b9bd5}
button{padding:10px 22px;margin:8px 6px 0 0;cursor:pointer;background:#2e5a8a;border:1px solid #4a7fb5;border-radius:4px;color:#fff}
button:hover{background:#3870ab}
.warn{color:#ffb74d}.big{font-size:22px;color:#8fd18f}
.apitem{padding:8px;border-bottom:1px solid rgba(255,255,255,.12);cursor:pointer}.apitem:hover{background:rgba(91,155,213,.25)}
</style></head><body>
<h2>工作模式向导</h2>
<p>当前模式 sw_mode=<% nvram_get_x("", "sw_mode"); %>，当前管理地址 <% nvram_get_x("", "lan_ipaddr"); %>。<a href="index.asp" style="color:#90caf9">返回首页</a></p>
<div>
 <div class="card" id="card-router" onclick="selMode('router')"><h3>路由模式</h3><p>光猫/上级网线插 WAN 口，本机拨号或自动获取，负责 DHCP。适合做主路由。</p></div>
 <div class="card" id="card-ap" onclick="selMode('ap')"><h3>AP 模式（推荐）</h3><p>网线接主路由 LAN 口（WAN/LAN 均可），同网段漫游，支持 KVR。适合多台组网。</p></div>
 <div class="card" id="card-relay" onclick="selMode('relay')"><h3>中继模式</h3><p>无线连接上级 WiFi 再转发，无需网线。建议有线连接本机进行设置。</p></div>
</div>

<div class="box" id="box-router" style="display:none">
 <h3>路由参数</h3>
 <label>上网方式</label><select id="wz_wan_proto"><option value="dhcp">自动获取 IP (DHCP)</option><option value="pppoe">宽带拨号 (PPPoE)</option></select>
 <div id="pppoe" style="display:none"><label>宽带账号</label><input id="wz_pppoe_user"><label>宽带密码</label><input id="wz_pppoe_pass" type="password"></div>
 <label>本机 LAN 地址</label><input id="wz_router_ip" value="<% nvram_get_x("", "lan_ipaddr"); %>">
</div>

<div class="box" id="box-ap" style="display:none">
 <h3>AP 参数</h3>
 <label>管理地址方式</label><select id="wz_ap_proto" onchange="apProto()"><option value="0">固定 IP（推荐，重启后地址不变）</option><option value="1">自动获取（去主路由客户端列表按 MAC 查找）</option></select>
 <div id="ap_fixed"><label>本机管理 IP（填主路由网段内空闲地址，避开 DHCP 池）</label><input id="wz_ap_ip" placeholder="如 192.168.5.2">
 <label>主路由地址（网关）</label><input id="wz_ap_gw" placeholder="如 192.168.5.1"></div>
 <label><input type="checkbox" id="wz_kvr" checked style="width:auto"> 开启 KVR 漫游 (802.11K/V/R)</label>
</div>

<div class="box" id="box-relay" style="display:none">
 <h3>中继参数</h3>
 <label>回程频段</label><select id="wz_band"><option value="5">5GHz（推荐）</option><option value="2">2.4GHz</option></select>
 <button type="button" onclick="scanAP()">扫描上级 WiFi</button>
 <div id="aplist"></div>
 <label>上级 SSID</label><input id="wz_sta_ssid">
 <label>上级 WiFi 密码（开放网络留空）</label><input id="wz_sta_pass" type="password">
 <label>本机管理 IP（上级网段内空闲地址）</label><input id="wz_relay_ip" placeholder="如 192.168.5.3">
 <label>上级网关</label><input id="wz_relay_gw" placeholder="如 192.168.5.1">
 <p class="warn">中继信道由上级锁定；KVR 漫游建议用有线回程 AP 模式。</p>
</div>

<div class="box">
 <h3>WiFi 设置</h3>
 <label>2.4GHz SSID</label><input id="wz_rt_ssid" value="<% nvram_get_x("", "rt_ssid"); %>">
 <label>5GHz SSID</label><input id="wz_wl_ssid" value="<% nvram_get_x("", "wl_ssid"); %>">
 <label>WiFi 密码（至少 8 位，AP/中继建议与主路由相同）</label><input id="wz_wifi_pass" type="text" value="<% nvram_get_x("", "wl_wpa_psk"); %>">
</div>

<div class="box"><h3>确认</h3><div id="summary">先选择模式。</div>
<p class="warn">提交后整机重启。若新地址打不开：AP 自动获取时去主路由按 MAC 查找；仍不行长按复位恢复出厂（默认 192.168.2.1）。</p>
<button type="button" onclick="applyWizard()">应用并重启</button></div>

<form method="post" action="/start_apply.htm" name="form">
<input type="hidden" name="current_page" value="Advanced_OperationMode_Content.asp">
<input type="hidden" name="sid_list" value="IPConnection;Layer3Forwarding;PPPConnection;LANHostConfig;WLANConfig11a;WLANConfig11b;">
<input type="hidden" name="action_mode" value=" Apply ">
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
</form>
<script>
var mode='';
function $(id){return document.getElementById(id);}
function selMode(m){mode=m;['router','ap','relay'].forEach(function(x){$('card-'+x).className='card'+(x===m?' sel':'');$('box-'+x).style.display=(x===m?'block':'none');});summary();}
function apProto(){$('ap_fixed').style.display=($('wz_ap_proto').value==='0'?'block':'none');summary();}
$('wz_wan_proto').onchange=function(){$('pppoe').style.display=(this.value==='pppoe'?'block':'none');};
function validIP(s){var p=s.split('.');if(p.length!==4)return false;for(var i=0;i<4;i++){if(!/^\d+$/.test(p[i])||+p[i]>255)return false;}return true;}
function newIP(){if(mode==='router')return $('wz_router_ip').value;if(mode==='ap')return $('wz_ap_proto').value==='1'?'自动获取（主路由分配）':$('wz_ap_ip').value;if(mode==='relay')return $('wz_relay_ip').value;return '';}
function summary(){if(!mode)return;$('summary').innerHTML='模式：'+mode+'<br>重启后管理地址：<span class="big">'+newIP()+'</span>';}
document.addEventListener('input',summary);
function scanAP(){var band=$('wz_band').value;var url=(band==='5'?'wds_aplist.asp':'wds_aplist_2g.asp');$('aplist').innerHTML='扫描中…';
 fetch(url).then(function(r){return r.text();}).then(function(t){
  var items=[],m,re=/\[\s*"([^"]+)"[^\]]*\]/g;while((m=re.exec(t))!==null){if(items.indexOf(m[1])<0)items.push(m[1]);}
  if(!items.length){$('aplist').innerHTML='未扫到（或扫描接口返回格式不同），请手动填写上级 SSID。';return;}
  $('aplist').innerHTML=items.map(function(s){return '<div class="apitem" onclick="pickAP(this)">'+s.replace(/</g,'&lt;')+'</div>';}).join('');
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
 document.form.submit();
}
</script></body></html>
