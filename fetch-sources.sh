#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 okajimamas
# Download the sources of both packages into gtk3/SOURCES and font/SOURCES, and compare them
# with the SOURCES.sha256 there. Files that are already right are not fetched again.
# The two icon themes have a second address, the unchanged originals in the Ubuntu archive.
# Needs curl and sha256sum (coreutils), on AIX from the AIX Toolbox.
# Usage: sh fetch-sources.sh [gtk3|font]
PATH=/opt/freeware/bin:$PATH; export PATH
cd "`dirname "$0"`" || exit 1
top=`pwd`; bad=0

url() {
  case $1 in
    xorgproto-*|xcb-proto-*) echo https://www.x.org/releases/individual/proto/$1 ;;
    libpthread-stubs-*)      echo https://www.x.org/releases/individual/xcb/$1 ;;
    xtrans-*|libX*|libxcb-*|libICE-*|libSM-*) echo https://www.x.org/releases/individual/lib/$1 ;;
    cairo-*)          echo https://cairographics.org/releases/$1 ;;
    pixman-*)         echo https://www.cairographics.org/releases/$1 ;;
    pango-*)          echo https://download.gnome.org/sources/pango/1.50/$1 ;;
    atk-*)            echo https://download.gnome.org/sources/atk/2.38/$1 ;;
    at-spi2-core-*)   echo https://download.gnome.org/sources/at-spi2-core/2.38/$1 ;;
    at-spi2-atk-*)    echo https://download.gnome.org/sources/at-spi2-atk/2.38/$1 ;;
    gtk+-*)           echo https://download.gnome.org/sources/gtk+/3.24/$1 ;;
    libepoxy-1.5.10*) echo https://github.com/anholt/libepoxy/archive/refs/tags/1.5.10.tar.gz ;;
    hicolor-*)        echo https://icon-theme.freedesktop.org/releases/$1
                      echo http://archive.ubuntu.com/ubuntu/pool/main/h/hicolor-icon-theme/hicolor-icon-theme_0.17.orig.tar.xz ;;
    tango-*)          echo https://tango.freedesktop.org/releases/$1
                      echo http://archive.ubuntu.com/ubuntu/pool/universe/t/tango-icon-theme/tango-icon-theme_0.8.90.orig.tar.gz ;;
    NotoSansCJKjp-*)  echo https://raw.githubusercontent.com/notofonts/noto-cjk/Sans2.004/Sans/OTF/Japanese/$1 ;;
    LICENSE)          echo https://raw.githubusercontent.com/notofonts/noto-cjk/Sans2.004/LICENSE ;;
  esac
}

for part in ${1:-gtk3 font}; do
  cd "$top/$part/SOURCES" || exit 1
  while read sum file; do
    [ -f "$file" ] && [ "`sha256sum < "$file" | cut -c1-64`" = "$sum" ] && { echo "have     $file"; continue; }
    ok=
    for u in `url "$file"`; do
      curl -fsSL -o "$file.part" "$u" < /dev/null && [ "`sha256sum < "$file.part" | cut -c1-64`" = "$sum" ] && { ok=1; break; }
      echo "no luck  $u"
    done
    if [ -n "$ok" ]; then mv "$file.part" "$file"; echo "fetched  $file"
    else rm -f "$file.part"; echo "FAILED   $file"; bad=1; fi
  done < SOURCES.sha256
done
exit $bad
