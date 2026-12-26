#!/opt/freeware/bin/bash
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 okajimamas
# Build all parts for one prefix that does not exist on the build machine.
# Usage: build-parts.sh <folder with the sources> <work folder> <prefix> <jobs>
# Result: <work folder>/stage/<prefix>. Later parts find the earlier ones there, through
# copies of the .pc files that point to the stage. The runtime path in the programs and
# libraries is the final one. Only the listed .pc files of the AIX Toolbox are visible.
set -e
SRC=$1 B=$2 P=$3 J=$4; STAGE=$B/stage; I=$STAGE$P
FW=/opt/freeware
export PATH=$FW/bin:/usr/bin:/usr/sbin OBJECT_MODE=64 PYTHONUTF8=1 PYTHONDONTWRITEBYTECODE=1 LC_ALL=C
unset LIBPATH LD_LIBRARY_PATH PKG_CONFIG_PATH CPATH C_INCLUDE_PATH LIBRARY_PATH
# lib before lib64: GLib loads $FW/lib/libintl.a, and a second libintl from lib64 would not know its text domains
RUNPATH=$P/lib:$FW/lib/pthread/ppc64:$FW/lib:$FW/lib64:/usr/lib:/lib
mkdir -p $B/pc $B/tb $B/log $B/stamp $B/bin $I
(cd $SRC && sha256sum -c --quiet SOURCES.sha256)

for m in glib-2.0 gobject-2.0 gio-2.0 gio-unix-2.0 gmodule-2.0 gmodule-export-2.0 gmodule-no-export-2.0 gthread-2.0 harfbuzz harfbuzz-gobject harfbuzz-subset \
  fontconfig freetype2 fribidi gdk-pixbuf-2.0 dbus-1 expat libpng libpng16 zlib bzip2 libffi liblzma libpcre2-8 libpcre2-16 libpcre2-32; do
  for d in $FW/lib64/pkgconfig $FW/lib/pkgconfig; do [ -f $d/$m.pc ] && { ln -sf $d/$m.pc $B/tb/$m.pc; break; }; done; done
# Without -L, or meson binds to libdbus-1.so instead of the archive. The folder is in LDFLAGS anyway.
rm $B/tb/dbus-1.pc; sed 's,-L[^ ]*,,' $FW/lib64/pkgconfig/dbus-1.pc > $B/tb/dbus-1.pc
export PKG_CONFIG=$FW/bin/pkg-config PKG_CONFIG_LIBDIR=$B/pc:$B/tb

# libintl is imported by its full path, as GLib does, so GTK and GLib share one copy whatever path a program has
{ echo "#! $FW/lib/libintl.a(libintl.so.8)"; /usr/bin/dump -X64 -Tv $FW/lib/libintl.a | awk '/^\/.*\[/{m=($0 ~ /\[libintl\.so\.8\]/)} m && / EXP / && $NF !~ /^_/{print $NF}' | sort -u; } > $B/libintl.imp
grep -qx libintl_dgettext $B/libintl.imp && grep -qx dgettext $B/libintl.imp || { echo "no libintl symbols"; exit 1; }

# meson and libtool add runtime paths of their own; the last one wins, so ours goes to the end.
cat > $B/bin/cc <<W
#!/usr/bin/ksh
for a in "\$@"; do case "\$a" in -c|-E|-S|-M|-MM|--version|-v|-dumpversion|-dumpmachine|-print-*|--print-*|-dM) exec $FW/bin/gcc -maix64 "\$@";; esac; done
# gcc writes the name of a temporary file into each library, so keep it without a folder
export TMPDIR=.
n=\$#; i=0; while [ \$i -lt \$n ]; do a=\$1; shift; case "\$a" in -lintl|*/libintl.a) a=-Wl,-bI:$B/libintl.imp;; esac; set -- "\$@" "\$a"; i=\$((i+1)); done
exec $FW/bin/gcc -maix64 "\$@" -Wl,-blibpath:$RUNPATH
W
chmod 755 $B/bin/cc
MAP="-ffile-prefix-map=$I=$P -ffile-prefix-map=$B/src=."
export CC=$B/bin/cc CXX="g++ -maix64" CFLAGS="-O2 -pthread $MAP" CXXFLAGS="-O2 -pthread $MAP" CPPFLAGS="-I$I/include -I$FW/include"

