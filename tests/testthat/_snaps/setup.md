# setup() says what it doesn't find, and attaches nothing

    Code
      setup("nope")
    Condition
      Error in `setup()`:
      ! Can't find a package with a Jupyter feature for "nope".
      i Available: "conflicted". See `jupyter::features()`.
      i Install r-jupyter packages with `pak::pak("r-jupyter/jupyter.nope")`.
      i Attach packages without a Jupyter feature with `library()`.
    Code
      setup(c("conflicted", "nope", "jupyter.other"))
    Condition
      Error in `setup()`:
      ! Can't find packages with a Jupyter feature for "nope" and "jupyter.other".
      i Available: "conflicted". See `jupyter::features()`.
      i Install r-jupyter packages with `pak::pak(c("r-jupyter/jupyter.nope", "r-jupyter/jupyter.other"))`.
      i Attach packages without a Jupyter feature with `library()`.
    Code
      setup(1)
    Condition
      Error in `setup()`:
      ! Unnamed arguments must be names of features, as strings.
      i Give a feature a setting by name: `setup(feature = setting)`.
    Code
      setup(NA_character_)
    Condition
      Error in `setup()`:
      ! Unnamed arguments must be names of features, as strings.
      i Give a feature a setting by name: `setup(feature = setting)`.
    Code
      setup(all = NA)
    Condition
      Error in `setup()`:
      ! `all` must be `TRUE` or `FALSE`.
    Code
      setup(quiet = "yes")
    Condition
      Error in `setup()`:
      ! `quiet` must be `TRUE` or `FALSE`.

# the report tells core and additional packages apart

    Code
      print(startup)
    Output
      -- Attaching core r-jupyter packages -------------------------- jupyter 1.0.0 --
      v hera                  1.0.0     v jupyter.notifications 1.0.0
      v jupyter.display       1.0.0     v jupyter.statusbar     1.0.0
      v jupyter.errors        1.0.0     
      -- Attaching additional packages -----------------------------------------------
      v jupyter.conflicted 1.0.0
      -- In this notebook ------------------------------------------------------------
      Core:       v Errors    v Notifications    v Rich display    v Status bar
      Additional: v Conflicts

---

    Code
      cat(html)
    Output
      <div class="r-jupyter-report" style="font-family: var(--jp-ui-font-family, sans-serif); font-size: var(--jp-ui-font-size1, 13px); line-height: 1.6;"><div style="display: flex; gap: 0.9em; align-items: center;"><img src="data:image/svg+xml,peacock" alt="r-jupyter" width="83" height="83" style="width: 6.4em; height: 6.4em; flex: none;"><div><div><strong>r-jupyter</strong> <span style="color: var(--jp-ui-font-color2, #757575);">jupyter 1.0.0</span></div><div style="display: flex;"><div style="flex: none; width: 6.5em; font-weight: 600;">Core </div><div><div><span style="color: var(--jp-success-color1, #388e3c);">✔︎</span> Errors&ensp;&ensp;<span style="color: var(--jp-success-color1, #388e3c);">✔︎</span> Notifications&ensp;&ensp;<span style="color: var(--jp-success-color1, #388e3c);">✔︎</span> Rich display&ensp;&ensp;<span style="color: var(--jp-success-color1, #388e3c);">✔︎</span> Status bar</div></div></div><div style="display: flex;"><div style="flex: none; width: 6.5em; font-weight: 600;">Additional </div><div><div><span style="color: var(--jp-success-color1, #388e3c);">✔︎</span> Conflicts<span style="color: var(--jp-ui-font-color2, #757575);"> · </span><span style="white-space: nowrap;"><code style="white-space: nowrap;">jupyter.conflicted</code>&nbsp;1.0.0</span></div></div></div></div></div></div>

# the report says which installed packages offer more

    Code
      print(one)
    Output
      -- Attaching core r-jupyter packages -------------------------- jupyter 1.0.0 --
      v hera                  1.0.0     v jupyter.notifications 1.0.0
      v jupyter.display       1.0.0     v jupyter.statusbar     1.0.0
      v jupyter.errors        1.0.0     
      i Also installed: Conflicts, with jupyter::setup("conflicted").
    Code
      print(two)
    Output
      -- Attaching core r-jupyter packages -------------------------- jupyter 1.0.0 --
      v hera                  1.0.0     v jupyter.notifications 1.0.0
      v jupyter.display       1.0.0     v jupyter.statusbar     1.0.0
      v jupyter.errors        1.0.0     
      i Also installed: Conflicts, Other, with jupyter::setup(c("conflicted", "other")).

# setup() refuses a setting that a feature doesn't take

    Code
      setup(conflicted = "x")
    Condition
      Error in `setup()`:
      ! "conflicted" doesn't take a setting.
      i Use `setup("conflicted")`.
    Code
      setup(statusbar = "x")
    Condition
      Error in `setup()`:
      ! "statusbar" doesn't take a setting.
      i Use `setup("statusbar")`.
    Code
      setup(nope = "x")
    Condition
      Error in `setup()`:
      ! Can't find a package with a Jupyter feature for "nope".
      i Available: "conflicted". See `jupyter::features()`.
      i Install r-jupyter packages with `pak::pak("r-jupyter/jupyter.nope")`.
      i Attach packages without a Jupyter feature with `library()`.
    Code
      setup(conflicted = 1, jupyter.conflicted = 2)
    Condition
      Error in `setup()`:
      ! "jupyter.conflicted" has several settings.

