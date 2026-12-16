# AGENTS.md

Instructions for coding agents and contributors.

## What this is

The R package `jupyter`: it installs and attaches the r-jupyter packages,
as tidyverse does, and checks which features work in the current notebook.
Design: [r-jupyter/roadmap#15](https://github.com/r-jupyter/roadmap/issues/15).

- `R/packages.R`: the core packages, `jupyter_packages()`, attaching them.
- `R/features.R`: features, declared by packages in their DESCRIPTION
  (`Config/jupyter/*`), and those jupyter declares itself.
- `R/status.R`: whether each feature works, from what the frontends
  announced.
- `R/sitrep.R`: `jupyter_sitrep()`.
- `R/conflicts.R`: `jupyter_conflicts()`.
- `R/zzz.R`: the startup message.

## Build and check

```r
devtools::document()
devtools::test()
devtools::check()
```

Format with [Air](https://posit-dev.github.io/air/) (`air format .`); CI
checks it.

## Invariants

- The package uses the kernel only through
  [hera](https://github.com/r-jupyter/hera)'s exported functions. Tests use
  `hera::local_mock_kernel()`, whose `$frontend_announce()` plays the
  frontend.
- Features work by protocol, not by version: a feature works when a
  frontend announces a version of its protocol that R speaks. Versions are
  shown, never compared.
- Packages declare their features. `builtin_features()` holds only the
  kernel's own features, and those of core packages that don't declare
  theirs yet: remove an entry once its package declares it.
- `library(jupyter)` reads only the core packages' DESCRIPTION files.
  Reading every installed package is for `jupyter_sitrep()`.
- Without a kernel, or before any frontend announced, nothing is reported
  missing: the kernel doesn't know.
- Output goes to stdout with `cli::cat_line()`, not through conditions, so
  that it isn't shown as an error stream in notebooks. Only the startup
  message is a message.
- `R (>= 4.5.0)` in DESCRIPTION and the oldest R in
  `.github/workflows/R-CMD-check.yaml` change together.
