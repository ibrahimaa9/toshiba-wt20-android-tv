#!/bin/bash
# Runs as the build user INSIDE the chroot, after a tablet build (lineage_pc_x86_64): makes the
# dual-boot installer stick of the TABLET system, the one that keeps Windows:
#   ~/images/<name>-wt20-dual.img
# Same stick as the Android TV one (make-tv-stick.sh: unattended install into the free space on a
# WT20, /windows with the preparation scripts and the boot chooser), with the texts that say
# "Android TV" changed to "LineageOS" / "Android": the GRUB entry, the two READMEs, the name of
# the firmware boot entry and the title of the preparation dialog. Nothing else differs.
set -euo pipefail
DUAL=~/dual
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
mkdir "$WORK/dual" "$WORK/dual/windows"
ln -s "$DUAL/tools" "$WORK/dual/tools"
ln -s "$DUAL/out" "$WORK/dual/out"
python3 - "$DUAL/windows" "$WORK/dual/windows" <<'EOF'
import os, sys
src, dst = sys.argv[1:]
for name in sorted(os.listdir(src)):
    data = open(os.path.join(src, name), "rb").read()
    before = data
    data = data.replace("أندرويد TV".encode(), "أندرويد".encode())
    data = data.replace(b"Android TV on a Toshiba WT20 next to Windows (dual boot)\r\n" + b"=" * 55,
                        b"LineageOS on a Toshiba WT20 next to Windows (dual boot)\r\n" + b"=" * 54)
    data = data.replace(b"This stick installs Android TV next to", b"This stick installs LineageOS (Android 16) next to")
    data = data.replace(b"Android TV", b"Android")
    open(os.path.join(dst, name), "wb").write(data)
    print(name, "changed" if data != before else "same")
texts = b"".join(open(os.path.join(dst, n), "rb").read() for n in os.listdir(dst))
assert b"Android TV" not in texts and b"$entryName = 'Android (WT20)'" in texts
assert rb"-match 'Android \(WT20\)'" in texts
EOF
sed -e 's|-wt20-tv-dual\.img|-wt20-dual.img|' \
    -e 's|menuentry "Install Android TV next to Windows|menuentry "Install LineageOS next to Windows|' \
    "$DUAL/make-tv-stick.sh" > "$WORK/make-stick.sh"
grep -q 'Install LineageOS next to Windows' "$WORK/make-stick.sh"
grep -q 'wt20-dual.img' "$WORK/make-stick.sh"
PRODUCT=pc_x86_64 bash "$WORK/make-stick.sh" "$WORK/dual"
