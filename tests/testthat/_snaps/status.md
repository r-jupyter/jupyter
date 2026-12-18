# an optional extension that doesn't work leaves the feature working

    Code
      cli::cat_line(text_line(extension_lines(table)[[1]]))
    Output
      i jupyterlab-r-display needs a newer jupyter.display
    Code
      cli::cat_line(text_line(feature_lines(status, 1L)[[1]]))
    Output
      i Rich display: jupyterlab-r-display speaks protocol 2, and jupyter.display protocol 1. Update jupyter.display.

# an optional extension is mentioned, never as an error

    Code
      print(sitrep)
    Output
      -- Kernel ----------------------------------------------------------------------
      v R is running in the xeus-r kernel.
      v 1 frontend connection said what it supports.
      -- Frontends -------------------------------------------------------------------
      * r-jupyter.errors protocol 1
      * r-jupyter.frontend-capabilities protocol 1
      * r-jupyter.notifications protocol 1
      * r-jupyter.statusbar protocol 1
      -- Packages --------------------------------------------------------------------
      v jupyter               1.0.0
      v hera                  1.0.0
      v jupyter.display       1.0.0
      v jupyter.errors        1.0.0
      v jupyter.notifications 1.0.0
      v jupyter.statusbar     1.0.0
      -- Features --------------------------------------------------------------------
      v Errors: jupyter.errors 1.0.0 · protocol 1
      v Notifications: jupyter.notifications 1.0.0 · protocol 1
      v Rich display: jupyter.display 1.0.0 · without its optional extension jupyterlab-r-display
      v Status bar: jupyter.statusbar 1.0.0 · protocol 1
      v Rich display: jupyter.display 1.0.0 · without its optional extension jupyterlab-r-display

---

    Code
      print(features())
    Output
      -- Core features ---------------------------------------------------------------
      display        Rich display   jupyter.display 1.0.0        * jupyterlab-r-display, optional, not installed
      display        Rich display   jupyter.display 1.0.0        * jupyterlab-r-display, optional, not installed
      errors         Errors         jupyter.errors 1.0.0         v jupyterlab-r-errors
      notifications  Notifications  jupyter.notifications 1.0.0  v jupyterlab-r-notifications
      statusbar      Status bar     jupyter.statusbar 1.0.0      v jupyterlab-r-statusbar

