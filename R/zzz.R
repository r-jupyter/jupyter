.onAttach <- function(libname, pkgname) {
  attached <- jupyter_attach()
  if (is_quiet() || is_loading_for_tests()) {
    return()
  }
  startup <- new_startup(attached)
  if (length(format(startup))) {
    inform_startup(startup)
  }
}

# options(jupyter.quiet = TRUE) attaches the packages without the startup
# message, as tidyverse.quiet does.
is_quiet <- function() {
  isTRUE(getOption("jupyter.quiet"))
}

is_loading_for_tests <- function() {
  !interactive() && identical(Sys.getenv("DEVTOOLS_LOAD"), "jupyter")
}

# The startup message of library(jupyter): the packages it attached, what
# works in this notebook, and the conflicts.
new_startup <- function(attached, state = notebook_state()) {
  status <- if (state$in_kernel && state$announces) {
    feature_status(jupyter_features(), state)
  }
  structure(
    list(
      attached = stats::setNames(
        vapply(attached, package_version_string, character(1)),
        attached
      ),
      version = package_version_string("jupyter"),
      state = state,
      status = status,
      conflicts = jupyter_conflicts()
    ),
    class = "jupyter_startup"
  )
}

# Signals the message as a package startup message, so that
# suppressPackageStartupMessages() and other handlers can muffle it. When
# nothing does, a notebook shows it as rich output, in place of text on
# stderr, which notebooks show as an error.
inform_startup <- function(startup) {
  text <- paste(format(startup), collapse = "\n")
  condition <- structure(
    list(message = paste0(text, "\n"), call = NULL),
    class = c(
      "jupyter_startup_message",
      "packageStartupMessage",
      "simpleMessage",
      "message",
      "condition"
    )
  )
  shown <- withRestarts(
    {
      signalCondition(condition)
      TRUE
    },
    muffleMessage = function() FALSE
  )
  if (!shown) {
    return(invisible())
  }
  if (can_display()) {
    hera::display(startup)
  } else {
    cat(conditionMessage(condition), file = stderr())
  }
  invisible()
}

#' @export
format.jupyter_startup <- function(x, ...) {
  c(
    attached_text(x),
    notebook_text(x),
    format(x$conflicts)
  )
}

#' @export
print.jupyter_startup <- function(x, ...) {
  cli::cat_line(format(x))
  invisible(x)
}

#' @exportS3Method hera::mime_types
mime_types.jupyter_startup <- function(x) {
  c("text/plain", "text/html")
}

#' @exportS3Method hera::mime_bundle
mime_bundle.jupyter_startup <- function(
  x,
  mimetypes = hera::mime_types(x),
  ...
) {
  data <- list()
  if ("text/plain" %in% mimetypes) {
    data[["text/plain"]] <- paste(cli::ansi_strip(format(x)), collapse = "\n")
  }
  if ("text/html" %in% mimetypes) {
    data[["text/html"]] <- startup_html(x)
  }
  list(data = data, metadata = list())
}

attached_text <- function(x) {
  attached <- x$attached
  if (length(attached) == 0L) {
    return(character())
  }
  header <- text_rule(
    left = cli::style_bold("Attaching r-jupyter packages"),
    right = paste("jupyter", x$version)
  )
  packages <- paste0(
    cli::col_green(cli::symbol$tick),
    " ",
    cli::col_blue(format(names(attached))),
    " ",
    format(attached)
  )
  if (length(packages) %% 2L == 1L) {
    packages <- c(packages, "")
  }
  half <- seq_len(length(packages) / 2L)
  c(header, paste0(packages[half], "     ", packages[-half]))
}

# What works in this notebook, from the core packages' features only:
# reading every installed DESCRIPTION is for jupyter_sitrep().
notebook_lines <- function(x) {
  if (is.null(x$status)) {
    return(NULL)
  }
  if (length(x$state$frontends) == 0L) {
    return(list(line(
      "info",
      "The frontend hasn't said what it supports yet: see ",
      code("jupyter_sitrep()"),
      "."
    )))
  }
  status <- x$status
  ok <- status$status == "ok"
  list(
    working = status$feature[ok],
    others = feature_lines(status[!ok, ], length(x$state$frontends)),
    hint = if (!all(ok)) {
      line(
        "info",
        "See ",
        code("jupyter_sitrep()"),
        " to install what is missing."
      )
    }
  )
}

notebook_text <- function(x) {
  lines <- notebook_lines(x)
  if (is.null(lines)) {
    return(character())
  }
  header <- text_rule("In this notebook")
  if (is.null(lines$working)) {
    return(c(header, vapply(lines, text_line, character(1))))
  }
  c(
    header,
    if (length(lines$working)) {
      paste(
        paste(cli::col_green(cli::symbol$tick), lines$working),
        collapse = "    "
      )
    },
    vapply(lines$others, text_line, character(1)),
    if (!is.null(lines$hint)) text_line(lines$hint)
  )
}

startup_html <- function(x) {
  attached <- x$attached
  header <- paste0(
    "<div><strong>r-jupyter</strong> ",
    html_muted(paste("jupyter", html_escape(x$version))),
    if (length(attached)) {
      paste0(
        html_muted(" \u00b7 attached "),
        paste(
          html_package(names(attached), attached),
          collapse = html_muted(", ")
        )
      )
    },
    "</div>"
  )

  lines <- notebook_lines(x)
  notebook <- if (is.null(lines)) {
    character()
  } else if (is.null(lines$working)) {
    vapply(lines, html_line, character(1))
  } else {
    c(
      if (length(lines$working)) {
        paste0(
          "<div>",
          paste(
            paste0(html_icon("ok"), html_escape(lines$working)),
            collapse = "&ensp;&ensp;"
          ),
          "</div>"
        )
      },
      vapply(lines$others, html_line, character(1)),
      if (!is.null(lines$hint)) html_line(lines$hint)
    )
  }

  html_report(html_with_peacock(header, notebook, conflicts_html(x$conflicts)))
}
