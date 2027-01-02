#!/usr/bin/env python3
# Padavan SSH motd injector. Usage: apply_motd.py <trunk_dir> <motd_dir>
# Installs motd-extra.sh -> /etc_ro/motd-extra.sh (via user/scripts Makefile romfs),
# hooks it into user/scripts/profile right after /etc_ro/sysinfo.sh. Idempotent.
import os, re, shutil, sys
trunk, src = sys.argv[1], sys.argv[2]
scripts = os.path.join(trunk, "user/scripts")
assert os.path.isdir(scripts), scripts
dst = os.path.join(scripts, "motd-extra.sh")
shutil.copyfile(os.path.join(src, "motd-extra.sh"), dst)
os.chmod(dst, 0o755)
print("motd-extra.sh installed to user/scripts")

mk = os.path.join(scripts, "Makefile")
s = open(mk, encoding="utf-8", errors="ignore").read()
if "motd-extra" not in s:
    anchor = "$(ROMFSINST) -p +x $(THISDIR)/sysinfo.sh /etc_ro/sysinfo.sh\n"
    assert anchor in s, "sysinfo romfs anchor not found in scripts Makefile"
    s = s.replace(anchor, anchor + "\t$(ROMFSINST) -p +x $(THISDIR)/motd-extra.sh /etc_ro/motd-extra.sh\n", 1)
    open(mk, "w", encoding="utf-8").write(s)
    print("scripts Makefile patched (romfs + motd-extra.sh)")

prof = os.path.join(scripts, "profile")
s = open(prof, encoding="utf-8", errors="ignore").read()
if "motd-extra.sh force" in s:
    print("profile hook already present (force)")
elif "motd-extra" in s:
    s = s.replace("/etc_ro/motd-extra.sh\n", "/etc_ro/motd-extra.sh force\n", 1)
    open(prof, "w", encoding="utf-8").write(s)
    print("profile hook upgraded to force")
else:
    anchor = "    /etc_ro/sysinfo.sh\n"
    assert anchor in s, "sysinfo call not found in profile"
    s = s.replace(anchor, anchor + "    [ -x /etc_ro/motd-extra.sh ] && /etc_ro/motd-extra.sh force\n", 1)
    open(prof, "w", encoding="utf-8").write(s)
    print("profile hooked after sysinfo.sh")
print("motd patch OK")
