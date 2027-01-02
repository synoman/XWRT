#!/usr/bin/env python3
# Padavan wallpaper selector restore (only wallpaper, no multi-theme).
# Verified against lmq8267/padavan-KVR source (2027-01-02):
# - bootstrap/js/jquery.js (theme-pack) restoreBackground() runs only on the
#   default asus-theme; addBackgroundSwitchWidget() fetches the option list
#   from /common-theme/options/bg_list.css (quessOptionsFullPath prefixes
#   relative names with getCommonOptionsDir()=/common-theme/options), NOT
#   from bootstrap/css/. That file/dir is missing upstream, so the dropdown
#   only ever had the built-in custom-URL entry.
# - Custom image mechanism is a symlink, no boot mount needed:
#   user/www/n56u_ribbon_fixed/bootstrap/img/bg/wood.jpg
#     -> /etc/storage/bg/wood.jpg
#   and user/www/Makefile romfs does `cp -R` which preserves the symlink.
#   User drops own picture as /etc/storage/bg/wood.jpg (3840x2160 JPG
#   suggested for 4K, keep <=1MB; K2P storage is only ~5MB), then save
#   storage to flash in the web UI. func_fill() never created the bg dir,
#   so patch mtd_storage.sh to create it.
# - hack.css is not linked by the .asp pages (theme-pack only appends it for
#   non-default themes), so body.gradient/dark/default classes must live in
#   bootstrap/css/main.css which every page loads.
import os, sys
trunk = sys.argv[1]
www = os.path.join(trunk, "user/www/n56u_ribbon_fixed")
cssdir = os.path.join(www, "bootstrap/css")
assert os.path.isdir(cssdir), cssdir

# 1) option list at the path theme-pack actually fetches
optdir = os.path.join(www, "common-theme/options")
os.makedirs(optdir, exist_ok=True)
with open(os.path.join(optdir, "bg_list.css"), "w", encoding="utf-8") as f:
    f.write("default\ngradient\ndark\n")
print("common-theme/options/bg_list.css written (default/gradient/dark; custom URL added by upstream JS)")

# 2) body classes in main.css (loaded by every page). Specificity
# body.<class> beats the wizard theme-fix plain body rule; no !important
# so the upstream custom-URL inline rule (body.custom) still wins.
main = os.path.join(cssdir, "main.css")
s = open(main, encoding="utf-8", errors="ignore").read()
if "wizard-wallpaper" not in s:
    s += """
/* wizard-wallpaper: wallpaper choices only (no multi-theme) */
body.default:not(.body_iframe){background:url("../img/bg/wood.jpg") no-repeat fixed center center,url("../img/bg/wood-builtin.jpg") no-repeat fixed center center #282828;background-size:cover,cover}
body.gradient:not(.body_iframe){background:linear-gradient(135deg,#1a2a4a,#3a5a7a 55%,#7a4a6a) fixed;background-size:cover}
body.dark:not(.body_iframe){background:#282828}
/* xwrt-wallpaper-panel-fix: iframe sub-pages (device-map/aidisk) keep
   their own body_iframe dark gradient; never paint wallpaper inside
   the frame (it split the device panel: image top, dark bottom).
   Panels: NO extra tint. Upstream .well already uses bg.png
   (black alpha 122/255 = 48%); adding background-color under it
   stacked to ~77% black = solid panels on hardware (v13 bug).
   Restore original transparent theme exactly. */
body.body_iframe{background-color:transparent}
"""
    open(main, "w", encoding="utf-8").write(s)
    print("main.css wallpaper classes appended")

# 3) verify (or restore) the storage symlink; fail loudly if upstream moved it
link = os.path.join(www, "bootstrap/img/bg/wood.jpg")
target = "/etc/storage/bg/wood.jpg"
if os.path.islink(link):
    assert os.readlink(link) == target, (link, os.readlink(link))
    print("wood.jpg symlink OK ->", target)
elif not os.path.exists(link):
    os.makedirs(os.path.dirname(link), exist_ok=True)
    os.symlink(target, link)
    print("wood.jpg symlink restored ->", target)
else:
    sys.exit("wood.jpg exists and is not the storage symlink; refusing to guess")

# 4) make sure /etc/storage/bg exists after storage fill/reset
mtd = os.path.join(trunk, "user/scripts/mtd_storage.sh")
s = open(mtd, encoding="utf-8", errors="ignore").read()
if "wizard-wallpaper-bgdir" not in s:
    anchor = '\tdir_wlan="$dir_storage/wlan"\n'
    assert anchor in s, "dir_wlan anchor not found in mtd_storage.sh"
    s = s.replace(anchor, anchor + '\tdir_bg="$dir_storage/bg" # wizard-wallpaper-bgdir\n', 1)
    anchor2 = '\t# create https dir\n'
    assert anchor2 in s, "https dir anchor not found in mtd_storage.sh"
    s = s.replace(anchor2, '\t# create wallpaper bg dir (wood.jpg symlink target)\n\t[ ! -d "$dir_bg" ] && mkdir -p -m 755 "$dir_bg"\n\n' + anchor2, 1)
    open(mtd, "w", encoding="utf-8").write(s)
    print("mtd_storage.sh patched (create /etc/storage/bg)")
