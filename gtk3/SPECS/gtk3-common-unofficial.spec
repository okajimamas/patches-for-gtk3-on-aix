# SPDX-License-Identifier: MIT
# Copyright (c) 2026 okajimamas
# Unofficial AIX package of GTK 3 and the libraries it needs, for /opt/gtk3-common.
# Build:       rpmbuild --define "_topdir <dir>" -bb gtk3-common-unofficial.spec
# Source rpm:  in <dir>: rpmbuild --define "_topdir ." -bs SPECS/gtk3-common-unofficial.spec
#              (the header of a source rpm keeps the expanded spec, with it an absolute _topdir)
# The build does not need or touch the real /opt/gtk3-common.
%global prefix   /opt/gtk3-common
%{!?jobs: %global jobs 4}

# Nothing that identifies the build machine or a person goes into the package.
%global _buildhost            aix-build.invalid
%global packager              Unofficial build
%global vendor                Unofficial build (not affiliated with the upstream projects)
%global debug_package         %{nil}
%global __os_install_post     %{nil}

Name:           gtk3-common-unofficial
Version:        3.24.43
Release:        4
Summary:        GTK 3 and the libraries it needs, in /opt/gtk3-common (unofficial AIX build)
License:        LGPL-2.0-or-later AND LGPL-2.1-or-later AND (LGPL-2.1-only OR MPL-1.1) AND MIT AND MIT-open-group AND X11 AND HPND AND HPND-sell-variant AND ISC AND GPL-2.0-or-later AND LicenseRef-Public-Domain
URL:            https://www.gtk.org/
Group:          System Environment/Libraries
Vendor:         %{vendor}
Packager:       %{packager}
Source0:        at-spi2-atk-2.38.0.tar.xz
Source1:        at-spi2-core-2.38.0.tar.xz
Source2:        atk-2.38.0.tar.xz
Source3:        cairo-1.18.4.tar.xz
Source4:        gtk+-3.24.43.tar.xz
Source5:        hicolor-icon-theme-0.17.tar.xz
Source6:        libICE-1.1.2.tar.xz
Source7:        libSM-1.2.6.tar.xz
Source8:        libX11-1.8.14.tar.xz
Source9:        libXau-1.0.12.tar.xz
Source10:       libXcomposite-0.4.7.tar.xz
Source11:       libXcursor-1.2.3.tar.xz
Source12:       libXdamage-1.1.7.tar.xz
Source13:       libXdmcp-1.1.5.tar.xz
Source14:       libXext-1.3.7.tar.xz
Source15:       libXfixes-6.0.2.tar.xz
Source16:       libXi-1.8.4.tar.xz
Source17:       libXinerama-1.1.6.tar.xz
Source18:       libXrandr-1.5.5.tar.xz
Source19:       libXrender-0.9.13.tar.xz
Source20:       libXtst-1.2.6.tar.xz
Source21:       libepoxy-1.5.10.tar.gz
Source22:       libpthread-stubs-0.5.tar.xz
Source23:       libxcb-1.17.0.tar.xz
Source24:       pango-1.50.14.tar.xz
Source25:       pixman-0.46.4.tar.xz
Source26:       tango-icon-theme-0.8.90.tar.gz
Source27:       xcb-proto-1.17.0.tar.xz
Source28:       xorgproto-2026.1.tar.xz
Source29:       xtrans-1.6.0.tar.xz
# Scripts, texts and patches. build-parts.sh applies the patches, each to the part in its name.
Source100:      build-parts.sh
Source101:      install-parts.sh
Source102:      SOURCES.sha256
Source103:      README.AIX
Source104:      gtk3-common-env.sh
Source105:      gtk3-common-update-immodules
Source106:      settings.ini
Source107:      at-spi2-atk-2.38.0-aix-short-names.patch
Source108:      at-spi2-core-2.38.0-aix-short-names.patch
Source109:      atk-2.38.0-aix-short-names.patch
Source110:      cairo-1.18.4-aix-short-names.patch
Source111:      gtk+-3.24.43-aix-short-names.patch
Source112:      gtk+-3.24.43-aix.patch
Source113:      libepoxy-1.5.10-aix-short-names.patch
Source114:      libepoxy-1.5.10-aix.patch
Source115:      pango-1.50.14-aix-short-names.patch
Source116:      pixman-0.46.4-aix-short-names.patch
Source117:      05-gtk3-common-unofficial.conf
BuildRoot:      %{_topdir}/BUILDROOT/%{name}-%{version}-%{release}

