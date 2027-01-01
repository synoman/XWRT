#!/usr/bin/env python3
# Fix dropbear SSH startup: dropbear 2026.94 dropped wl500g-era -4/-6
# address-family options ("Invalid option -4" in syslog, SSH never starts).
# Usage: apply_dropbear.py <trunk_dir>
# Scans startup code (rc/, scripts/, dropbear/sshd.sh) for dropbear
# invocations carrying standalone -4/-6 args and removes them.
# Listening address is already pinned via -p [address:]port where needed,
# so dropping -4 keeps IPv4 LAN access working.
import os, re, sys

trunk = sys.argv[1]
roots = [os.path.join(trunk, "user/rc"),
         os.path.join(trunk, "user/scripts"),
         os.path.join(trunk, "user/dropbear")]
patched = []
for root in roots:
    for dirpath, dirs, files in os.walk(root):
        # skip bundled dropbear upstream sources
        dirs[:] = [d for d in dirs if not d.startswith("dropbear-")]
        for fn in files:
            if not fn.endswith((".c", ".h", ".sh")):
                continue
            fp = os.path.join(dirpath, fn)
            try:
                s = open(fp, encoding="utf-8", errors="ignore").read()
            except Exception:
                continue
            if "dropbear" not in s:
                continue
            out_lines = []
            changed = False
            for line in s.split("\n"):
                if "dropbear" in line or "sshd" in line or "key_4" in line or "key_6" in line:
                    new = line
                    # sshd.sh form: key_4="-4" assignment + $key_4 in dropbear cmd
                    if re.match(r'\s*key_[46]=', new):
                        new = re.sub(r'key_[46]="-[46]"', 'key_4=""', new)
                        new = re.sub(r"key_[46]='-[46]'", "key_4=''", new)
                    new = re.sub(r'\$key_[46]\b', '', new)
                    new = re.sub(r'\$\{key_[46]\}', '', new)
                    # C argv form: "-4",  /  "-6",
                    new = re.sub(r'"-[46]"\s*,\s*', '', new)
                    # shell form: dropbear -4 -p ... / "dropbear -4 ..."
                    new = re.sub(r'(?<=[\s"\'])-[46](?=[\s"\'])', '', new)
                    new = re.sub(r'  +', ' ', new)
                    if new != line:
                        changed = True
                        print("dropbear -4/-6 removed:", fp, ":", line.strip(), "->", new.strip())
                        line = new
                out_lines.append(line)
            if changed:
                open(fp, "w", encoding="utf-8").write("\n".join(out_lines))
                patched.append(fp)

# verify: no dropbear line still carries standalone -4/-6
bad = []
for root in roots:
    for dirpath, dirs, files in os.walk(root):
        dirs[:] = [d for d in dirs if not d.startswith("dropbear-")]
        for fn in files:
            if not fn.endswith((".c", ".h", ".sh")):
                continue
            fp = os.path.join(dirpath, fn)
            try:
                for line in open(fp, encoding="utf-8", errors="ignore"):
                    if "dropbear" in line and re.search(r'(?<=[\s"\'])-[46](?=[\s"\',])', line):
                        bad.append((fp, line.strip()))
                    if re.search(r'key_[46]="-[46]"', line) or "$key_4" in line or "$key_6" in line:
                        bad.append((fp, line.strip()))
            except Exception:
                pass
if bad:
    print("STILL PRESENT:", bad)
    sys.exit(1)
print("dropbear fix OK, patched files:", patched if patched else "(none found - upstream may already be clean)")
