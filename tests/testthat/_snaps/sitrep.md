# jupyter_sitrep() outside a kernel

    Code
      status <- jupyter_sitrep()
    Output
      -- Kernel ----------------------------------------------------------------------
      x R is not running in the xeus-r kernel: features need xeus-r 1.0.0 or later.
      -- Packages --------------------------------------------------------------------
      v jupyter               1.0.0
      v hera                  1.0.0
      v jupyter.htmlwidgets   1.0.0
      v jupyter.notifications 1.0.0
      v jupyter.statusbar     1.0.0
      -- Features --------------------------------------------------------------------
      * Errors: in xeus-r
      * Notifications: jupyter.notifications 1.0.0
      * Status bar: jupyter.statusbar 1.0.0

# jupyter_sitrep() says what is missing, and how to install it

    Code
      jupyter_sitrep()
    Output
      -- Kernel ----------------------------------------------------------------------
      v R is running in the xeus-r kernel.
      i No frontend has said what it supports. JupyterLab does with the jupyterlab-frontend-capabilities extension, after the first cell that runs once it is connected.
      -- Packages --------------------------------------------------------------------
      v jupyter               1.0.0
      v hera                  1.0.0
      v jupyter.htmlwidgets   1.0.0
      v jupyter.notifications 1.0.0
      v jupyter.statusbar     1.0.0
      -- Features --------------------------------------------------------------------
      i Errors: in xeus-r, the frontend is not known yet.
      i Notifications: jupyter.notifications 1.0.0, the frontend is not known yet.
      i Status bar: jupyter.statusbar 1.0.0, the frontend is not known yet.

---

    Code
      jupyter_sitrep()
    Output
      -- Kernel ----------------------------------------------------------------------
      v R is running in the xeus-r kernel.
      v 1 frontend connection said what it supports.
      -- Packages --------------------------------------------------------------------
      v jupyter               1.0.0
      v hera                  1.0.0
      v jupyter.htmlwidgets   1.0.0
      v jupyter.notifications 1.0.0
      v jupyter.statusbar     1.0.0
      -- Features --------------------------------------------------------------------
      x Errors: the extension jupyterlab-r-errors is missing.
      v Notifications: jupyter.notifications 1.0.0
      x Status bar: jupyterlab-r-statusbar speaks protocol 2, and jupyter.statusbar protocol 1. Update jupyter.statusbar.
      -- To complete -----------------------------------------------------------------
      Where JupyterLab runs, then reload the page:
        pip install --upgrade jupyterlab-r-errors
      In R:
        pak::pak("r-jupyter/jupyter.statusbar")

---

    Code
      jupyter_sitrep()
    Output
      -- Kernel ----------------------------------------------------------------------
      v R is running in the xeus-r kernel.
      v 2 frontend connections said what they support.
      -- Packages --------------------------------------------------------------------
      v jupyter               1.0.0
      v hera                  1.0.0
      v jupyter.htmlwidgets   1.0.0
      v jupyter.notifications 1.0.0
      v jupyter.statusbar     1.0.0
      -- Features --------------------------------------------------------------------
      x Errors: the extension jupyterlab-r-errors is missing.
      v Notifications: jupyter.notifications 1.0.0
      x Status bar: jupyterlab-r-statusbar speaks protocol 2, and jupyter.statusbar protocol 1. Update jupyter.statusbar.
      -- To complete -----------------------------------------------------------------
      Where JupyterLab runs, then reload the page:
        pip install --upgrade jupyterlab-r-errors
      In R:
        pak::pak("r-jupyter/jupyter.statusbar")

# missing packages are installed with pak

    Code
      cli::cat_line(install_lines(status))
    Output
      -- To complete -----------------------------------------------------------------
      In R:
        pak::pak(c("not.installed", "r-jupyter/jupyter.statusbar"))

