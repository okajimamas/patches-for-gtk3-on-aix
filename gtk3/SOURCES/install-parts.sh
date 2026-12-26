#!/opt/freeware/bin/bash
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 okajimamas
# Usage: install-parts.sh <folder with the sources> <work folder of build-parts.sh> <prefix> <buildroot>
# Copies the stage into the buildroot, leaves out what is not shipped, and writes main.files and devel.files.
set -e; SRC=$1 B=$2 P=$3 BR=$4; [ -n "$BR" ] && [ "$BR" != / ]
export PATH=/opt/freeware/bin:/usr/bin:/usr/sbin OBJECT_MODE=64 LC_ALL=C; umask 022
I=$BR$P; mkdir -p $BR/opt; [ -d $I ] && { echo "$I exists"; exit 1; }
mkdir -p $(dirname $I); cp -RP $B/stage$P $I; cd $I
rm -rf lib/python3* lib/systemd lib/gtk-2.0 lib/gnome-settings-daemon-3.0 share/xcb share/man share/doc share/gtk-doc include/X11/Xtrans
rm -f lib/pkgconfig/xcb-proto.pc share/pkgconfig/xcb-proto.pc share/pkgconfig/xtrans.pc share/aclocal/xtrans.m4
# links to members of archives, for example libcairo.so -> libcairo.so.2: no such files on AIX
find lib -type l -name '*.so*' -exec rm -f {} \;
# Libraries and programs without symbol tables. The loader section, which linking needs, stays.
for f in lib/*.a lib/gtk-3.0/3.0.0/*/*.so bin/* libexec/*; do /usr/bin/dump -X64 -ov "$f" > /dev/null 2>&1 && { chmod u+w $f; /usr/bin/strip -X64 $f; }; done
# generated files
/opt/freeware/bin/glib-compile-schemas --strict share/glib-2.0/schemas
LP=$I/lib:/opt/freeware/lib/pthread/ppc64:/opt/freeware/lib:/opt/freeware/lib64
env LIBPATH=$LP bin/gtk-query-immodules-3.0 $I/lib/gtk-3.0/3.0.0/immodules/*.so > $B/immodules.tmp
# the same text as gtk3-common-update-immodules writes, so that the file counts as unchanged after its use
sed "s,$BR,,g; s,^# Created by .*bin/,# Created by $P/bin/," $B/immodules.tmp > lib/gtk-3.0/3.0.0/immodules.cache; grep -c "^\"$P/lib" lib/gtk-3.0/3.0.0/immodules.cache
C=$BR/opt/freeware/etc/fonts/conf.d; mkdir -p $C; cp $SRC/05-gtk3-common-unofficial.conf $C/; chmod 644 $C/*
mkdir -p etc/gtk-3.0 share/gtk3-common share/doc share/licenses
cp $SRC/settings.ini etc/gtk-3.0/; cp $SRC/gtk3-common-env.sh share/gtk3-common/; cp $SRC/gtk3-common-update-immodules bin/; cp $SRC/README.AIX share/doc/
for d in $B/src/*/; do n=$(basename $d); case $n in old-*|xcb-proto-*|xtrans-*) continue;; esac
  mkdir share/licenses/$n; for l in $d/COPYING* $d/LICENSE* $d/LICENCE*; do [ -f "$l" ] && cp "$l" share/licenses/$n/; done; ls share/licenses/$n | grep . > /dev/null || { echo "no licence text: $n"; exit 1; }; done
find . -type d -exec chmod 755 {} \;; find . -type f -exec chmod 644 {} \;; chmod 755 bin/* libexec/* lib/*.a lib/gtk-3.0/3.0.0/*/*.so
# what belongs to -devel
dev='^(include|lib/pkgconfig|share/pkgconfig|share/aclocal|share/gettext)(/|$)|^share/gtk-3\.0/(gtkbuilder\.rng|valgrind)|^share/licenses/(xorgproto|libpthread-stubs)|^bin/(gtk-builder-tool|gtk-query-settings|gtk-encode-symbolic-svg|pango-list|pango-segmentation|pango-view)$'
find . \( -type d -o -type f -o -type l \) | sed 's,^\./,,' | grep -v '^\.$' | sort > $B/all
{ while read f; do if echo "$f" | grep -qE "$dev"; then o=$B/devel.files; else o=$B/main.files; fi; if [ -d "$f" ]; then echo "%dir $P/$f"; else echo "$P/$f"; fi >> $o.new; done; } < $B/all
echo "%dir $P" >> $B/main.files.new
grep -vE "etc/gtk-3.0/settings.ini|immodules.cache" $B/main.files.new > $B/main.files; mv $B/devel.files.new $B/devel.files; rm -f $B/main.files.new
wc -l $B/main.files $B/devel.files; du -sk .
