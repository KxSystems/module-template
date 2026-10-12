# module-template Reference

This is a template repository for creating a new KDB-X module. Replace this document with a reference for your own module's API once you've built it out.

For the purpose of documenting this template, the coded examples provided here assume the module has been loaded into the root namespace:

```q
myModule:use`kx.myModule
```

But remember, under the kdb-x module framework this can be loaded into a project under any name desired.

## Module layout

```
myModule/
  init.q               / entry point loaded by `use`kx.myModule`
  clib.<platform>.so   / C library, built from clib/example.c
```

`init.q` should expose the public API of the module. Everything defined here becomes accessible as `myModule.<name>` once loaded.

The C library is built with `make` and placed next to `init.q` by `make install`. See [Installing from Source](install.md#installing-from-source). `init.q` loads it with ``use`.clib``.

## myFunction

```q
myModule.myFunction[]
```

A placeholder function provided by this template so that the module has something to load and test out of the box.

Returns:

- `1b` — always returns boolean true.

```q
q)myModule:use`kx.myModule
q)myModule.myFunction[]
1b
```

## myCFunction

```q
myModule.myCFunction[]
```

A placeholder function provided by this template to show a module calling into a C library. It calls `cfunc` in [`clib/example.c`](../clib/example.c), which is built into the module's shared library.

The C library must be built and installed alongside `init.q` for the module to load. See [Installing from Source](install.md#installing-from-source).

Returns:

- `1b` — always returns boolean true.

```q
q)myModule:use`kx.myModule
q)myModule.myCFunction[]
1b
```

## Writing your own reference

When you replace `myFunction` and `myCFunction` with your own module's API, document each public function here, including:

- Its full signature and argument types
- A description of what it does and any deviations from expected/standard behaviour
- Return type and value
- A worked example showing it loaded and called, as above

See the [install guide](install.md) for how the module is packaged and loaded.
