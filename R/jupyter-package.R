#' @section Options:
#' - `jupyter.quiet`: `TRUE` attaches the packages without the startup
#'   message of `library(jupyter)`, as `tidyverse.quiet` does. Set it in
#'   `.Rprofile` for every session. It is also the default of the `quiet`
#'   argument of [setup()]. `suppressPackageStartupMessages()` silences it
#'   for one call. [jupyter_sitrep()] still reports everything.
#'
#' @keywords internal
"_PACKAGE"

# The core packages are imported so that installing jupyter installs them,
# and attached by library(jupyter): jupyter doesn't call them. This tells
# R CMD check that the imports are used. jupyter.display exports no
# function, only methods: its namespace is imported.
#' @import jupyter.display
NULL

ignore_unused_imports <- function() {
  jupyter.errors::last_error
  jupyter.notifications::notify
  jupyter.statusbar::status_item
}

# State of the package, such as caches.
the <- new.env(parent = emptyenv())
