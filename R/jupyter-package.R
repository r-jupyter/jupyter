#' @keywords internal
"_PACKAGE"

# The core packages are imported so that installing jupyter installs them,
# and attached by library(jupyter): jupyter doesn't call them. This tells
# R CMD check that the imports are used.
ignore_unused_imports <- function() {
  jupyter.htmlwidgets::Widget
  jupyter.notifications::notify
  jupyter.statusbar::status_item
}