# 5) Native selector (v2, 2027-01-02): theme-pack never shows on the
#    system page - bootstrap/js/jquery.js is only loaded by
#    Advanced_WOL_Content.asp, its ready handler bails when
#    /custom/f.js (symlink to /opt/share/www/custom) is absent, and
#    restoreBackground() is gated on isAsusTheme() with the widget
#    mounting only where #tbl_wps_actions exists (Advanced_Tweaks).
#    So: apply choice from state.js (loaded by every page) and put a
#    native row in Advanced_System_Content.asp "other settings".
#    Choice lives in browser localStorage (same as theme-pack design).
state = os.path.join(www, "state.js")
s = open(state, encoding="utf-8", errors="ignore").read()
if "xwrt-wallpaper" not in s:
    s += """
/* xwrt-wallpaper: apply saved background on every page */
(function(){
  function applyBg(){
    try{
      if (window.self !== window.top) return;
      if (document.body && /(^|\s)body_iframe(\s|$)/.test(document.body.className)) return;
      var bg = localStorage.getItem('xwrt_bg') || 'default';
      var url = localStorage.getItem('xwrt_bg_url') || '';
      document.body.className = document.body.className.replace(/\\b(default|gradient|dark|custom)\\b/g,'').trim();
      document.body.classList.add(bg);
      var st = document.getElementById('xwrtCustomBg');
      if (bg === 'custom' && url) {
        if (!st) { st = document.createElement('style'); st.id = 'xwrtCustomBg'; document.head.appendChild(st); }
        st.textContent = 'body.custom:not(.body_iframe){background:url("' + url.replace(/"/g,'') + '") no-repeat scroll center top transparent;background-size:cover}';
      } else if (st) { st.textContent = ''; }
    }catch(e){}
  }
  window.xwrtApplyBg = applyBg;
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', applyBg);
  else applyBg();
})();
"""
    open(state, "w", encoding="utf-8").write(s)
    print("state.js wallpaper apply appended")

# 6) native row in system page, after the help row / before apply table
sysasp = os.path.join(www, "Advanced_System_Content.asp")
s = open(sysasp, encoding="utf-8", errors="ignore").read()
if "xwrt_bg_select" not in s:
    anchor = '                                    </table>\n\n                                    <table class="table">'
    assert s.count(anchor) == 1, "system asp apply-table anchor not unique"
    rows = """                                        <tr id="xwrt_bg_tr">
                                            <th>背景壁纸</th>
                                            <td>
                                                <select id="xwrt_bg_select" class="input" onchange="xwrtBgChanged(this)">
                                                    <option value="default">默认（内置壁纸，自备图优先）</option>
                                                    <option value="gradient">渐变</option>
                                                    <option value="dark">纯黑</option>
                                                    <option value="custom">自定义 URL</option>
                                                </select>
                                                <div style="margin-top:4px;color:#9db4c8">内置壁纸已带入固件；自备图命名 wood.jpg 放 /etc/storage/bg/ 可覆盖内置图，（建议 3840x2160 JPG、1MB 以内），配置管理保存到闪存；选择保存在本浏览器。</div>
                                            </td>
                                        </tr>
                                        <tr id="xwrt_bg_url_tr" style="display:none">
                                            <th>背景 URL</th>
                                            <td><input type="text" id="xwrt_bg_url" class="input" style="width:320px" placeholder="输入背景图片 URL" onchange="xwrtBgUrlChanged(this)"></td>
                                        </tr>
                                        <script>
                                        function xwrtBgSync(){
                                            var bg = localStorage.getItem('xwrt_bg') || 'default';
                                            document.getElementById('xwrt_bg_select').value = bg;
                                            document.getElementById('xwrt_bg_url').value = localStorage.getItem('xwrt_bg_url') || '';
                                            document.getElementById('xwrt_bg_url_tr').style.display = (bg === 'custom') ? '' : 'none';
                                        }
                                        function xwrtBgChanged(sel){
                                            localStorage.setItem('xwrt_bg', sel.value);
                                            document.getElementById('xwrt_bg_url_tr').style.display = (sel.value === 'custom') ? '' : 'none';
                                            if (window.xwrtApplyBg) xwrtApplyBg();
                                        }
                                        function xwrtBgUrlChanged(inp){
                                            localStorage.setItem('xwrt_bg_url', inp.value);
                                            if (window.xwrtApplyBg) xwrtApplyBg();
                                        }
                                        xwrtBgSync();
                                        </script>
"""
    s = s.replace(anchor, rows + anchor, 1)
    open(sysasp, "w", encoding="utf-8").write(s)
    print("Advanced_System_Content.asp wallpaper row inserted")
# 7) built-in wallpaper (user gradient, 2560x1600 ~325KB): shipped in
#    firmware as wood-builtin.jpg; CSS layers storage wood.jpg on top,
#    so a user image in /etc/storage/bg/ still wins, missing file
#    (404 layer) falls through to the built-in.
import shutil
src = os.path.join(os.path.dirname(os.path.abspath(__file__)), "wood-builtin.jpg")
assert os.path.isfile(src), src
dst = os.path.join(www, "bootstrap/img/bg/wood-builtin.jpg")
os.makedirs(os.path.dirname(dst), exist_ok=True)
shutil.copyfile(src, dst)
print("wood-builtin.jpg installed", os.path.getsize(dst))
print("wallpaper patch OK")
