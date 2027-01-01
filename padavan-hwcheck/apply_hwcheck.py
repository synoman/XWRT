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
        if "romfs" in s:
            s += ("\n# hw-check (XTools)\n"
                  "romfs::\n\t$(ROMFSINST) -p +x /usr/sbin/hw-check.sh\n")
            open(mk, "w", encoding="utf-8").write(s)
            print("scripts Makefile patched (romfs install hw-check.sh)")
        else:
            print("WARNING: scripts Makefile has no romfs target; hw-check.sh may not install")
    else:
        print("scripts Makefile already mentions hw-check")
else:
    print("WARNING: no user/scripts/Makefile")
# homepage link
idx = os.path.join(www, "index.asp")
s = open(idx, encoding="utf-8", errors="ignore").read()
if "Advanced_HwCheck_Content.asp" not in s:
    link = ('<div style="text-align:center;padding:8px">'
            '<a href="Advanced_HwCheck_Content.asp" style="color:#90caf9">硬件全面检测（无线/WAN/LAN/EEPROM/LED）</a></div>\n')
    s = s.replace("</body>", link + "</body>", 1) if "</body>" in s else s + link
    open(idx, "w", encoding="utf-8").write(s)
    print("homepage hwcheck link added")
print("hwcheck patch OK")
