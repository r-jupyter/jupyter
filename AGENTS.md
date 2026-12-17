# AGENTS.md

Instructions for coding agents and contributors.

## What this is

The R package `jupyter`: it installs and attaches the r-jupyter packages,
as tidyverse does, and checks which features work in the current notebook.
Design: [r-jupyter/roadmap#15](https://github.com/r-jupyter/roadmap/issues/15).

- `R/packages.R`: the core packages, `jupyter_packages()`, attaching them.
- `R/setup.R`: `setup()`, which attaches the core packages and additional
  ones, and reports both.
- `R/features.R`: features, declared by packages in their DESCRIPTION
  (`Config/jupyter/*`), and those jupyter declares itself.
- `R/status.R`: whether each feature works, from what the frontends
  announced.
- `R/sitrep.R`: `jupyter_sitrep()`, an object that shows as HTML in a
  notebook and as text in a console.
- `R/capabilities.R`: `jupyter_capabilities()`, the table of what installed
  packages offer, with the checks of `R/status.R`.
- `R/conflicts.R`: `jupyter_conflicts()`.
- `R/zzz.R`: the startup message, of `library(jupyter)` and `setup()`, the
  same two ways.
- `R/report.R`: messages written once, as lines of parts, and shown as text
  or HTML.
- `inst/peacock.svg`: the peacock of the startup message, r-jupyter's
  avatar (`avatar/avatar-rounded.svg` in r-jupyter/.github), with the
  whitespace between tags removed. Update it from there.
- `man/figures/`: the README's screenshots, of the startup message and of
  `jupyter_sitrep()` in JupyterLab, at twice the pixel density, with the
  notebook 960 pixels wide and neither cell active. Take them again in
  [r-jupyter/preview](https://github.com/r-jupyter/preview)'s environment
  when what they show changes.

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
- Packages declare their features, with the `Config/jupyter/*` fields of
  their DESCRIPTION. `builtin_features()` holds only the kernel's own
  features, which no R package provides: Errors.
- `library(jupyter)` reads only the core packages' DESCRIPTION files.
  Reading every installed package is for `setup()`, `jupyter_capabilities()` and
  `jupyter_sitrep()`.
- Additional packages are those that declare a feature and aren't core:
  jupyter names none of them. `setup()` finds them by the capability they
  declare, not by how their name is made. `setup()` attaches only those asked for, so
  that a notebook doesn't depend on what else is installed, and never
  installs any.
- Without a kernel, or before any frontend announced, nothing is reported
  missing: the kernel doesn't know.
- In a notebook, reports show as HTML, through hera's `mime_bundle()`
  methods, with a `text/plain` fallback: never as text on stderr, which
  notebooks show as an error. Text goes to stdout with `cli::cat_line()`,
  and its rules are at most 80 columns wide, as R doesn't know a notebook's
  width.
- The startup message is still signalled as a `packageStartupMessage`
  first, so that `suppressPackageStartupMessages()` and other handlers
  can muffle it. It is shown only if nothing did.
- R code is ASCII: write symbols as `\u` escapes.
- `R (>= 4.5.0)` in DESCRIPTION and the oldest R in
  `.github/workflows/R-CMD-check.yaml` change together.

## The website

https://r-jupyter.github.io/jupyter/, built by pkgdown with the r-jupyter
template, [jupyter.pkgdown](https://github.com/r-jupyter/jupyter.pkgdown),
and published by the pkgdown workflow from main. `_pkgdown.yml` holds only
what is this package's own: its URL, reference sections and articles.
`vignettes/articles/errors.Rmd` documents the Errors feature, which no R
package provides; its screenshots come from jupyterlab-r-errors'
`docs/images/`.
