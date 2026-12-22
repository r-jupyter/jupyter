# Frontend capabilities as JupyterLab announces them: the plugin itself, and
# the extensions that registered with it.
announce <- function(kernel, ..., connection = NULL) {
  kernel$frontend_announce(
    list(
      "r-jupyter.frontend-capabilities" = list(protocols = 1L),
      ...
    ),
    connection = connection
  )
}

# Fixed versions, and no conflicts, so snapshots don't change with the
# installed packages, nor with testthat, which has a setup() too.
local_versions <- function(.env = parent.frame()) {
  local_mocked_bindings(
    package_version_string = function(package) {
      if (package == "not.installed") NA_character_ else "1.0.0"
    },
    find_conflicts = function(packages) {
      structure(list(), class = "jupyter_conflicts")
    },
    .env = .env
  )
}

feature <- function(...) {
  defaults <- list(
    feature = "Status bar",
    package = "jupyter.statusbar",
    capability = "r-jupyter.statusbar",
    protocols = "1",
    extension = "jupyterlab-r-statusbar"
  )
  do.call(new_features, utils::modifyList(defaults, list(...)))
}

# The core features, which the core packages declare in their DESCRIPTION.
core_features <- function() {
  new_features(
    feature = c("Errors", "Notifications", "Rich display", "Status bar"),
    package = c(
      "jupyter.errors",
      "jupyter.notifications",
      "jupyter.display",
      "jupyter.statusbar"
    ),
    capability = c(
      "r-jupyter.errors",
      "r-jupyter.notifications",
      "r-jupyter.display",
      "r-jupyter.statusbar"
    ),
    protocols = "1",
    extension = c(
      "jupyterlab-r-errors",
      "jupyterlab-r-notifications",
      "jupyterlab-r-display",
      "jupyterlab-r-statusbar"
    ),
    # The extension of Rich display is optional.
    required = c(TRUE, TRUE, FALSE, TRUE)
  )
}

# The core features, whatever the installed core packages declare.
local_core_features <- function(.env = parent.frame()) {
  local_mocked_bindings(
    package_features = function(installed = FALSE) core_features(),
    .env = .env
  )
}

# An additional feature.
conflicts_feature <- function() {
  feature(
    feature = "Conflicts",
    package = "jupyter.conflicted",
    capability = "r-jupyter.conflicted",
    extension = "jupyterlab-r-conflicted"
  )
}

# A kernel, and the settings that jupyter follows in it.
local_settings_kernel <- function(..., .env = parent.frame()) {
  kernel <- hera::local_mock_kernel(..., .local_envir = .env)
  settings_start()
  withr::defer(settings_stop(), envir = .env)
  kernel
}

progress_plugin <- "@r-jupyter/jupyterlab-progress:plugin"

# The settings that a connection shares: its other plugins, and those of
# progress.
share <- function(
  kernel,
  display = "cell",
  ...,
  others = list(),
  connection = NULL
) {
  settings <- c(
    stats::setNames(list(list(display = display, ...)), progress_plugin),
    others
  )
  announce(
    kernel,
    "r-jupyter.settings" = list(protocols = 1L, settings = settings),
    connection = connection
  )
}
