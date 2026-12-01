## Table of Contents
- [Introduction](#introduction)
- [API arguments](#api-arguments)
  - [Options argument](#options-argument)
  - [Try to follow the third party libraries API](try-to-follow-the-third-party-libraries-api)
- [Dependencies](#dependencies)
  - [Shutdown function](shutdown-function)
  - [atexit() handlers](#atexit-handlers)
  - [libssl](#libssl)
  - [libgomp](#libgomp)

# Introduction

This document provides guidance on things to do and what to avoid when writing a module for KDB-X.

They’re not hard and fast rules since every module is different, but should help in understanding the potential problems which should be taken into account.

# API arguments

## Options argument

Unless the API is trivial it is usually best to include an options dictionary in its arguments. Even if there are no options to start with, having this flexibility allows it to be extended in future (or its operation customised) as required without causing a breaking change or having to introduce a second API for the same operation.

As a generate rule of thumb, any mandatory inputs to an API should have their own argument but everything else should go in the options dictionary.

Do **not** use a separate API for configuring the module as a whole than per function. If the module is used by more than one component in the same q session then each component would have to change the configuration without affecting the other components. Typically, a pattern has to be established for doing this safely such as either:

- Always set the config before using an API
- If you want to change the config you must change it back immediately when finished

Neither pattern is pleasant (requiring multiple steps and over-use of config[]) but the main problem is getting every component to adhere to them. You may have no control over this if the reconfiguration is being done by a service or external component you don't control.

In any case, no matter how carefully you design the config mechanism (atomics read and write, taking a copy of the config at the start of each operation and using that throughout) you will still have problems if the config is being changed from inside a peach function. Making the config `thread_local` within the module rather than global just leads to a lot more problems which are difficult to resolve.

## Try to follow the third party libraries API
In particular, if the module is simply exposing functions provided by the library, try to follow its naming and structure.  This includes:

1. What functions it provides

1. Keeping the module function names consistent (as far as possible) with the library ones

1. What arguments each function takes and the return type

1. How these functions interact with one another

1. The overall hierarchy used by the library in terms of how the API is layered

Keeping the module consistent where possible is not only useful from a design perspective, it help with things like documentation and makes using with the module easier if you are already familiar with the library.

Even with no knowledge of the module, Google searches or Claude can provide useful information based on the library itself or other implementations.  In particular, a Python package which uses Cython to bind an underlying C/C++ library are usually pretty close mirrors so any documentation or information from the Python version becomes transferable.

Of course all this depends on the complexity of the library in question. Some libraries are massive in scale and complexity and it is simply not practical (or necessary) to try to replicate that in the module, particularly if only a small part of the functionality in the library needs to be exposed. In such cases, implementing the module functions as composites which leverage various functionality in the underlying library in simpler fashion is a better approach.

# Dependencies

You should bear in mind the notes below if writing a module which uses 3rd party dependencies.

## `Shutdown` function

Do not expose the dependencies `Shutdown` function

Quite often a library will have an `Init` function and corresponding `Shutdown` function, with the intention that these are called when your process starts up and shuts down. This helps with stuff like Valgrind since the `Shutdown` will clear up any resources created by the `Init`.

But using a library inside a q shared object is not the same as using it in a standalone application since the q process is not being shut down and other modules may be loaded.

A classic example is where the library depends on `libcurl`.  Its `Init` function will likely call `curl_global_init` and its `Shutdown` may well call `curl_global_cleanup`.  A number of modules depend of `libcurl` and whilst each of them calling `curl_global_init` is not a problem (it becomes a no-op after first use), if any library calls `curl_global_cleanup` then that would be a major issue.  It would take down `libcurl` for the whole process, breaking any other modules currently using it.

If it is absolutely necessary to expose the `Shutdown` function (say if it consumes a lot of resources) then check carefully what options are available for both the `Init` and `Shutdown` APIs and disable anything which could have side effects or could affect a dependency (e.g. avoid anything which could impact `libssl`, `libcurl`, `libgomp`, etc.)  But, be aware that for a lot of these libraries, once it is shutdown it cannot be restarted (or this is flaky at best) so the module may become inoperable for the remainder of the q session (cannot be unload or re-used).

## `atexit()` handlers

Be very careful with these handlers

Restrict there use to anything which the module has exclusive control over.

The order in which these are called at shutdown is undefined, it depends on the loading order of other modules and other factors. If one handler has significant side effects across the process as a whole (such as shutting down other dependencies) then this can cause pending handlers, which are run subsequently, to fail due to some corruption.

## libssl

Don’t statically link `libssl` (either directly or indirectly via a dependency such as `libcurl`)

When initialising `libssl`, it sets up various global state and registers an `atexit()` handler to clean up. That should be fine even if multiple libraries use `libssl` and initialise it. It will recognise this pattern and doesn’t register a second `atexit()` function. 

However, it’s a different story if there are multiple instance of `libssl` since each instance will be unaware of the others.  Usually this isn’t the case since the dynamic linker will only load `libssl.so` once, regardless of how many times `dlopen` is called on it so there can only be a single instance.

But if `libssl` is statically linked, that will be another instance (in addition to the dynamic one and any other static instances) and each acts independently. In particular registering an `atexit()` handler regardless of whether another `libssl` instance has already done so.

Then on shutdown, the first handler runs successfully, cleaning up the various OpenSSL global state. But this causes the subsequent handlers to likely fail when they try access this that same state.

If statically linking `libssl` is the only option, you must change how it is initialised and set `OPENSSL_INIT_NO_ATEXIT` so it doesn’t register an `atexit()` handler.  This includes any dependencies you use which are statically linked against `libssl` and are performing the initialisation (potentially requiring the dependency to be patched).

In fact this behaviour made `libssl` such a problem child that it no longer registers an `atexit()` handler as of OpenSSL v4. It simply doesn’t bother to clean itself up now and instead relies on the OS to do this as part of the standard procedure when tearing the process down.

## libgomp

Don’t statically link `libgomp` (either directly or indirectly)

`libgomp` is another problem child which suffers from exactly the same problem as `libssl` due to the behaviour of its `atexit()` handler.