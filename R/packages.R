# The packages that library(jupyter) attaches, in the order they are
# attached.
core <- c(
  "hera",
  "jupyter.htmlwidgets",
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
#' @seealso [jupyter_sitrep()] for the features that work in the current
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
  to_attach <- core[!paste0("package:", core) %in% search()]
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
