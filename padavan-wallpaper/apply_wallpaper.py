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
body.default{background:url("../img/bg/wood.jpg") no-repeat scroll center top transparent;background-size:cover}
body.gradient{background:linear-gradient(135deg,#1a2a4a,#3a5a7a 55%,#7a4a6a) fixed;background-size:cover}
body.dark{background:#282828}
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
print("wallpaper patch OK")
