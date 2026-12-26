# SPDX-License-Identifier: MIT
# Copyright (c) 2026 okajimamas
# Unofficial AIX package of two unchanged font files.
# Build:       rpmbuild --define "_topdir <dir>" -bb noto-sans-cjk-jp-fonts-unofficial.spec
# Source rpm:  in <dir>: rpmbuild --define "_topdir ." -bs SPECS/noto-sans-cjk-jp-fonts-unofficial.spec
%global fdir     /opt/freeware/share/fonts/noto-sans-cjk-jp
%global cdir     /opt/freeware/etc/fonts/conf.d
%global ddir     /opt/freeware/doc/noto-sans-cjk-jp-fonts-unofficial
%global _buildhost            aix-build.invalid
%global packager              Unofficial build
%global vendor                Unofficial build (not affiliated with the upstream projects)
%global debug_package         %{nil}
%global __os_install_post     %{nil}

Name:           noto-sans-cjk-jp-fonts-unofficial
Version:        2.004
Release:        2
Summary:        Japanese fonts Noto Sans CJK JP, Regular and Bold (unofficial AIX package)
License:        OFL-1.1
URL:            https://github.com/notofonts/noto-cjk
Group:          User Interface/X
Vendor:         %{vendor}
Packager:       %{packager}
BuildArch:      noarch
# from Sans/OTF/Japanese of the tag Sans2.004, the same as in 06_NotoSansCJKjp.zip
Source0:        NotoSansCJKjp-Regular.otf
Source1:        NotoSansCJKjp-Bold.otf
Source2:        LICENSE
Source3:        README.AIX
Source4:        66-noto-sans-cjk-jp-unofficial.conf
Source5:        SOURCES.sha256
BuildRoot:      %{_topdir}/BUILDROOT/%{name}-%{version}-%{release}
AutoReqProv:    no
Requires:       fontconfig

%description
The Japanese OpenType fonts Noto Sans CJK JP, Regular and Bold, unchanged from the release
Sans2.004, for programs that use the Fontconfig of the AIX Toolbox. This is an unofficial
package, not made or supported by the authors of the fonts.

%prep
cd %{_sourcedir} && /opt/freeware/bin/sha256sum -c SOURCES.sha256

%build

%install
[ -n "%{buildroot}" ] && [ "%{buildroot}" != / ] || exit 1
umask 022
mkdir -p %{buildroot}%{fdir} %{buildroot}%{cdir} %{buildroot}%{ddir}
cp %{SOURCE0} %{SOURCE1} %{SOURCE2} %{buildroot}%{fdir}/
cp %{SOURCE2} %{SOURCE3} %{buildroot}%{ddir}/
cp %{SOURCE4} %{buildroot}%{cdir}/
chmod 644 %{buildroot}%{fdir}/* %{buildroot}%{ddir}/* %{buildroot}%{cdir}/*

%post
if [ -x /opt/freeware/bin/fc-cache ]; then (umask 022; /opt/freeware/bin/fc-cache /opt/freeware/share/fonts %{fdir}) > /dev/null 2>&1; fi
exit 0

%postun
if [ -x /opt/freeware/bin/fc-cache ]; then (umask 022; /opt/freeware/bin/fc-cache /opt/freeware/share/fonts) > /dev/null 2>&1; fi
exit 0

%files
%defattr(-,root,system,-)
%dir %{fdir}
%{fdir}/*
%dir %{ddir}
%{ddir}/*
%config(noreplace) %{cdir}/66-noto-sans-cjk-jp-unofficial.conf

%changelog
* Sun Dec 27 2026 Unofficial build - 2.004-2
- Add licence notices; the fonts are not changed

* Sat Dec 26 2026 Unofficial build - 2.004-1
- First package
