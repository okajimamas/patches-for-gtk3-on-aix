# SPDX-License-Identifier: MIT
# Copyright (c) 2026 okajimamas
# Read this file at the start of a program's start script:   . /opt/gtk3-common/share/gtk3-common/gtk3-common-env.sh
# It does not set LIBPATH; see README.AIX.
# GTK finds its settings schemas (needed by the file chooser), icons and themes through XDG_DATA_DIRS.
XDG_DATA_DIRS=/opt/gtk3-common/share:/opt/freeware/share:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}
export XDG_DATA_DIRS
# There is no settings service on AIX. Without this GLib may look for one.
GSETTINGS_BACKEND=${GSETTINGS_BACKEND:-memory}
export GSETTINGS_BACKEND
# AIX has UTF-8 locales with upper case names (JA_JP.UTF-8), but the translations are in "ja".
if [ -z "${LANGUAGE:-}" ]; then
  gtk3_l=${LC_ALL:-${LC_MESSAGES:-${LANG:-C}}}
  case $gtk3_l in ??_??*)
    gtk3_a=`echo "$gtk3_l" | cut -c1-2`; gtk3_b=`echo "$gtk3_a" | tr ABCDEFGHIJKLMNOPQRSTUVWXYZ abcdefghijklmnopqrstuvwxyz`
    if [ "$gtk3_a" != "$gtk3_b" ]; then LANGUAGE=${gtk3_b}_`echo "$gtk3_l" | cut -c4-5`:$gtk3_b; export LANGUAGE; fi ;;
  esac
  unset gtk3_l gtk3_a gtk3_b
fi
