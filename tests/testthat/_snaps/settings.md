# there are no settings without a kernel, or without the protocol

    Code
      settings_set(progress_plugin, "display", "cell")
    Condition
      Error in `settings_set()`:
      ! No frontend shares its settings with this kernel.
      i JupyterLab does with the jupyterlab-frontend-capabilities extension, once it is connected.

# arguments are checked

    Code
      settings_get(1)
    Condition
      Error in `settings_get()`:
      ! `plugin` must be a single non-empty string, not a number.
    Code
      settings_get(progress_plugin, "")
    Condition
      Error in `settings_get()`:
      ! `key` must be a single non-empty string, not `""`.
    Code
      settings_set(progress_plugin, "display", NULL)
    Condition
      Error in `settings_set()`:
      ! `value` can't be `NULL`.
      i Go back to the default with `settings_reset()`.
    Code
      settings_set("acme:plugin", "a", 1)
    Condition
      Error in `settings_set()`:
      ! "acme:plugin" doesn't share its settings with kernels.
      i These plugins do: "@r-jupyter/jupyterlab-progress:plugin".
    Code
      settings_observe(progress_plugin, "print")
    Condition
      Error in `settings_observe()`:
      ! `callback` must be a function, not a string.
    Code
      settings_bind(progress_plugin, "display", NA_character_)
    Condition
      Error in `settings_bind()`:
      ! `option` must be a single non-empty string, not a character `NA`.

