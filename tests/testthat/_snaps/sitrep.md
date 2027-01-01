# jupyter_sitrep() outside a kernel

    Code
      print(status)
    Output
      -- Kernel ----------------------------------------------------------------------
      x R is not running in the xeus-r kernel: features need xeus-r 1.0.0 or later.
      -- Packages --------------------------------------------------------------------
      v jupyter               1.0.0
      v hera                  1.0.0
      v jupyter.display       1.0.0
      v jupyter.errors        1.0.0
      v jupyter.notifications 1.0.0
      v jupyter.statusbar     1.0.0
      -- Features --------------------------------------------------------------------
      * Errors: jupyter.errors 1.0.0
      * Notifications: jupyter.notifications 1.0.0
      * Rich display: jupyter.display 1.0.0
      * Status bar: jupyter.statusbar 1.0.0

# jupyter_sitrep() says what is missing, and how to install it

    Code
      jupyter_sitrep()
    Output
      -- Kernel ----------------------------------------------------------------------
      v R is running in the xeus-r kernel.
      i No frontend has said what it supports. JupyterLab does with an extension of r-jupyter, after the first cell that runs once it is connected.
      -- Packages --------------------------------------------------------------------
      v jupyter               1.0.0
      v hera                  1.0.0
      v jupyter.display       1.0.0
      v jupyter.errors        1.0.0
      v jupyter.notifications 1.0.0
      v jupyter.statusbar     1.0.0
      -- Features --------------------------------------------------------------------
      i Errors: jupyter.errors 1.0.0, the frontend is not known yet.
      i Notifications: jupyter.notifications 1.0.0, the frontend is not known yet.
      i Rich display: jupyter.display 1.0.0, the frontend is not known yet.
      i Status bar: jupyter.statusbar 1.0.0, the frontend is not known yet.

---

    Code
      jupyter_sitrep()
    Output
      -- Kernel ----------------------------------------------------------------------
      v R is running in the xeus-r kernel.
      v The frontend said what it supports.
      -- Frontends -------------------------------------------------------------------
      * r-jupyter.frontend-capabilities protocol 1
      * r-jupyter.notifications protocol 1
      * r-jupyter.statusbar protocol 2
      -- Packages --------------------------------------------------------------------
      v jupyter               1.0.0
      v hera                  1.0.0
      v jupyter.display       1.0.0
      v jupyter.errors        1.0.0
      v jupyter.notifications 1.0.0
      v jupyter.statusbar     1.0.0
      -- Features --------------------------------------------------------------------
      x Errors: the extension jupyterlab-r-errors is missing.
      v Notifications: jupyter.notifications 1.0.0 · protocol 1
      v Rich display: jupyter.display 1.0.0 · without its optional extension jupyterlab-r-display
      x Status bar: jupyterlab-r-statusbar speaks protocol 2, and jupyter.statusbar protocol 1. Update jupyter.statusbar.
      -- To complete -----------------------------------------------------------------
      Where JupyterLab runs, then reload the page:
        pixi add jupyterlab-r-errors
      or, with conda:
        conda install -c conda-forge jupyterlab-r-errors
      In R:
        pak::pak("r-jupyter/jupyter.statusbar")

---

    Code
      jupyter_sitrep()
    Output
      -- Kernel ----------------------------------------------------------------------
      v R is running in the xeus-r kernel.
      v The frontend said what it supports.
      -- Frontends -------------------------------------------------------------------
      * r-jupyter.frontend-capabilities protocol 1
      * r-jupyter.notifications protocol 1
      * r-jupyter.statusbar protocol 2
      -- Packages --------------------------------------------------------------------
      v jupyter               1.0.0
      v hera                  1.0.0
      v jupyter.display       1.0.0
      v jupyter.errors        1.0.0
      v jupyter.notifications 1.0.0
      v jupyter.statusbar     1.0.0
      -- Features --------------------------------------------------------------------
      x Errors: the extension jupyterlab-r-errors is missing.
      v Notifications: jupyter.notifications 1.0.0 · protocol 1
      v Rich display: jupyter.display 1.0.0 · without its optional extension jupyterlab-r-display
      x Status bar: jupyterlab-r-statusbar speaks protocol 2, and jupyter.statusbar protocol 1. Update jupyter.statusbar.
      -- To complete -----------------------------------------------------------------
      Where JupyterLab runs, then reload the page:
        pixi add jupyterlab-r-errors
      or, with conda:
        conda install -c conda-forge jupyterlab-r-errors
      In R:
        pak::pak("r-jupyter/jupyter.statusbar")

