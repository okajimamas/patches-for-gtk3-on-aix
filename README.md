# Patches for GTK 3 on AIX

Patches, rpm spec files and build scripts for GTK 3.24.43 and the libraries it
needs on 64-bit IBM AIX 7.3 (`powerpc64-ibm-aix`): cairo, Pango, pixman, ATK,
AT-SPI, libepoxy and the X.Org client libraries. They go into a folder of their
own, `/opt/gtk3-common`, so the libraries of AIX and of the AIX Toolbox stay as
they are.

This is part of a personal project to port modern software to AIX, using AI. The full list is at [porting-to-aix-with-ai](https://github.com/okajimamas/porting-to-aix-with-ai).

There is also a small package for the Noto Sans CJK JP fonts, and a workaround for `malloc(0)` on AIX.

This repository has no binaries: you download the sources and build them yourself.
It is an independent project, not affiliated with, endorsed by or supported by the
GNOME Foundation, X.Org, IBM or any other project named here. GTK is a trademark of
the GNOME Foundation, AIX of IBM. The names are used only to say what the patches
are for.

## Why this exists

I like AIX, and it made me sad that there is not a single supported web browser for it. So I decided to see modern software running on AIX, using AI.

This is an experimental project, not a polished or production-ready port, and it has only been tested lightly. If you use AIX, I hope it saves you some time.

## Credits

The libraries are the work of the GTK, GNOME, cairo, Pango, pixman, libepoxy and
X.Org developers. The icons come from the Tango Desktop Project and
freedesktop.org, the fonts from Adobe and Google, and the many packages this
builds on from the maintainers of the IBM AIX Toolbox. We thank them all.

Only the differences needed for AIX are here. If something breaks with these
patches, it is our fault, not theirs: please report it here and not to them.

No patch in this repository was taken from someone else.

## How this was made

The patches, spec files, scripts and documents were written by Claude Code,
Anthropic's AI coding tool. okajimamas directed the work.

## What is here

| Path | Contents |
|---|---|
| [BUILDING.md](BUILDING.md) | how to build and install the packages |
| `fetch-sources.sh` | downloads the original sources and checks them |
| `gtk3/` | spec file, patches and scripts for `gtk3-common-unofficial` |
| [gtk3/SOURCES/README.AIX](gtk3/SOURCES/README.AIX) | how a program uses the libraries: **read this before linking anything** |
| `font/` | spec file for `noto-sans-cjk-jp-fonts-unofficial` |
| [malloc0/](malloc0/README.md) | a small object file that makes `malloc(0)` return a pointer |

### The patches

All are in `gtk3/SOURCES`. `build-parts.sh` applies each one to the part in its name.

| Patch | Why |
|---|---|
| `gtk+-3.24.43-aix.patch` | An AIX header defines `func_data` as a macro, which breaks the GTK headers. The AIX linker does not export symbols from archives, so the X11 backend is linked from its objects. |
| `libepoxy-1.5.10-aix.patch` | AIX has neither `err.h` nor `RTLD_NOLOAD`. |
| `*-aix-short-names.patch` (8 files) | A program on AIX is bound to a member of an archive, for example `libcairo.a(libcairo.so.2.11804.4)`. With only the interface version in that name, programs keep working after an update. |

## What was tested

On AIX 7300-04-02 on POWER11, both packages were built from start to end with the files
of this repository. Test programs show windows, text, icons and the file chooser.

Not included: Wayland, printing other than to a file, libpangoxft, introspection and
documentation. SVG icons need an SVG loader for gdk-pixbuf.

## Licence

- Our own files (spec files, scripts, configuration files, `malloc0.c` and the
  documents) are under the [MIT License](LICENSE).
- Each patch is under the licence of the project it changes: GTK, Pango and ATK
  LGPL 2.0 or later, AT-SPI LGPL 2.1 or later, cairo LGPL 2.1 or MPL 1.1, pixman and
  libepoxy MIT. The texts are in [licences/](licences).
- The sources you download keep their own licences. The built packages contain the
  licence texts in `/opt/gtk3-common/share/licenses`. If you pass built packages on,
  you must also follow the licences of the parts; for the LGPL ones that includes
  offering their source.