sync() { # after each part: pkg-config copies; no libtool files, they name libraries at the final place
  find $I -name '*.la' -exec rm -f {} \;
  for f in $I/lib/pkgconfig/*.pc $I/share/pkgconfig/*.pc; do [ -f "$f" ] && sed "s,$P,$I,g" "$f" > $B/pc/$(basename "$f"); done
  # GTK reads "prefix" of x11.pc and compiles it in, to find the compose tables of libX11: the final place
  [ -f $B/pc/x11.pc ] && sed -i "s,\${prefix},$I,g; s,\${exec_prefix},$I,g; s,^prefix=.*,prefix=$P," $B/pc/x11.pc; return 0; }
part() { # NAME COMMAND...: unpack, patch, build and install once
  n=$1; shift; [ -f $B/stamp/$n ] && return 0; echo "== $n $(date +%H:%M:%S)"
  mkdir -p $B/src; cd $B/src; [ -d "$n" ] && mv $n old-$n-$(date +%s); tar xf $SRC/$n.tar.?z; cd $n
  touch $B/begin; sleep 1
  for p in $SRC/$n-aix*.patch; do [ -f "$p" ] && $FW/bin/patch -p1 < $p; done
  if ("$@") > $B/log/$n.log 2>&1; then :; else echo "FAILED: $n"; grep -nE "rror:|ERROR|ndefined" $B/log/$n.log | head -20; tail -25 $B/log/$n.log; exit 1; fi
  sync; touch $B/stamp/$n; }
xorg() { set -e
  export AR="ar -X64" NM="/usr/bin/nm -X64 -B" RANLIB="ranlib -X64" MAKE=gmake CONFIG_SHELL=$FW/bin/bash PYTHON=$FW/bin/python3
  export LDFLAGS="-L$I/lib -L$FW/lib -Wl,-bbigtoc"
  bash ./configure --prefix=$P --libdir=$P/lib --enable-shared --disable-static "$@"; gmake -j$J; gmake install DESTDIR=$STAGE; }
mes() { set -e
  export LDFLAGS="-L$I/lib -L$FW/lib64 -L$FW/lib -Wl,-bbigtoc"
  meson setup _b --prefix=$P --libdir=lib --buildtype=release -Ddefault_library=shared --wrap-mode=nofallback "$@"
  ninja -C _b -j$J; DESTDIR=$STAGE meson install -C _b --no-rebuild
  # meson takes folders out of the runtime path while it installs; put the files in as they were linked
  find $I/lib $I/bin $I/libexec -type f -newer $B/begin \( -name '*.a' -o -name '*.so' -o -path '*/bin/*' -o -path '*/libexec/*' \) 2>/dev/null | while read f; do
    o=$(find _b -type f -name "$(basename $f)" ! -path '*.p/*'); [ "$(echo "$o" | wc -l)" = 1 ] && [ -n "$o" ] && cp "$o" "$f"; done; return 0; }

for x in xorgproto-2026.1 xcb-proto-1.17.0 xtrans-1.6.0 libXau-1.0.12 libXdmcp-1.1.5 libpthread-stubs-0.5; do part $x xorg; done
part libxcb-1.17.0 xorg --disable-devel-docs
part libX11-1.8.14 xorg --disable-specs
for x in libXext-1.3.7 libXfixes-6.0.2 libXrender-0.9.13 libXrandr-1.5.5 libXcomposite-0.4.7 libXdamage-1.1.7 libXcursor-1.2.3 libXi-1.8.4 libXinerama-1.1.6 libXtst-1.2.6 libICE-1.1.2 libSM-1.2.6; do part $x xorg; done
part pixman-0.46.4 mes -Dgtk=disabled -Dlibpng=disabled -Dopenmp=disabled -Dvmx=enabled -Dtests=disabled -Ddemos=disabled
part cairo-1.18.4 mes -Dtests=disabled -Dgtk_doc=false -Dspectre=disabled -Dsymbol-lookup=disabled
part pango-1.50.14 mes -Dintrospection=disabled -Dgtk_doc=false -Dinstall-tests=false -Dcairo=enabled -Dfreetype=enabled -Dfontconfig=enabled -Dxft=disabled -Dlibthai=disabled -Dsysprof=disabled
part libepoxy-1.5.10 mes -Dtests=false -Degl=no -Dglx=yes -Dx11=true
part atk-2.38.0 mes -Dintrospection=false -Ddocs=false
part at-spi2-core-2.38.0 mes -Dintrospection=no -Ddocs=false -Dx11=yes -Ddbus_daemon=$FW/bin/dbus-daemon
part at-spi2-atk-2.38.0 mes -Dtests=false
part gtk+-3.24.43 mes -Dx11_backend=true -Dwayland_backend=false -Dprint_backends=file -Dcolord=no -Dintrospection=false -Dgtk_doc=false -Dman=false -Ddemos=false -Dexamples=false -Dtests=false -Dinstalled_tests=false
part hicolor-icon-theme-0.17 xorg
tango() { set -e; T=$I/share/icons/Tango; D=
  for s in 16 22 32; do for d in $s"x"$s/*/; do d=${d%/}; ls $d/*.png > /dev/null 2>&1 || continue; mkdir -p $T/$d; cp $d/*.png $T/$d/; D=$D,$d; done; done
  { printf '[Icon Theme]\nName=Tango\nComment=Tango Icon Theme (PNG icons only)\nInherits=hicolor\nDirectories=%s\n' "${D#,}"
    for d in ${D//,/ }; do s=${d%%x*}; printf '\n[%s]\nSize=%s\nType=Threshold\nThreshold=3\n' $d $s; done; } > $T/index.theme; }
part tango-icon-theme-0.8.90 tango
echo "ALL PARTS BUILT $(date +%H:%M:%S)"
