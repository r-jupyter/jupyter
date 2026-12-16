.onAttach <- function(libname, pkgname) {
  attached <- jupyter_attach()
  if (isTRUE(getOption("jupyter.quiet")) || is_loading_for_tests()) {
    return()
  }
  packageStartupMessage(paste(startup_lines(attached), collapse = "\n"))
}

is_loading_for_tests <- function() {
  !interactive() && identical(Sys.getenv("DEVTOOLS_LOAD"), "jupyter")
}

# The message of library(jupyter): the packages it attached, what works in
# this notebook, and the conflicts.
startup_lines <- function(attached, state = notebook_state()) {
  c(
    attached_lines(attached),
    notebook_lines(state),
    format(jupyter_conflicts())
  )
}

attached_lines <- function(attached) {
  if (length(attached) == 0L) {
    return(character())
  }
  header <- cli::rule(
    left = cli::style_bold("Attaching r-jupyter packages"),
    right = paste("jupyter", package_version_string("jupyter"))
  )
  versions <- vapply(attached, package_version_string, character(1))
  packages <- paste0(
    cli::col_green(cli::symbol$tick),
    " ",
    cli::col_blue(format(attached)),
    " ",
    format(versions)
  )
  if (length(packages) %% 2L == 1L) {
    packages <- c(packages, "")
  }
  half <- seq_len(length(packages) / 2L)
  c(header, paste0(packages[half], "     ", packages[-half]))
}

# What works in this notebook: only in a kernel, and only the core
# packages' features. Reading every installed DESCRIPTION is for
# jupyter_sitrep().
notebook_lines <- function(state) {
  if (!state$in_kernel || !state$announces) {
    return(character())
  }
  header <- cli::rule(left = "In this notebook")
  if (length(state$frontends) == 0L) {
    return(c(
      header,
      paste(
        cli::col_cyan(cli::symbol$info),
        cli::format_inline(
          "The frontend hasn't said what it supports yet: see {.run jupyter::jupyter_sitrep()}."
        )
      )
    ))
  }

  status <- feature_status(jupyter_features(), state)
  ok <- status$status == "ok"
  lines <- feature_lines(status[!ok, ], length(state$frontends))
  if (any(ok)) {
    working <- paste(
      paste(cli::col_green(cli::symbol$tick), status$feature[ok]),
      collapse = "    "
    )
    lines <- c(working, lines)
  }
  if (!all(ok)) {
    lines <- c(
      lines,
      paste(
        cli::col_cyan(cli::symbol$info),
        cli::format_inline(
          "See {.run jupyter::jupyter_sitrep()} to install what is missing."
        )
      )
    )
  }
  c(header, lines)
}
