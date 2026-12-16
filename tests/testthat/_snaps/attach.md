# the startup message lists the attached packages

    Code
      print(new_startup(core))
    Output
      -- Attaching r-jupyter packages ------------------------------- jupyter 1.0.0 --
      v hera                  1.0.0     v jupyter.statusbar     1.0.0
      v jupyter.notifications 1.0.0     

---

    Code
      print(new_startup(core[-1]))
    Output
      -- Attaching r-jupyter packages ------------------------------- jupyter 1.0.0 --
      v jupyter.notifications 1.0.0     v jupyter.statusbar     1.0.0

# the startup message says what works in a notebook

    Code
      print(new_startup(character()))
    Output
      -- In this notebook ------------------------------------------------------------
      i The frontend hasn't said what it supports yet: see jupyter_sitrep().

---

    Code
      print(new_startup(character()))
    Output
      -- In this notebook ------------------------------------------------------------
      v Errors    v Notifications
      x Status bar: the extension jupyterlab-r-statusbar is missing.
      i See jupyter_sitrep() to install what is missing.

---

    Code
      print(new_startup(character()))
    Output
      -- In this notebook ------------------------------------------------------------
      v Errors    v Notifications    v Status bar

# in a notebook, the startup message is HTML

    Code
      cat(bundle$data[["text/html"]])
    Output
      <div class="r-jupyter-report" style="font-family: var(--jp-ui-font-family, sans-serif); font-size: var(--jp-ui-font-size1, 13px); line-height: 1.6;"><div style="display: flex; gap: 0.9em; align-items: center;"><img src="data:image/svg+xml,peacock" alt="r-jupyter" width="83" height="83" style="width: 6.4em; height: 6.4em; flex: none;"><div><div><strong>r-jupyter</strong> <span style="color: var(--jp-ui-font-color2, #757575);">jupyter 1.0.0</span><span style="color: var(--jp-ui-font-color2, #757575);"> · attached </span><span style="white-space: nowrap;"><code style="white-space: nowrap;">hera</code>&nbsp;1.0.0</span><span style="color: var(--jp-ui-font-color2, #757575);">, </span><span style="white-space: nowrap;"><code style="white-space: nowrap;">jupyter.notifications</code>&nbsp;1.0.0</span><span style="color: var(--jp-ui-font-color2, #757575);">, </span><span style="white-space: nowrap;"><code style="white-space: nowrap;">jupyter.statusbar</code>&nbsp;1.0.0</span></div><div><span style="color: var(--jp-success-color1, #388e3c);">✔</span> Notifications</div><div><span style="color: var(--jp-error-color1, #d32f2f);">✖</span> Errors: the extension <code style="white-space: nowrap;">jupyterlab-r-errors</code> is missing.</div><div><span style="color: var(--jp-error-color1, #d32f2f);">✖</span> Status bar: the extension <code style="white-space: nowrap;">jupyterlab-r-statusbar</code> is missing.</div><div><span style="color: var(--jp-info-color1, #0288d1);">ℹ</span> See <code style="white-space: nowrap;">jupyter_sitrep()</code> to install what is missing.</div></div></div></div>

# outside a kernel, the startup message is text on stderr

    Code
      inform_startup(new_startup(core))
    Message
      -- Attaching r-jupyter packages ------------------------------- jupyter 1.0.0 --
      v hera                  1.0.0     v jupyter.statusbar     1.0.0
      v jupyter.notifications 1.0.0     