# What the build used. The versions of the -devel packages are those of the tested build.
BuildRequires:  gcc >= 13
BuildRequires:  gcc-c++ >= 13
BuildRequires:  bash
BuildRequires:  coreutils
BuildRequires:  findutils
BuildRequires:  gawk
BuildRequires:  grep
BuildRequires:  gzip
BuildRequires:  make
BuildRequires:  meson >= 1.12.1
BuildRequires:  ninja-build
BuildRequires:  patch
BuildRequires:  pkg-config
BuildRequires:  python3 >= 3.12
BuildRequires:  sed
BuildRequires:  tar
BuildRequires:  xz
BuildRequires:  glib2-devel >= 2.87.3
BuildRequires:  gdk-pixbuf-devel >= 2.35.1
BuildRequires:  harfbuzz-devel >= 12.3.0
BuildRequires:  fontconfig-devel >= 2.17.1
BuildRequires:  freetype2-devel >= 2.14.3
BuildRequires:  fribidi-devel >= 1.0.13
BuildRequires:  libpng-devel >= 1.6.53
BuildRequires:  zlib-devel >= 1.4
BuildRequires:  gettext-devel >= 0.21
BuildRequires:  dbus-devel >= 1.16.2
BuildRequires:  expat-devel >= 2.11.0
BuildRequires:  pcre2-devel >= 10.49
BuildRequires:  libffi-devel >= 3.4.4
BuildRequires:  bzip2-devel >= 1.0.8
BuildRequires:  xz-devel >= 5.8.5
BuildRequires:  shared-mime-info >= 1.6

# rpm must not offer these private libraries to other packages, and their needs must not be
# answered by the older libraries of the AIX Toolbox. This tag is needed in each package.
AutoReqProv:    no
Provides:       gtk3-common(abi) = 1
# From the import tables of the libraries, with the versions they were built with.
Requires:       glib2 >= 2.87.3
Requires:       gdk-pixbuf >= 2.35.1
Requires:       harfbuzz >= 12.3.0
Requires:       fontconfig >= 2.17.1
Requires:       freetype2 >= 2.14.3
Requires:       fribidi >= 1.0.13
Requires:       libpng >= 1.6.53
Requires:       zlib >= 1.4
Requires:       gettext >= 0.21
Requires:       dbus >= 1.16.2
Requires:       libgcc >= 13
Requires:       shared-mime-info >= 1.6
Requires:       expat >= 2.11.0
# Pango needs TrueType or OpenType fonts. AIX has only PCF and Type 1 fonts by default.
Requires:       dejavu-sans-fonts
Requires:       dejavu-sans-mono-fonts

%description
GTK 3.24.43 with cairo, Pango, pixman, ATK, AT-SPI, libepoxy and the X.Org client
libraries, for programs that are built for AIX and need newer versions than the AIX
Toolbox has. 64-bit only. Everything is installed under %{prefix}, except one small
file that tells Fontconfig about the font folder of the AIX Toolbox. This is an unofficial build, not made or supported by the projects.
Read %{prefix}/share/doc/README.AIX before you use it.

%package devel
Summary:        Headers and pkg-config files for %{name}
Group:          Development/Libraries
AutoReqProv:    no
Requires:       %{name} = %{version}-%{release}
Requires:       glib2-devel >= 2.87.3
Requires:       gdk-pixbuf-devel >= 2.35.1
Requires:       harfbuzz-devel >= 12.3.0
Requires:       fontconfig-devel >= 2.17.1
Requires:       freetype2-devel >= 2.14.3
Requires:       fribidi-devel >= 1.0.13
Requires:       libpng-devel >= 1.6.53
Requires:       zlib-devel >= 1.4
Requires:       dbus-devel >= 1.16.2

%description devel
Headers, pkg-config files and developer tools for programs that use the libraries
in %{prefix}. This is an unofficial build, not made or supported by the projects.

%prep
%setup -q -c -T

%build
/opt/freeware/bin/bash %{_sourcedir}/build-parts.sh %{_sourcedir} $(pwd) %{prefix} %{jobs}

%install
[ -n "%{buildroot}" ] && [ "%{buildroot}" != / ] || exit 1
/opt/freeware/bin/bash %{_sourcedir}/install-parts.sh %{_sourcedir} $(pwd) %{prefix} %{buildroot}

%files -f main.files
%defattr(-,root,system,-)
%config(noreplace) %{prefix}/etc/gtk-3.0/settings.ini
%config(noreplace) /opt/freeware/etc/fonts/conf.d/05-gtk3-common-unofficial.conf
%config(noreplace) %{prefix}/lib/gtk-3.0/3.0.0/immodules.cache

%files devel -f devel.files
%defattr(-,root,system,-)

%changelog
* Sun Dec 27 2026 Unofficial build - 3.24.43-4
- Add BuildRequires and licence notices; nothing else is changed

* Sat Dec 26 2026 Unofficial build - 3.24.43-3
- Need the DejaVu fonts, and tell Fontconfig about the font folder of the AIX Toolbox
- Need expat 2.11.0, which the libraries were built with
- README.AIX: fonts, and updates on older images
- The libraries are the same as in 3.24.43-2

* Sat Dec 26 2026 Unofficial build - 3.24.43-2
- Use the same libintl as GLib: labels of GTK were not translated
- Search /opt/freeware/lib before /opt/freeware/lib64
- gtk3-common-env.sh sets LANGUAGE for locales with upper case names

* Sat Dec 26 2026 Unofficial build - 3.24.43-1
- First package
