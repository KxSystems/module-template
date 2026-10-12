# module-template kdb-x installation

[`myModule`](../myModule) is written as a module, under KDB-X's module framework. Though modules can be loaded from anywhere if added to your `$QPATH`, we recommend installing under a `kx` folder within your `$QPATH`. This is to avoid name clashes with other user defined modules, as well as providing a name for other KX modules to cross reference each other.

## Install module with qmamba

qmamba is a package manager for kdb-x. It is currently available in a private preview capacity. You are welcome to try it and provide feedback.
Follow the install instructions for [qmamba](https://github.com/KxSystems/qmamba/blob/main/README.md#installation).

```q
qmamba:use`kx.qmamba
qmamba.create "myenv"
qmamba.activate "myenv"
qmamba.install `SPECS`CHANNEL!(enlist "q-kx-module-template";enlist"kx")
myModule:use`kx.myModule
```

## Installing a Release

It is recommended that a user install this module through a release.

Download a release and then unzip to your module directory. The following example assumes the default install location for KDB-X.

```
unzip module-template-l64.zip -d ~/.kx/mod
```

## Installing from Source

```bash
git clone <this-repository-url>
cd module-template
```

### Build the C library

The module includes a small C library, [`clib/example.c`](../clib/example.c), which `myCFunction` calls into. You must build it before the module can load. You need `make` and a C compiler (`cc` by default).

```bash
make
```

This compiles the library into the `clib` folder. The file name depends on your platform:

| Platform | Library |
| --- | --- |
| Linux x86-64 | `clib.li64.so` |
| Linux ARM64 | `clib.la64.so` |
| macOS x86-64 | `clib.mi64.so` |
| macOS ARM64 | `clib.ma64.so` |
| Windows x86-64 | `clib.wi64.dll` |

To use a different compiler, set `CC`, for example `make CC=clang`.

On Windows, build with a MinGW toolchain. The Makefile uses `nm` and `dlltool` from that toolchain to generate `q.def` and an import library, `libq.a`, from the bundled `q.lib`, and links against that. It does not link `q.lib` directly: older MinGW linkers (binutils 2.34) turn it into a DLL with an empty `q.exe` import table, and q exits with a fatal error on the first call into its API.

On x86-64 Linux, the Makefile also passes `-static-libgcc` and force-includes [`force_link_glibc_2.17.h`](../force_link_glibc_2.17.h). The header pins glibc symbols to their version 2.17 (or older) definitions, so the library loads on systems with an older glibc, such as RHEL 7. A symbol that glibc added after 2.17 fails to link.

### Install the module

Run `make install` to build the library (if you haven't already) and stage the module in `out/kx/myModule`, with the library next to `init.q`.

```bash
make install
```

Then copy the staged folder into your module directory, under `kx`. The following example assumes the default install location for KDB-X.

```bash
mkdir -p ~/.kx/mod/kx
cp -r out/kx/myModule ~/.kx/mod/kx/
```

To remove the built libraries and the `out` folder, run `make clean`.

## Next Steps

Now you can import the module.

If you are using qmamba, you'll first need to activate the environment you installed the module in

```q
qmamba:use`kx.qmamba
qmamba.activate "myenv"
```

Load the module

```q
q)myModule:use`kx.myModule
q)myModule.myFunction[]
1b
```

You're ready to check out the [reference](reference.md) to get started, or [run the tests](#running-the-tests) to check your install.

## Running the tests

[`test.q`](../test.q) loads the module with `use` and asserts that `myFunction` and `myCFunction` both succeed. It relies on the `kx.test` unit-testing module, so install that first.

If you are using qmamba, install it into your active environment:

```q
qmamba:use`kx.qmamba
qmamba.activate "myenv"
qmamba.install `SPECS`CHANNEL!(enlist "q-kx-unit-test";enlist"kx")
```

The tests exercise the C library, so build and install the module first, as described in [Installing from Source](#installing-from-source). Then run `test.q` from the folder that contains it:

```bash
q test.q
```

To test your working copy without copying it into your module directory, put the staged `out` folder on `QPATH`:

```bash
make install
QPATH="$PWD/out:$HOME/.kx/mod" q test.q
```

Setting `QPATH` replaces the default module search path, and q searches it in order. List `out` first so the tests load your build, and list the directory where `kx.test` is installed (here, the default module directory) so q can still find it.

When every assertion passes, the report shows a `status` of `pass` for each one and q exits with code 0. If any assertion fails, q prints the failing rows and exits with code 1.

To also write a JUnit XML report, for example for a CI system, pass `-junitPath`:

```bash
q test.q -junitPath report.xml
```

If the tests fail with `notfound: .clib`, the C library hasn't been built or isn't next to `init.q` in the installed module. Run `make install` again and check that the library file is in the module folder.

## Adapting this template for your own module

1. Rename the `myModule` directory to your module's name, and update `init.q` with your own functions.
2. Update `recipe/recipe.yaml` with your module's package name and version.
3. Update `test.q` to exercise your module's functions.
4. Replace the placeholder content in this guide and in [`reference.md`](reference.md) with documentation for your own module.
