# jupyter <img src="man/figures/logo.png" align="right" height="139" alt="" />

<!-- badges: start -->
[![R-CMD-check](https://github.com/r-jupyter/jupyter/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/r-jupyter/jupyter/actions/workflows/R-CMD-check.yaml)
<!-- badges: end -->

The r-jupyter packages, which extend R in the
[xeus-r](https://github.com/jupyter-xeus/xeus-r) Jupyter kernel, in one
package, as [tidyverse](https://tidyverse.tidyverse.org) does for its own:

```r
library(jupyter)
```

attaches:

- [hera](https://github.com/r-jupyter/hera), through which R packages talk
  to the kernel: `display()`, `clear_output()`, comms;
- [jupyter.display](https://github.com/r-jupyter/jupyter.display): rich
  representations of everyday values, such as data frames as tables;
- [jupyter.errors](https://github.com/r-jupyter/jupyter.errors): the last
  error again, with `last_error()`, and errors that code catches, with
  `show_error()`;
- [jupyter.notifications](https://github.com/r-jupyter/jupyter.notifications):
  notifications, with `notify()`;
- [jupyter.statusbar](https://github.com/r-jupyter/jupyter.statusbar): items
  in the status bar, with `status_item()`.

Its core features, and their extensions:

| Feature | Where R has it | JupyterLab extension |
| --- | --- | --- |
| [Errors as panels](https://paon.science/jupyter.errors/articles/errors.html), with their causes and backtrace | the kernel, and jupyter.errors | [jupyterlab-r-errors](https://github.com/r-jupyter/jupyterlab-r-errors) |
| Notifications | jupyter.notifications | [jupyterlab-r-notifications](https://github.com/r-jupyter/jupyterlab-r-notifications) |
| Items in the status bar | jupyter.statusbar | [jupyterlab-r-statusbar](https://github.com/r-jupyter/jupyterlab-r-statusbar) |

Tables and HTML need no extension: JupyterLab renders them as they are.
jupyter.display shows data frames as tables while it is attached, as
`library(jupyter)` does.

More join them once they implement their designs:

- [jupyter.htmlwidgets](https://github.com/r-jupyter/jupyter.htmlwidgets):
  existing htmlwidgets, live and interactive
  ([r-jupyter/roadmap#14](https://github.com/r-jupyter/roadmap/issues/14));
- jupyter.widgets: Jupyter widgets, such as sliders, from R
  ([r-jupyter/roadmap#13](https://github.com/r-jupyter/roadmap/issues/13));
- [jupyter.run](https://github.com/r-jupyter/jupyter.run): clickable code in
  outputs, such as `jupyter_sitrep()` in the startup message
  ([r-jupyter/roadmap#16](https://github.com/r-jupyter/roadmap/issues/16)).

## Additional packages

Any installed package can offer a feature of its own. `setup()` attaches the
core packages, as `library(jupyter)` does, and those you ask for:

```r
jupyter::setup("conflicted")
```

turns conflicts on: it attaches
[jupyter.conflicted](https://github.com/r-jupyter/jupyter.conflicted)
too, and says which features are core and which are additional:

![jupyter::setup("conflicted") in JupyterLab: errors, notifications, rich display and the status bar as core features, and conflicts as an additional one](man/figures/setup.png)

A feature can take a setting, by name:

```r
jupyter::setup("conflicted", progress = "notifications")
```

shows the progress of R code as a notification, with
[jupyter.progress](https://github.com/r-jupyter/jupyter.progress), rather than
on the cell, as `jupyter::setup("progress")` does.

Features and their settings can also come from a list, with `!!!`:

```r
features <- list("conflicted", progress = "notifications")
jupyter::setup(!!!features)
```

`jupyter::setup()` attaches the core packages only, and lists what other
installed packages offer. `jupyter::setup(all = TRUE)` turns them all on.
`jupyter::setup(quiet = TRUE)` attaches packages without the report.

`jupyter::features()` lists what `setup()` can attach: the features that
installed packages offer, and whether the extension of each works in the
notebook:

![jupyter::features() in JupyterLab: a table of core and additional features, with their packages and extensions](man/figures/features.png)

## What works in this notebook

Each feature needs two pieces: an R package where the kernel runs, and an
extension where JupyterLab runs, often a different environment. A missing
extension fails quietly: a status item that never shows, for example.

The kernel knows what R has, and the extensions tell it what the frontend
has. So `library(jupyter)` says what works in the notebook:

![library(jupyter) in JupyterLab: the peacock of r-jupyter, and errors, notifications, rich display and the status bar working](man/figures/startup.png)

and `jupyter_sitrep()` details each feature, and says how to install what
is missing, here nothing:

![jupyter_sitrep() in JupyterLab: the kernel, the capabilities the frontend announced with their protocols, the packages, and each feature working](man/figures/sitrep.png)

Both show as HTML in notebooks, and as text in a console. `jupyter_sitrep()`
returns a data frame, which prints as this report, for scripts and tests.

To attach the packages without the message, set the `jupyter.quiet` option,
in your `.Rprofile` for example, as `tidyverse.quiet` does:

```r
options(jupyter.quiet = TRUE)
```

`suppressPackageStartupMessages(library(jupyter))` silences it once.

## Settings

Extensions have settings, in JupyterLab's Settings Editor, which are kept
between sessions. A package can let one drive an R option, here where
[jupyter.progress](https://github.com/r-jupyter/jupyter.progress) shows
progress:

```r
jupyter::settings_bind(
  "@r-jupyter/jupyterlab-progress:plugin",
  "display",
  option = "jupyter.progress.display"
)
```

The option has the setting's value from the first cell, and changes with it in
the notebooks that are running. A notebook can choose otherwise, for itself:
`options()` never changes the settings, and what it sets comes first.

```r
options(jupyter.progress.display = "statusbar")
```

To change the setting itself, for every notebook, use the Settings Editor, or
say so from R:

```r
settings_set("@r-jupyter/jupyterlab-progress:plugin", "display", "statusbar")
settings_reset("@r-jupyter/jupyterlab-progress:plugin", "display")
```

`settings_get()` reads a setting, and `settings_observe()` calls a function when
one changes. This works for the extensions that share their settings, with one
line in the schema that declares them:

```json
"r-jupyter.settings": true
```

jupyterlab-r-progress shares them, for every extension that says so. The
protocol is in [PROTOCOL.md](https://github.com/r-jupyter/jupyter/blob/main/PROTOCOL.md).

## Features of other packages

Any package can declare the feature it provides, in its DESCRIPTION. When it
is installed, `jupyter_sitrep()` checks it, and `setup()` can attach it:

```
Config/jupyter/feature: Status bar
Config/jupyter/capability: r-jupyter.statusbar
Config/jupyter/protocols: 1
Config/jupyter/extension: jupyterlab-r-statusbar
```

The capability is the name the extension announces, with the versions of its
protocol, by the
[frontend capabilities protocol](https://github.com/r-jupyter/hera/blob/main/PROTOCOL.md).

A feature that works without its extension, which only adds to it, declares
the extension as optional:

```
Config/jupyter/extension-required: false
```

Without the extension, `jupyter_sitrep()` and `library(jupyter)` then report
the feature as working, and mention the extension, not as missing.

A feature that needs more than attaching its package names the exported
function that turns it on:

```
Config/jupyter/setup: use_progress
```

`setup("progress")` calls it without arguments, and
`setup(progress = "notifications")` with the setting as its first argument.
`library()` never calls it.

## Installation

```r
pak::pak("r-jupyter/jupyter")
```

It needs the xeus-r kernel 1.0.0 or later. The kernel, JupyterLab and the
extensions are on conda-forge. With [Pixi](https://pixi.sh), in a project that
uses conda-forge:

```bash
pixi add xeus-r jupyterlab jupyterlab-r-errors jupyterlab-r-notifications jupyterlab-r-statusbar jupyterlab-r-display
```

or with conda:

```bash
conda install -c conda-forge xeus-r jupyterlab jupyterlab-r-errors jupyterlab-r-notifications jupyterlab-r-statusbar jupyterlab-r-display
```

The last extension is optional: it adds a panel for the options of
jupyter.display. To try all this from the main branches, see
[r-jupyter/preview](https://github.com/r-jupyter/preview).

The design is in
[r-jupyter/roadmap#15](https://github.com/r-jupyter/roadmap/issues/15).
