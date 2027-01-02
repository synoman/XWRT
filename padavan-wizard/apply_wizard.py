#!/usr/bin/env python3
# Padavan mode wizard full version patcher. Usage: apply_wizard.py <trunk_dir> <wizard_dir>
import os, re, shutil, sys
trunk, wiz = sys.argv[1], sys.argv[2]
www = os.path.join(trunk, "user/www/n56u_ribbon_fixed")
assert os.path.isdir(www), www
shutil.copyfile(os.path.join(wiz, "Advanced_OperationMode_Content.asp"),
                os.path.join(www, "Advanced_OperationMode_Content.asp"))
print("wizard asp installed")

def clone_key(path, anchor, newkey, newval=None, event_zero=False):
    s = open(path, encoding="utf-8", errors="ignore").read()
    if '"%s"' % newkey in s:
        print(newkey, "already in", path); return
    m = re.search(r'^.*"%s".*$' % anchor, s, re.M)
    assert m, "anchor %s not found in %s" % (anchor, path)
    line = m.group(0)
    newline = line.replace('"%s"' % anchor, '"%s"' % newkey)
    if newval is not None:
        newline = re.sub(r'("[^"]*"\s*,\s*")[^"]*(")', r'\g<1>%s\g<2>' % newval, newline, count=1)
        # above may hit first pair; ensure second quoted token is newval
        parts = re.findall(r'"[^"]*"', newline)
        assert len(parts) >= 2, newline
    if event_zero:
        newline = re.sub(r'EVM_[A-Z_]+', '0', newline)
    s = s[:m.end()] + "\n" + newline + s[m.end():]
    open(path, "w", encoding="utf-8").write(s)
    print("added", newkey, "->", newline.strip())

# defaults.c: wizard_done default 0 (first-boot banner; empty on upgraded units = done)
clone_key(os.path.join(trunk, "user/shared/defaults.c"), "sw_mode", "wizard_done", "0")
# variables.c: whitelist wizard_done in same group as sw_mode, no restart event
clone_key(os.path.join(trunk, "user/httpd/variables.c"), "sw_mode", "wizard_done", event_zero=True)

# index.asp first-boot banner
idx = os.path.join(www, "index.asp")
s = open(idx, encoding="utf-8", errors="ignore").read()
if "wizard_done" not in s:
    banner = ('<script>if("<% nvram_get_x("", "wizard_done"); %>"==="0"){'
              'document.write(\'<div style="background:rgba(46,84,130,.9);color:#fff;padding:8px;text-align:center;border-bottom:1px solid rgba(255,255,255,.25)">'
              '尚未完成工作模式设置 <a href="Advanced_OperationMode_Content.asp" style="color:#bfe0ff">点击进入模式向导（路由/AP/中继）</a></div>\');}</script>\n')
    if "</body>" in s:
        s = s.replace("</body>", banner + "</body>", 1)
    else:
        s += banner
    open(idx, "w", encoding="utf-8").write(s)
    print("first-boot banner added to index.asp")
else:
    print("banner already present")
print("wizard patch OK")

# --- transparent theme check/fix (yuos-bit theme in lmq8267 source) ---
# Reference: bootstrap/img/bg/wood.jpg is a symlink to /etc/storage/bg/wood.jpg
# (user's own picture, no boot mount). Gradient stays underneath as fallback
# when no picture is uploaded; no !important so wallpaper body.<class> rules
# and the custom-URL rule can override. CSS files patched here live in
# bootstrap/css/, so the image path is ../img/bg/wood.jpg.
bgdir = os.path.join(www, "bootstrap/img/bg")
print("theme bg dir exists:", os.path.isdir(bgdir),
      os.listdir(bgdir) if os.path.isdir(bgdir) else "")
patched = 0
for root, _dirs, files in os.walk(www):
    for fn in files:
        if fn.endswith(".css"):
            fp = os.path.join(root, fn)
            try:
                css = open(fp, encoding="utf-8", errors="ignore").read()
            except Exception:
                continue
            if "wood.jpg" in css and "wizard-theme-fix" not in css:
                css += ("\n/* wizard-theme-fix: gradient fallback under transparent panels */\n"
                        "body{background:linear-gradient(135deg,#1a2a4a,#3a5a7a 55%,#7a4a6a) fixed,"
                        "url(../img/bg/wood.jpg) center/cover fixed;}\n")
                open(fp, "w", encoding="utf-8").write(css)
                patched += 1
                print("theme css patched:", fp)
print("theme css files patched:", patched)
