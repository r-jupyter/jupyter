#' What works in this notebook
#'
#' @description
#' Each feature of r-jupyter, such as notifications, needs two pieces: an R
#' package, or the kernel itself, where R runs, and an extension where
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
#' @section Features of other packages:
#' Any package can declare the feature it provides, in its DESCRIPTION,
#' and `jupyter_sitrep()` checks it when it is installed:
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
#' @returns A data frame with a row for each feature, invisibly:
#'   * `feature`, `package`, `capability`, `extension`: as declared.
#'     `package` is `NA` for a feature of the kernel itself.
#'   * `protocols`: the versions of the protocol that R speaks, as `"1, 2"`.
#'   * `version`: the version of the installed package, `NA` if it isn't
#'     installed.
#'   * `announced`: the versions that frontends announced, `NA` if none did.
#'   * `connections`: how many connections announced a version that R
#'     speaks.
#'   * `status`: `"ok"`, or what is missing: `"no_package"`,
#'     `"no_extension"`, `"protocol"` (no common version), `"no_kernel"`
#'     (R is not in xeus-r) or `"unknown"` (no frontend announced anything).
#'
#' @examples
#' jupyter_sitrep()
#' @export
jupyter_sitrep <- function() {
  state <- notebook_state()
  status <- feature_status(jupyter_features(installed = TRUE), state)
  cli::cat_line(sitrep_lines(status, state))
  invisible(status)
}

sitrep_lines <- function(status, state) {
  n <- length(state$frontends)
  c(
    cli::rule(left = "Kernel"),
    kernel_lines(state),
    cli::rule(left = "Packages"),
    package_lines(jupyter_packages()),
    cli::rule(left = "Features"),
    feature_lines(status, n),
    install_lines(status)
  )
}

kernel_lines <- function(state) {
  tick <- cli::col_green(cli::symbol$tick)
  cross <- cli::col_red(cli::symbol$cross)
  info <- cli::col_cyan(cli::symbol$info)
  n <- length(state$frontends)

  if (!state$in_kernel) {
    return(paste(
      cross,
      "R is not running in the xeus-r kernel: features need xeus-r 1.0.0 or later."
    ))
  }
  if (!state$announces) {
    return(c(
      paste(tick, "R is running in the xeus-r kernel."),
      paste(
        cross,
        "This kernel doesn't receive what frontends support: it needs a",
        "newer xeus-r."
      )
    ))
  }
  c(
    paste(tick, "R is running in the xeus-r kernel."),
    if (n == 0L) {
      paste(
        info,
        "No frontend has said what it supports. JupyterLab does with the",
        "jupyterlab-frontend-capabilities extension, after the first cell",
        "that runs once it is connected."
      )
    } else {
      paste(
        tick,
        cli::format_inline(
          "{n} frontend connection{?s} said what {?it supports/they support}."
        )
      )
    }
  )
}

package_lines <- function(packages) {
  versions <- vapply(packages, package_version_string, character(1))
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

# How to install what is missing: the extensions where JupyterLab runs,
# and the R packages.
install_lines <- function(status) {
  is_behind <- function(side) {
    status$status == "protocol" &
      vapply(
        seq_len(nrow(status)),
        function(i) {
          status$status[[i]] == "protocol" &&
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
  packages <- packages[!is.na(packages)]

  if (length(extensions) == 0L && length(packages) == 0L) {
    return(character())
  }

  lines <- cli::rule(left = "To complete")
  if (length(extensions)) {
    # Several extensions: all of them, with the metapackage.
    python <- if (length(extensions) > 1L) "jupyterlab-r" else extensions
    lines <- c(
      lines,
      "Where JupyterLab runs, then reload the page:",
      paste0("  pip install --upgrade ", python)
    )
  }
  if (length(packages)) {
    remotes <- ifelse(
      packages %in% core,
      paste0("r-jupyter/", packages),
      packages
    )
    lines <- c(
      lines,
      "In R:",
      paste0(
        "  pak::pak(",
        if (length(remotes) == 1L) {
          encodeString(remotes, quote = "\"")
        } else {
          paste0(
            "c(",
            paste(encodeString(remotes, quote = "\""), collapse = ", "),
            ")"
          )
        },
        ")"
      )
    )
  }
  lines
}
