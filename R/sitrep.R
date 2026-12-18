#' What works in this notebook
#'
#' @description
#' Each feature of r-jupyter, such as notifications, needs two pieces: an R
#' package, where R runs, and an extension where
#' JupyterLab runs. `jupyter_sitrep()` checks both, and says how to install
#' what is missing:
#'
#' * **The kernel**: whether R runs in the xeus-r kernel, and how many
#'   frontend connections said what they support. A notebook and a console
#'   on the same kernel are two connections, and so are two browser pages.
#' * **The packages** that `library(jupyter)` attaches, with their versions.
#' * **The features**: for each, whether its R package is installed, and
#'   whether a frontend announced its extension, with a version of its
#'   protocol that R speaks.
#'
#' Frontends announce what they support through the
#' [jupyterlab-frontend-capabilities](https://github.com/r-jupyter/jupyterlab-frontend-capabilities)
#' extension. Without it, and in headless runs such as with papermill or
#' nbconvert, the kernel can't know which extensions are installed.
#' Announcements arrive between cells: right after a restart, run
#' `jupyter_sitrep()` again in a new cell.
#'
#' In a notebook, the report shows as HTML, in the notebook's own font; in
#' a console, as text.
#'
#' @section Features of other packages:
#' Any package can declare the feature it provides, in its DESCRIPTION.
#' `jupyter_sitrep()` checks it when it is installed, and [setup()] can
#' attach it:
#'
#' ```
#' Config/jupyter/feature: Status bar
#' Config/jupyter/capability: r-jupyter.statusbar
#' Config/jupyter/protocols: 1
#' Config/jupyter/extension: jupyterlab-r-statusbar
#' ```
#'
#' * `feature`: its name, for people.
#' * `capability`: the name its extension announces, by convention the
#'   comm target or MIME type of its protocol.
#' * `protocols`: the versions of the protocol the package speaks,
#'   separated by commas.
#' * `extension`: the name of the extension's Python package, which
#'   installs it.
#'
#' A feature that works without its extension, which only adds to it,
#' declares the extension as optional:
#'
#' ```
#' Config/jupyter/extension-required: false
#' ```
#'
#' Without the extension, the feature is then reported as working, and the
#' extension mentioned, not as missing.
#'
#' @returns A data frame with a row for each feature, of class
#'   `jupyter_sitrep`, which prints the report:
#'   * `feature`, `package`, `capability`, `extension`: as declared.
#'   * `required`: whether the feature needs its extension.
#'   * `protocols`: the versions of the protocol that R speaks, as `"1, 2"`.
#'   * `version`: the version of the installed package, `NA` if it isn't
#'     installed.
#'   * `announced`: the versions that frontends announced, `NA` if none did.
#'   * `connections`: how many connections announced a version that R
#'     speaks.
#'   * `status`: `"ok"`, `"optional"` (a feature that works without its
#'     optional extension, which isn't there), or what is missing:
#'     `"no_package"`, `"no_extension"`, `"protocol"` (no common version),
#'     `"no_kernel"` (R is not in xeus-r) or `"unknown"` (no frontend
#'     announced anything).
#'
#' @seealso [features()] for a table of what installed packages
#'   offer.
#'
#' @examples
#' jupyter_sitrep()
#' @export
jupyter_sitrep <- function() {
  state <- notebook_state()
  status <- feature_status(package_features(installed = TRUE), state)
  new_sitrep(status, state)
}

new_sitrep <- function(status, state) {
  packages <- jupyter_packages()
  structure(
    status,
    class = c("jupyter_sitrep", "data.frame"),
    state = state,
    packages = stats::setNames(
      vapply(packages, package_version_string, character(1)),
      packages
    )
  )
}

# Whether x still has what the report needs: a subset of columns loses
# its attributes, and is shown as the data frame it is.
is_report <- function(x) {
  !is.null(attr(x, "state")) &&
    all(
      c(
        names(new_features()),
        "version",
        "announced",
        "connections",
        "status"
      ) %in%
        names(x)
    )
}

#' @export
format.jupyter_sitrep <- function(x, ...) {
  if (!is_report(x)) {
    return(format(as.data.frame(x), ...))
  }
  state <- attr(x, "state")
  install <- install_commands(x)
  c(
    text_rule("Kernel"),
    vapply(kernel_lines(state), text_line, character(1)),
    frontends_text(state),
    text_rule("Packages"),
    package_lines(attr(x, "packages")),
    text_rule("Features"),
    vapply(
      feature_lines(x, length(state$frontends)),
      text_line,
      character(1)
    ),
    install_text(install)
  )
}

#' @export
print.jupyter_sitrep <- function(x, ...) {
  if (!is_report(x)) {
    print(as.data.frame(x), ...)
  } else {
    cli::cat_line(format(x))
  }
  invisible(x)
}

