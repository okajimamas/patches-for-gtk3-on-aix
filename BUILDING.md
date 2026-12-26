# Building the packages

## 1. What you need

- AIX 7.3, 64-bit. Built on 7300-04-02.
- About 1.5 GB of free space for GTK 3 and 120 MB for the font.
- Packages of the [AIX Toolbox](https://www.ibm.com/support/pages/aix-toolbox-open-source-software-overview).
  The spec file lists them as `BuildRequires`. The build uses the GCC of the Toolbox
  (tested with 13.3.0), and `dump`, `strip`, `nm`, `ar` and `ld` of AIX in `/usr/bin`.
- The AIX filesets `bos.adt.include` and `bos.adt.libm`. `X11.adt` was installed on the
  build machine too.
- `curl` for the downloads.

The test build ran as root, with unlimited data, memory and file size, a stack of
512 MB and 65536 open files (`ulimit`).

## 2. Get the sources

    sh fetch-sources.sh

It puts the 30 archives into `gtk3/SOURCES`, and the two fonts with their licence into
`font/SOURCES`. Every file is compared with `SOURCES.sha256`. If an address no longer
works, get the file elsewhere, put it into the same folder and run the script again:
it only accepts files with the right checksum.

GitHub makes the libepoxy archive when it is asked for, so its checksum could change
one day. It was still the same on 2026-12-27.

## 3. Build

`gtk3` and `font` are each a complete `_topdir` for rpmbuild. Start in the top folder of
this repository:

    export PATH=/opt/freeware/bin:/usr/bin:/usr/sbin:/sbin
    TOP=`pwd`; mkdir -p $TOP/tmp

    cd $TOP/gtk3
    rpmbuild --define "_topdir $TOP/gtk3" --define "_tmppath $TOP/tmp" \
      --define "jobs 8" -bb SPECS/gtk3-common-unofficial.spec

    cd $TOP/font
    rpmbuild --define "_topdir $TOP/font" --define "_tmppath $TOP/tmp" \
      -bb SPECS/noto-sans-cjk-jp-fonts-unofficial.spec

GTK 3 takes about 12 minutes with 8 jobs and 19 with 2; without `jobs` it uses 4. The
packages are in `gtk3/RPMS/ppc` and `font/RPMS/noarch`. The build neither needs nor
touches an installed `/opt/gtk3-common`.

rpmbuild deletes its build folder when it succeeds. To keep it, with the logs of the parts
in its `log` folder, add `--noclean`.

To make a source package, use `.` as `_topdir`. rpm writes the expanded spec file into
the header, and with it an absolute path:

    cd $TOP/gtk3
    rpmbuild --define "_topdir ." -bs SPECS/gtk3-common-unofficial.spec

The same works for the font in `font`.

## 4. Install

The Toolbox packages must be at least as new as those of the build. On an older image
this updates glib2, zlib and expat, which Python and dnf use too. Look first at what
would change, and keep the old packages:

    dnf --assumeno install glib2 zlib expat

rpm doesn't fetch what a package requires, so install the Toolbox packages first, as root:

    dnf install glib2 gdk-pixbuf harfbuzz fontconfig freetype2 fribidi libpng zlib gettext \
      dbus libgcc shared-mime-info expat dejavu-sans-fonts dejavu-sans-mono-fonts

Then, in the top folder of this repository:

    rpm -ivh gtk3/RPMS/ppc/gtk3-common-unofficial-3.24.43-4*.rpm
    rpm -ivh font/RPMS/noarch/noto-sans-cjk-jp-fonts-unofficial-2.004-2*.rpm  # for Japanese text

`gtk3-common-unofficial-devel` has the headers and pkg-config files.

Never put `/opt/gtk3-common/lib` into `LIBPATH` for a whole session: `mwm` and `aixterm`
need the `libX11.a` of AIX and don't start with this one. The right way to link a
program is in [gtk3/SOURCES/README.AIX](gtk3/SOURCES/README.AIX).