# missing packages are installed with pak

    Code
      cli::cat_line(install_text(install_commands(status)))
    Output
      -- To complete -----------------------------------------------------------------
      In R:
        pak::pak(c("not.installed", "r-jupyter/jupyter.statusbar"))

# in a notebook, the sitrep is HTML

    Code
      cat(bundle$data[["text/html"]])
    Output
      <div class="r-jupyter-report" style="font-family: var(--jp-ui-font-family, sans-serif); font-size: var(--jp-ui-font-size1, 13px); line-height: 1.6;"><div style="font-weight: 600; margin-top: 0.6em;">Kernel</div><div><span style="color: var(--jp-success-color1, #388e3c);">✔︎</span> R is running in the xeus-r kernel.</div><div><span style="color: var(--jp-success-color1, #388e3c);">✔︎</span> The frontend said what it supports.</div><div style="font-weight: 600; margin-top: 0.6em;">Frontends</div><div><span style="color: var(--jp-ui-font-color2, #757575);">•</span> <code style="white-space: nowrap;">r-jupyter.frontend-capabilities</code> protocol 1</div><div><span style="color: var(--jp-ui-font-color2, #757575);">•</span> <code style="white-space: nowrap;">r-jupyter.notifications</code> protocol 1</div><div><span style="color: var(--jp-ui-font-color2, #757575);">•</span> <code style="white-space: nowrap;">r-jupyter.statusbar</code> protocol 2</div><div style="font-weight: 600; margin-top: 0.6em;">Packages</div><div><span style="white-space: nowrap;"><code style="white-space: nowrap;">jupyter</code>&nbsp;1.0.0</span><span style="color: var(--jp-ui-font-color2, #757575);"> · </span><span style="white-space: nowrap;"><code style="white-space: nowrap;">hera</code>&nbsp;1.0.0</span><span style="color: var(--jp-ui-font-color2, #757575);"> · </span><span style="white-space: nowrap;"><code style="white-space: nowrap;">jupyter.display</code>&nbsp;1.0.0</span><span style="color: var(--jp-ui-font-color2, #757575);"> · </span><span style="white-space: nowrap;"><code style="white-space: nowrap;">jupyter.errors</code>&nbsp;1.0.0</span><span style="color: var(--jp-ui-font-color2, #757575);"> · </span><span style="white-space: nowrap;"><code style="white-space: nowrap;">jupyter.notifications</code>&nbsp;1.0.0</span><span style="color: var(--jp-ui-font-color2, #757575);"> · </span><span style="white-space: nowrap;"><code style="white-space: nowrap;">jupyter.statusbar</code>&nbsp;1.0.0</span></div><div style="font-weight: 600; margin-top: 0.6em;">Features</div><div><span style="color: var(--jp-error-color1, #d32f2f);">✖︎</span> Errors: the extension <code style="white-space: nowrap;">jupyterlab-r-errors</code> is missing.</div><div><span style="color: var(--jp-success-color1, #388e3c);">✔︎</span> Notifications: <code style="white-space: nowrap;">jupyter.notifications</code> 1.0.0 · protocol 1</div><div><span style="color: var(--jp-success-color1, #388e3c);">✔︎</span> Rich display: <code style="white-space: nowrap;">jupyter.display</code> 1.0.0 · without its optional extension <code style="white-space: nowrap;">jupyterlab-r-display</code></div><div><span style="color: var(--jp-error-color1, #d32f2f);">✖︎</span> Status bar: <code style="white-space: nowrap;">jupyterlab-r-statusbar</code> speaks protocol 2, and <code style="white-space: nowrap;">jupyter.statusbar</code> protocol 1. Update <code style="white-space: nowrap;">jupyter.statusbar</code>.</div><div style="font-weight: 600; margin-top: 0.6em;">To complete</div><div>Where JupyterLab runs, then reload the page:</div><pre style="margin: 0.2em 0 0.2em 1.4em; padding: 0.4em 0.6em; background: var(--jp-layout-color2, #eee); border-radius: 2px;">pixi add jupyterlab-r-errors</pre><div>or, with conda:</div><pre style="margin: 0.2em 0 0.2em 1.4em; padding: 0.4em 0.6em; background: var(--jp-layout-color2, #eee); border-radius: 2px;">conda install -c conda-forge jupyterlab-r-errors</pre><div>In R:</div><pre style="margin: 0.2em 0 0.2em 1.4em; padding: 0.4em 0.6em; background: var(--jp-layout-color2, #eee); border-radius: 2px;">pak::pak(&quot;r-jupyter/jupyter.statusbar&quot;)</pre></div>