sitrep_html <- function(x) {
  state <- attr(x, "state")
  packages <- attr(x, "packages")
  html_report(
    html_heading("Kernel"),
    vapply(kernel_lines(state), html_line, character(1)),
    frontends_html(state),
    html_heading("Packages"),
    paste0(
      "<div>",
      paste(
        html_package(names(packages), packages),
        collapse = html_muted(" \u00b7 ")
      ),
      "</div>"
    ),
    html_heading("Features"),
    vapply(
      feature_lines(x, length(state$frontends)),
      html_line,
      character(1)
    ),
    install_html(install_commands(x))
  )
}

#' @exportS3Method hera::mime_types
mime_types.jupyter_sitrep <- function(x) {
  if (is_report(x)) c("text/plain", "text/html") else NextMethod()
}

#' @exportS3Method hera::mime_bundle
mime_bundle.jupyter_sitrep <- function(
  x,
  mimetypes = hera::mime_types(x),
  ...
) {
  if (!is_report(x)) {
    return(NextMethod())
  }
  data <- list()
  if ("text/plain" %in% mimetypes) {
    data[["text/plain"]] <- paste(cli::ansi_strip(format(x)), collapse = "\n")
  }
  if ("text/html" %in% mimetypes) {
    data[["text/html"]] <- sitrep_html(x)
  }
  list(data = data, metadata = list())
}

kernel_lines <- function(state) {
  n <- length(state$frontends)
  if (!state$in_kernel) {
    return(list(line(
      "error",
      "R is not running in the xeus-r kernel: features need xeus-r 1.0.0 or later."
    )))
  }
  running <- line("ok", "R is running in the xeus-r kernel.")
  if (!state$announces) {
    return(list(
      running,
      line(
        "error",
        "This kernel doesn't receive what frontends support: it needs a newer xeus-r."
      )
    ))
  }
  list(
    running,
    if (n == 0L) {
      line(
        "info",
        "No frontend has said what it supports. JupyterLab does with the ",
        code("jupyterlab-frontend-capabilities"),
        " extension, after the first cell that runs once it is connected."
      )
    } else {
      line(
        "ok",
        sprintf(
          "%d frontend connection%s said what %s.",
          n,
          if (n == 1L) "" else "s",
          if (n == 1L) "it supports" else "they support"
        )
      )
    }
  )
}

package_lines <- function(versions) {
  packages <- names(versions)
  paste0(
    ifelse(
      is.na(versions),
      cli::col_red(cli::symbol$cross),
      cli::col_green(cli::symbol$tick)
    ),
    " ",
    format(packages),
    " ",
    ifelse(is.na(versions), "not installed", versions)
  )
}

# How to install what is missing: the extensions where JupyterLab runs, and
# the R packages.
install_commands <- function(status) {
  is_behind <- function(side) {
    vapply(
      seq_len(nrow(status)),
      function(i) {
        status$status[[i]] == "protocol" &&
          status$required[[i]] &&
          behind(status$protocols[[i]], status$announced[[i]]) == side
      },
      logical(1)
    )
  }

  extensions <- status$extension[
    status$status == "no_extension" | is_behind("extension")
  ]
  packages <- status$package[
    status$status == "no_package" | is_behind("package")
  ]

  list(
    python = if (length(extensions)) {
      # Several extensions: all of them, with the metapackage.
      paste(
        "pip install --upgrade",
        if (length(extensions) > 1L) "jupyterlab-r" else extensions
      )
    },
    r = if (length(packages)) {
      remotes <- ifelse(
        packages %in% core,
        paste0("r-jupyter/", packages),
        packages
      )
      pak_call(remotes)
    }
  )
}

install_text <- function(install) {
  if (is.null(install$python) && is.null(install$r)) {
    return(character())
  }
  c(
    text_rule("To complete"),
    if (!is.null(install$python)) {
      c(
        "Where JupyterLab runs, then reload the page:",
        paste0("  ", install$python)
      )
    },
    if (!is.null(install$r)) c("In R:", paste0("  ", install$r))
  )
}

install_html <- function(install) {
  if (is.null(install$python) && is.null(install$r)) {
    return(character())
  }
  c(
    html_heading("To complete"),
    if (!is.null(install$python)) {
      c(
        "<div>Where JupyterLab runs, then reload the page:</div>",
        html_pre(install$python)
      )
    },
    if (!is.null(install$r)) c("<div>In R:</div>", html_pre(install$r))
  )
}

frontends_text <- function(state) {
  lines <- frontend_lines(state)
  if (length(lines) == 0L) {
    return(character())
  }
  c(text_rule("Frontends"), vapply(lines, text_line, character(1)))
}

frontends_html <- function(state) {
  lines <- frontend_lines(state)
  if (length(lines) == 0L) {
    return(character())
  }
  c(html_heading("Frontends"), vapply(lines, html_line, character(1)))
}
