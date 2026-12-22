# AGENTS.md

Instructions for coding agents and contributors.

## What this is

The R package `jupyter`: it installs and attaches the r-jupyter packages,
as tidyverse does, and checks which features work in the current notebook.
Design: [r-jupyter/roadmap#15](https://github.com/r-jupyter/roadmap/issues/15).

- `R/packages.R`: the core packages, `jupyter_packages()`, attaching them.
- `R/setup.R`: `setup()`, which attaches the core packages and additional
  ones, turns their features on, and reports both.
- `R/features.R`: features, declared by packages in their DESCRIPTION
  (`Config/jupyter/*`).
- `R/status.R`: whether each feature works, from what the frontends
  announced.
- `R/sitrep.R`: `jupyter_sitrep()`, an object that shows as HTML in a
  notebook and as text in a console.
- `R/features-table.R`: `features()`, the table of what installed
  packages offer, with the checks of `R/status.R`.
- `R/conflicts.R`: `jupyter_conflicts()`.
- `R/zzz.R`: the startup message, of `library(jupyter)` and `setup()`, the
  same two ways.
- `R/settings.R`: the settings of JupyterLab's extensions, from R, and options
  that follow them (`settings_bind()`).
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
- `dev/logo/`: the script that draws `man/figures/logo.svg`, and the logos of
  the other r-jupyter packages.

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
  their DESCRIPTION. jupyter declares none itself.
- `library(jupyter)` reads only the core packages' DESCRIPTION files.
  Reading every installed package is for `setup()`, `features()` and
  `jupyter_sitrep()`.
- Additional packages are those that declare a feature and aren't core:
  jupyter names none of them. `setup()` finds them by the capability they
  declare, not by how their name is made. `setup()` attaches only those asked for, so
  that a notebook doesn't depend on what else is installed, and never
  installs any.
- `setup("foo")` turns foo on, and `setup(foo = setting)` turns it on with a
  setting. What that means is the package's: the function it names in
  `Config/jupyter/setup`. jupyter passes the setting on without looking at it.
- Settings belong to the extensions, which declare them in their schema, and to
  the user, who changes them in JupyterLab's Settings Editor: jupyter names no
  plugin and no option, and has no UI for them. The protocol is in the
  [PROTOCOL.md](https://github.com/r-jupyter/jupyterlab-frontend-capabilities/blob/main/PROTOCOL.md)
  of jupyterlab-frontend-capabilities.
- Settings go to options, never the other way: only `settings_set()` and
  `settings_reset()` change what the user saved. An option that the session set
  is left alone.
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
- `R (>= 4.6.0)` in DESCRIPTION and the oldest R in
  `.github/workflows/R-CMD-check.yaml` change together.

## The website

https://r-jupyter.github.io/jupyter/, built by pkgdown with the r-jupyter
template, [jupyter.pkgdown](https://github.com/r-jupyter/jupyter.pkgdown),
and published by the pkgdown workflow from main. `_pkgdown.yml` holds only
what is this package's own: its URL, reference sections and articles.
`vignettes/articles/errors.Rmd` documents the Errors feature, until
jupyter.errors has a site; its screenshots come from jupyterlab-r-errors'
`docs/images/`.
