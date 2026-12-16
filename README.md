# jupyter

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
- [jupyter.notifications](https://github.com/r-jupyter/jupyter.notifications):
  notifications, with `notify()`;
- [jupyter.statusbar](https://github.com/r-jupyter/jupyter.statusbar): items
  in the status bar, with `status_item()`.

Two more join them once they implement their new designs:

- [jupyter.htmlwidgets](https://github.com/r-jupyter/jupyter.htmlwidgets):
  existing htmlwidgets, live and interactive
  ([r-jupyter/roadmap#14](https://github.com/r-jupyter/roadmap/issues/14));
- jupyter.widgets: Jupyter widgets, such as sliders, from R
  ([r-jupyter/roadmap#13](https://github.com/r-jupyter/roadmap/issues/13)).

## What works in this notebook

Each feature needs two pieces: an R package where the kernel runs, and an
extension where JupyterLab runs, often a different environment. A missing
extension fails quietly: a status item that never shows, for example.

The kernel knows what R has, and through
[jupyterlab-frontend-capabilities](https://github.com/r-jupyter/jupyterlab-frontend-capabilities),
what the frontend has. So `library(jupyter)` says what works in the notebook.
In a notebook, it shows as HTML; in a console, as text:

```
── Attaching r-jupyter packages ─────────────────────────── jupyter 0.1.0 ──
✔ hera                  1.0.0     ✔ jupyter.statusbar     0.1.0
✔ jupyter.notifications 0.1.0
── In this notebook ─────────────────────────────────────────────────────────
✔ Errors    ✔ Notifications
✖ Status bar: the extension jupyterlab-r-statusbar is missing.
ℹ See `jupyter::jupyter_sitrep()` to install what is missing.
```

and `jupyter_sitrep()` says how to install what is missing:

```
── Features ─────────────────────────────────────────────────────────────────
✔ Errors: in xeus-r
✔ Notifications: jupyter.notifications 0.1.0
✖ Status bar: the extension jupyterlab-r-statusbar is missing.
── To complete ──────────────────────────────────────────────────────────────
Where JupyterLab runs, then reload the page:
  pip install --upgrade jupyterlab-r-statusbar
```

It returns a data frame, which prints as this report, for scripts and
tests.

## Features of other packages

Any package can declare the feature it provides, in its DESCRIPTION, and
`jupyter_sitrep()` checks it when it is installed:

```
Config/jupyter/feature: Status bar
Config/jupyter/capability: r-jupyter.statusbar
Config/jupyter/protocols: 1
Config/jupyter/extension: jupyterlab-r-statusbar
```

The capability is the name the extension announces through
jupyterlab-frontend-capabilities, with the versions of its protocol.

## Installation

```r
pak::pak("r-jupyter/jupyter")
```

and, where JupyterLab runs, the extensions, with
[jupyterlab-r](https://github.com/r-jupyter/jupyterlab-r):

```sh
pip install jupyterlab-r
```

None of them is released yet: they need the xeus-r kernel 1.0.0 or later. To
try them from their main branches, see
[r-jupyter/preview](https://github.com/r-jupyter/preview).

The design is in
[r-jupyter/roadmap#15](https://github.com/r-jupyter/roadmap/issues/15).
