#!/usr/bin/env python3
# Padavan hardware-check injector. Usage: apply_hwcheck.py <trunk_dir> <hwcheck_dir>
# Installs Advanced_HwCheck_Content.asp into www, hw-check.sh into user/scripts
# (-> /usr/sbin in firmware), adds homepage link. Idempotent.
import os, shutil, sys
trunk, src = sys.argv[1], sys.argv[2]
www = os.path.join(trunk, "user/www/n56u_ribbon_fixed")
assert os.path.isdir(www), www
shutil.copyfile(os.path.join(src, "Advanced_HwCheck_Content.asp"),
                os.path.join(www, "Advanced_HwCheck_Content.asp"))
print("hwcheck asp installed")
scripts = os.path.join(trunk, "user/scripts")
assert os.path.isdir(scripts), scripts
dst = os.path.join(scripts, "hw-check.sh")
shutil.copyfile(os.path.join(src, "hw-check.sh"), dst)
os.chmod(dst, 0o755)
print("hw-check.sh installed to user/scripts")
# user/scripts Makefile: ensure hw-check.sh is installed to /usr/sbin
mk = os.path.join(scripts, "Makefile")
if os.path.isfile(mk):
    s = open(mk, encoding="utf-8", errors="ignore").read()
    if "hw-check" not in s:
        # Padavan scripts Makefile typically lists scripts in SCRIPTS or install lines;
        # append explicit install rule hook if a romfs install target exists.
        import re
        m = re.search(r'^romfs::?[^\n]*\n', s, re.M)
        if m:
            # insert into existing romfs recipe (appending romfs:: conflicts with romfs:)
            s = s[:m.end()] + "\t$(ROMFSINST) -p +x /usr/sbin/hw-check.sh\n" + s[m.end():]
            open(mk, "w", encoding="utf-8").write(s)
            print("scripts Makefile patched (romfs recipe + hw-check.sh)")
        else:
            print("WARNING: scripts Makefile has no romfs target; hw-check.sh may not install")
    else:
        print("scripts Makefile already mentions hw-check")
else:
    print("WARNING: no user/scripts/Makefile")
# Tab in system-management tab row, right of Console (user decision
# 2027-01-02). tabMenu is built by state.js show_menu() into #tabMenu
# on every system-management page (system/services/operation-mode/
# firmware-upgrade/setting-backup/console); the hwcheck page itself
# calls show_menu(5,7,3) so the same tab row is generated there.
# Append to state.js (loaded by every page): after load, if #tabMenu
# holds the system-management tabs, clone the last tab (Console) so
# markup/classes/font match the theme exactly, retitle it 硬件检测,
# point it at the hwcheck page and append it at the far right. On the
# hwcheck page move the active highlight onto it. Idempotent, retries
# briefly because show_menu runs from body onload (initial()).
state = os.path.join(www, "state.js")
s = open(state, encoding="utf-8", errors="ignore").read()
if "xwrt-hwcheck-tab" not in s:
    s += r"""
/* xwrt-hwcheck-tab: 硬件检测 tab right of Console in system mgmt */
(function(){
  function addTab(){
    try{
      var tm = document.getElementById('tabMenu');
      if (!tm) return false;
      var links = tm.getElementsByTagName('a');
      if (!links.length) return false;
      var isSys = false, i;
      for (i = 0; i < links.length; i++) {
        var h = links[i].getAttribute('href') || '';
        if (h.indexOf('Advanced_System_Content') >= 0 ||
            h.indexOf('Advanced_OperationMode_Content') >= 0 ||
            h.indexOf('Advanced_HwCheck_Content') >= 0) isSys = true;
        if (h.indexOf('Advanced_HwCheck_Content') >= 0) return true;
      }
      if (!isSys) return true;
      var last = links[links.length - 1];
      var node = last.parentNode && last.parentNode.tagName === 'LI'
        ? last.parentNode : last;
      var clone = node.cloneNode(true);
      var a = clone.tagName === 'A' ? clone : clone.getElementsByTagName('a')[0];
      if (!a) return true;
      a.setAttribute('href', 'Advanced_HwCheck_Content.asp');
      a.textContent = '硬件检测';
      var onHw = location.pathname.indexOf('Advanced_HwCheck_Content') >= 0;
      var items = tm.getElementsByTagName('li');
      if (onHw) {
        for (i = 0; i < items.length; i++)
          items[i].className = items[i].className.replace(/\bactive\b/g, '').trim();
        for (i = 0; i < links.length; i++)
          links[i].className = links[i].className.replace(/\bactive\b/g, '').trim();
      }
      if (clone.tagName === 'LI')
        clone.className = onHw ? (clone.className.replace(/\bactive\b/g,'').trim() + ' active').trim()
                               : clone.className.replace(/\bactive\b/g, '').trim();
      a.className = onHw ? (a.className.replace(/\bactive\b/g,'').trim() + ' active').trim()
                         : a.className.replace(/\bactive\b/g, '').trim();
      node.parentNode.appendChild(clone);
      return true;
    }catch(e){ return true; }
  }
  var tries = 0;
  function tick(){ if (addTab() || ++tries > 30) return; setTimeout(tick, 100); }
  if (document.readyState === 'complete') tick();
  else window.addEventListener('load', tick);
})();
"""
    open(state, "w", encoding="utf-8").write(s)
    print("state.js hwcheck tab appended")
print("hwcheck patch OK")
