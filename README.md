# module-template

A template repository for creating a new [KDB-X](https://code.kx.com/) module.

Use this repo as a starting point when building your own module: copy the layout, rename `myModule` to your module's name, replace `myFunction` with your own API, and update the documentation below to describe what your module does.

## Testing 

Included in this repository is a set of [github actions](.github/workflows/test.yml) used to test the module APIs.
We would encourage developers to have tests for their modules.

The github actions includes tests which can:

1. Test a module with vanilla KDB-X  
1. Test a module with KDB-X and [qmamba](https://github.com/KxSystems/qmamba/)

More information on the actions can be found [here](https://github.com/KxSystems/github-actions).

## API Documentation

:point_right: [`API reference`](docs/reference.md)

## Installation Documentation

:point_right: [`Install guide`](docs/install.md)

## Conda package

For information on how to build and host a conda package see [`Conda usage`](https://github.com/KxSystems/qmamba/wiki/Build). This includes building and installing on a conda channel on your machine.

## Notice

Copyright (c) 2026 KX Systems, Inc.

Licensed under the Apache License, Version 2.0.
