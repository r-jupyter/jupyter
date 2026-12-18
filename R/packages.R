# The packages that library(jupyter) attaches, in the order they are
# attached. jupyter.htmlwidgets joins them once it implements its new design
# (r-jupyter/roadmap#14).
core <- c(
  "hera",
  "jupyter.display",
  "jupyter.errors",
  "jupyter.notifications",
  "jupyter.statusbar"
)

#' The r-jupyter packages
#'
#' The packages that `library(jupyter)` attaches: hera, through which R
#' packages talk to the xeus-r kernel, and a package for each feature of
#' r-jupyter, such as notifications.
#'
#' @param include_self Whether to include jupyter itself.
#' @returns A character vector of package names.
#'
#' @seealso [setup()] to attach them with additional packages, and
#'   [jupyter_sitrep()] for the features that work in the current
#'   notebook.
#'
#' @examples
#' jupyter_packages()
#' @export
jupyter_packages <- function(include_self = TRUE) {
  c(if (include_self) "jupyter", core)
}

# The installed version of a package, as a string, or NA when it isn't
# installed.
package_version_string <- function(package) {
  if (!rlang::is_installed(package)) {
    return(NA_character_)
  }
  format(utils::packageVersion(package))
}

# Attaches the core packages that aren't attached yet, from the library
# where they are loaded if they are, and returns their names.
jupyter_attach <- function() {
  attach_packages(core)
}

is_attached <- function(packages) {
  paste0("package:", packages, recycle0 = TRUE) %in% search()
}

attach_packages <- function(packages) {
  to_attach <- packages[!is_attached(packages)]
  suppressPackageStartupMessages(
    lapply(to_attach, attach_from_same_library)
  )
  invisible(to_attach)
}

attach_from_same_library <- function(package) {
  library_path <- if (isNamespaceLoaded(package)) {
    dirname(getNamespaceInfo(package, "path"))
  }
  library(
    package,
    lib.loc = library_path,
    character.only = TRUE,
    warn.conflicts = FALSE
  )
}
