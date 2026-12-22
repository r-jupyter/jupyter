.onLoad <- function(libname, pkgname) {
  settings_start()
}

.onUnload <- function(libpath) {
  settings_stop()
}

.onAttach <- function(libname, pkgname) {
  if (isTRUE(the$in_setup)) {
    return()
  }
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

# The startup message of library(jupyter) and setup(): the packages they
# attached, what works in this notebook, and the conflicts. From setup(),
# also the features of installed packages that aren't attached.
new_startup <- function(
  attached,
  state = notebook_state(),
  features = package_features(),
  available = new_features()
) {
  status <- if (state$in_kernel && state$announces) {
    feature_status(features, state)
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
      available = available,
      conflicts = find_conflicts(union(jupyter_packages(), attached))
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
    vapply(available_lines(x$available), text_line, character(1)),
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
  is_core <- is_core(names(x$attached))
  c(
    packages_text(
      x$attached[is_core],
      "Attaching core r-jupyter packages",
      paste("jupyter", x$version)
    ),
    packages_text(
      x$attached[!is_core],
      "Attaching additional packages",
      columns = 1L
    )
  )
}

packages_text <- function(attached, title, right = "", columns = 2L) {
  if (length(attached) == 0L) {
    return(character())
  }
  header <- text_rule(left = cli::style_bold(title), right = right)
  packages <- paste0(
    cli::col_green(cli::symbol$tick),
    " ",
    cli::col_blue(format(names(attached))),
    " ",
    format(attached)
  )
  if (columns == 1L) {
    return(c(header, packages))
  }
  if (length(packages) %% 2L == 1L) {
    packages <- c(packages, "")
  }
  half <- seq_len(length(packages) / 2L)
  c(header, paste0(packages[half], "     ", packages[-half]))
}

# Whether features work: their extension does, or they don't need it.
is_working <- function(status) {
  status$status %in%
    c("ok", "optional") |
    (status$status == "protocol" & !status$required)
}

# What works in this notebook. library(jupyter) checks the core packages'
# features only: reading every installed DESCRIPTION is for setup() and
# jupyter_sitrep().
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
  ok <- is_working(status)
  list(
    working = status[ok, ],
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
  groups <- by_group(lines$working$feature, lines$working$package)
  working <- vapply(
    groups,
    function(features) {
      paste(
        paste(cli::col_green(cli::symbol$tick), features),
        collapse = "    "
      )
    },
    character(1)
  )
  # The core features need no label when there are no others.
  if (any(!is_core(x$status$package))) {
    working <- paste0(format(paste0(names(groups), ":")), " ", working)
  }
  c(
    header,
    unname(working),
    vapply(lines$others, text_line, character(1)),
    if (!is.null(lines$hint)) text_line(lines$hint)
  )
}

# x, split into Core and Additional by the packages it comes from, without
# the empty ones.
by_group <- function(x, package) {
  core <- is_core(package)
  groups <- list(Core = x[core], Additional = x[!core])
  groups[lengths(groups) > 0L]
}

# The features that setup() could add, and how.
available_lines <- function(
  available,
  before = "Also installed: ",
  after = ", with "
) {
  if (nrow(available) == 0L) {
    return(list())
  }
  names <- short_names(available$capability)
  list(line(
    "info",
    before,
    paste(available$feature, collapse = ", "),
    after,
    code(paste0("jupyter::setup(", character_code(names), ")")),
    "."
  ))
}

startup_html <- function(x) {
  header <- paste0(
    "<div><strong>r-jupyter</strong> ",
    html_muted(paste("jupyter", html_escape(x$version))),
    "</div>"
  )

  # The core features that work, then the additional packages, one per line,
  # with theirs. The core packages are always the same: only
  # jupyter_sitrep() details them.
  lines <- notebook_lines(x)
  working <- lines$working
  core <- working$feature[is_core(working$package)]
  additional <- x$attached[!is_core(names(x$attached))]
  rows <- c(
    if (length(core)) html_group("Core", html_working(core)),
    if (length(additional)) {
      html_group(
        "Additional",
        vapply(
          names(additional),
          function(package) {
            features <- working$feature[working$package %in% package]
            paste(
              c(
                if (length(features)) html_working(features),
                html_package(package, additional[[package]])
              ),
              collapse = html_muted(" \u00b7 ")
            )
          },
          character(1)
        )
      )
    }
  )

  others <- if (is.null(lines$working)) {
    lines
  } else {
    c(lines$others, if (!is.null(lines$hint)) list(lines$hint))
  }
  others <- c(others, available_lines(x$available))

  html_report(html_with_peacock(
    header,
    rows,
    vapply(others, html_line, character(1)),
    conflicts_html(x$conflicts)
  ))
}

html_working <- function(features) {
  paste(
    paste0(html_icon("ok"), html_escape(features)),
    collapse = "&ensp;&ensp;"
  )
}

# A label, and its lines on its right.
html_group <- function(group, lines) {
  paste0(
    "<div style=\"display: flex;\">",
    "<div style=\"flex: none; width: 6.5em; font-weight: 600;\">",
    group,
    " </div><div>",
    paste0("<div>", lines, "</div>", collapse = ""),
    "</div></div>"
  )
}
