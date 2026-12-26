# malloc0.c

On AIX `malloc(0)` returns a null pointer. The C standard allows this, but much
software takes it for "out of memory". The same goes for `calloc`, `realloc` and
`posix_memalign`.

`malloc0.c` changes this for one program or library at a time. Compile it and add the
object to the link line of each program and shared library:

    clang -maix64 -O2 -fno-builtin -ffunction-sections -c malloc0.c -o malloc0.o

The names are hidden, so other modules in the same process are not affected, and the
pointers can be passed to the normal `free()`.

- Tested on AIX 7.3 TL4, 64-bit, with Clang 22. It relies on the `__linux_*` functions
  of the AIX libc.
- `realloc(p, 0)` also returns a pointer, which must be freed.
- GTK in this repository is built without it. It is here for programs that need it.
- MIT License. The notice is in the file: keep it when you copy the file.
