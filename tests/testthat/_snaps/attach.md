# the startup message lists the attached packages

    Code
      cli::cat_line(attached_lines(core))
    Output
      -- Attaching r-jupyter packages ------------------------------- jupyter 1.0.0 --
      v hera                  1.0.0     v jupyter.notifications 1.0.0
      v jupyter.htmlwidgets   1.0.0     v jupyter.statusbar     1.0.0

---

    Code
      cli::cat_line(attached_lines(core[-1]))
    Output
      -- Attaching r-jupyter packages ------------------------------- jupyter 1.0.0 --
      v jupyter.htmlwidgets   1.0.0     v jupyter.statusbar     1.0.0
      v jupyter.notifications 1.0.0     

# the startup message says what works in a notebook

    Code
      cli::cat_line(notebook_lines(notebook_state()))
    Output
      -- In this notebook ------------------------------------------------------------
      i The frontend hasn't said what it supports yet: see `jupyter::jupyter_sitrep()`.

---

    Code
      cli::cat_line(notebook_lines(notebook_state()))
    Output
      -- In this notebook ------------------------------------------------------------
      v Errors    v Notifications
      x Status bar: the extension jupyterlab-r-statusbar is missing.
      i See `jupyter::jupyter_sitrep()` to install what is missing.

---

    Code
      cli::cat_line(notebook_lines(notebook_state()))
    Output
      -- In this notebook ------------------------------------------------------------
      v Errors    v Notifications    v Status bar

