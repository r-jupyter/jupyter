# features() lists what packages offer, core first

    Code
      print(x)
    Output
      -- Core features ---------------------------------------------------------------
      display        Rich display   jupyter.display 1.0.0        * jupyterlab-r-display, not checked
      errors         Errors         jupyter.errors 1.0.0         * jupyterlab-r-errors, not checked
      notifications  Notifications  jupyter.notifications 1.0.0  * jupyterlab-r-notifications, not checked
      statusbar      Status bar     jupyter.statusbar 1.0.0      * jupyterlab-r-statusbar, not checked
      -- Additional features ---------------------------------------------------------
      conflicted     Conflicts      jupyter.conflicted 1.0.0     * jupyterlab-r-conflicted, not checked
      i Attach Conflicts with jupyter::setup("conflicted").

# it checks the extensions

    Code
      print(all_features())
    Output
      -- Core features ---------------------------------------------------------------
      display        Rich display   jupyter.display 1.0.0        i jupyterlab-r-display, not known yet
      errors         Errors         jupyter.errors 1.0.0         i jupyterlab-r-errors, not known yet
      notifications  Notifications  jupyter.notifications 1.0.0  i jupyterlab-r-notifications, not known yet
      statusbar      Status bar     jupyter.statusbar 1.0.0      i jupyterlab-r-statusbar, not known yet
      -- Additional features ---------------------------------------------------------
      conflicted     Conflicts      jupyter.conflicted 1.0.0     i jupyterlab-r-conflicted, not known yet
      i Attach Conflicts with jupyter::setup("conflicted").

---

    Code
      print(x)
    Output
      -- Core features ---------------------------------------------------------------
      display        Rich display   jupyter.display 1.0.0        * jupyterlab-r-display, optional, not installed
      errors         Errors         jupyter.errors 1.0.0         v jupyterlab-r-errors
      notifications  Notifications  jupyter.notifications 1.0.0  x jupyterlab-r-notifications needs a newer jupyter.notifications
      statusbar      Status bar     jupyter.statusbar 1.0.0      x jupyterlab-r-statusbar is missing
      -- Additional features ---------------------------------------------------------
      conflicted     Conflicts      jupyter.conflicted 1.0.0     v jupyterlab-r-conflicted
      i Attach Conflicts with jupyter::setup("conflicted").
      i See jupyter_sitrep() to install what is missing.

---

    Code
      cat(features_html(x))
    Output
      <div class="r-jupyter-report" style="font-family: var(--jp-ui-font-family, sans-serif); font-size: var(--jp-ui-font-size1, 13px); line-height: 1.6;"><table style="margin: 0;"><tr><th style="text-align: left;">Core</th><th style="text-align: left;">Feature</th><th style="text-align: left;">Package</th><th style="text-align: left;">Extension</th></tr><tr><td style="text-align: left;"><code>display</code></td><td style="text-align: left;">Rich display</td><td style="text-align: left;"><span style="white-space: nowrap;"><code style="white-space: nowrap;">jupyter.display</code>&nbsp;1.0.0</span></td><td style="text-align: left;"><span style="color: var(--jp-ui-font-color2, #757575);">•</span> <code style="white-space: nowrap;">jupyterlab-r-display</code>, optional, not installed</td></tr><tr><td style="text-align: left;"><code>errors</code></td><td style="text-align: left;">Errors</td><td style="text-align: left;"><span style="white-space: nowrap;"><code style="white-space: nowrap;">jupyter.errors</code>&nbsp;1.0.0</span></td><td style="text-align: left;"><span style="color: var(--jp-success-color1, #388e3c);">✔︎</span> <code style="white-space: nowrap;">jupyterlab-r-errors</code></td></tr><tr><td style="text-align: left;"><code>notifications</code></td><td style="text-align: left;">Notifications</td><td style="text-align: left;"><span style="white-space: nowrap;"><code style="white-space: nowrap;">jupyter.notifications</code>&nbsp;1.0.0</span></td><td style="text-align: left;"><span style="color: var(--jp-error-color1, #d32f2f);">✖︎</span> <code style="white-space: nowrap;">jupyterlab-r-notifications</code> needs a newer <code style="white-space: nowrap;">jupyter.notifications</code></td></tr><tr><td style="text-align: left;"><code>statusbar</code></td><td style="text-align: left;">Status bar</td><td style="text-align: left;"><span style="white-space: nowrap;"><code style="white-space: nowrap;">jupyter.statusbar</code>&nbsp;1.0.0</span></td><td style="text-align: left;"><span style="color: var(--jp-error-color1, #d32f2f);">✖︎</span> <code style="white-space: nowrap;">jupyterlab-r-statusbar</code> is missing</td></tr><tr><th style="text-align: left;">Additional</th><th style="text-align: left;"></th><th style="text-align: left;"></th><th style="text-align: left;"></th></tr><tr><td style="text-align: left;"><code>conflicted</code></td><td style="text-align: left;">Conflicts</td><td style="text-align: left;"><span style="white-space: nowrap;"><code style="white-space: nowrap;">jupyter.conflicted</code>&nbsp;1.0.0</span></td><td style="text-align: left;"><span style="color: var(--jp-success-color1, #388e3c);">✔︎</span> <code style="white-space: nowrap;">jupyterlab-r-conflicted</code></td></tr></table><div><span style="color: var(--jp-info-color1, #0288d1);">ℹ︎</span> Attach Conflicts with <code style="white-space: nowrap;">jupyter::setup(&quot;conflicted&quot;)</code>.</div><div><span style="color: var(--jp-info-color1, #0288d1);">ℹ︎</span> See <code style="white-space: nowrap;">jupyter_sitrep()</code> to install what is missing.</div></div>

