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

# Fixed versions, so snapshots don't change with the installed packages.
local_versions <- function(.env = parent.frame()) {
  local_mocked_bindings(
    package_version_string = function(package) {
      if (package == "not.installed") NA_character_ else "1.0.0"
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
