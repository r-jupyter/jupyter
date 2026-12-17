#' The capabilities that installed packages offer
#'
#' @description
#' Lists the capabilities that the xeus-r kernel and the installed packages
#' offer, such as notifications, with the package of each, and checks that
#' its frontend extension works in this notebook.
#'
#' The names it lists are those [setup()] takes. In a notebook, the list
#' shows as a table; in a console, as text.
#'
#' @details
#' An extension works when the frontend announced it, with a version of its
#' protocol that the package speaks. [jupyter_sitrep()] does the same check,
#' with the details of the kernel and of the frontends, and says how to
#' install what is missing, and how packages declare a capability.
#'
#' @returns A data frame with a row for each capability, core ones first, of
#'   class `jupyter_capabilities`:
#'   * `name`: its name for [setup()].
#'   * `capability`: its full name, as the package declares it and the
#'     extension announces it.
#'   * `feature`: its name, for people.
#'   * `package`, `version`: the package that offers it, `NA` for the kernel.
#'   * `core`: whether `library(jupyter)` and [setup()] always attach it.
#'   * `attached`: whether its package is attached, `TRUE` for the kernel.
#'   * `extension`: its frontend extension.
#'   * `status`: `"ok"` when the extension works, or what is wrong, as in
#'     [jupyter_sitrep()].
#'   * `protocols`, `announced`: the versions of the protocol that R speaks,
#'     and those that frontends announced.
#'
#' @examples
#' jupyter_capabilities()
#' @export
jupyter_capabilities <- function() {
  new_capabilities(feature_status(jupyter_features(installed = TRUE)))
}

new_capabilities <- function(status) {
  core <- is_core(status$package)
  out <- data.frame(
    name = short_names(status$capability),
    capability = status$capability,
    feature = status$feature,
    package = status$package,
    version = status$version,
    core = core,
    attached = is.na(status$package) | is_attached(status$package),
    extension = status$extension,
    status = status$status,
    protocols = status$protocols,
    announced = status$announced
  )
  out <- out[order(!core, out$name), ]
  rownames(out) <- NULL
  structure(out, class = c("jupyter_capabilities", "data.frame"))
}

# Whether x still has what its table needs: a subset of rows does, one of
# columns is shown as the data frame it is.
is_capabilities <- function(x) {
  all(names(new_capabilities(feature_status(new_features()))) %in% names(x))
}

#' @export
format.jupyter_capabilities <- function(x, ...) {
  if (!is_capabilities(x)) {
    return(format(as.data.frame(x), ...))
  }
  if (nrow(x) == 0L) {
    return(character())
  }
  states <- extension_lines(x)
  columns <- list(
    x$name,
    x$feature,
    capability_source(x$package, x$version),
    vapply(states, text_line, character(1))
  )
  columns <- lapply(columns, function(column) {
    cli::ansi_align(column, width = max(cli::ansi_nchar(column)))
  })
  rows <- trimws(do.call(paste, c(columns, sep = "  ")), "right")
  c(
    if (any(x$core)) c(text_rule("Core capabilities"), rows[x$core]),
    if (any(!x$core)) c(text_rule("Additional capabilities"), rows[!x$core]),
    vapply(capabilities_hints(x), text_line, character(1))
  )
}

#' @export
print.jupyter_capabilities <- function(x, ...) {
  if (!is_capabilities(x)) {
    print(as.data.frame(x), ...)
  } else {
    cli::cat_line(format(x))
  }
  invisible(x)
}

#' @exportS3Method hera::mime_types
mime_types.jupyter_capabilities <- function(x) {
  if (is_capabilities(x)) c("text/plain", "text/html") else NextMethod()
}

#' @exportS3Method hera::mime_bundle
mime_bundle.jupyter_capabilities <- function(
  x,
  mimetypes = hera::mime_types(x),
  ...
) {
  if (!is_capabilities(x)) {
    return(NextMethod())
  }
  data <- list()
  if ("text/plain" %in% mimetypes) {
    data[["text/plain"]] <- paste(cli::ansi_strip(format(x)), collapse = "\n")
  }
  if ("text/html" %in% mimetypes) {
    data[["text/html"]] <- capabilities_html(x)
  }
  list(data = data, metadata = list())
}

capability_source <- function(package, version) {
  ifelse(is.na(package), "xeus-r", paste(package, version))
}

# The state of the extension of each capability, as a line.
extension_lines <- function(x) {
  lapply(seq_len(nrow(x)), function(i) {
    row <- as.list(x[i, ])
    extension <- code(row$extension)
    switch(
      row$status,
      ok = line("ok", extension),
      no_extension = line("error", extension, " is missing"),
      protocol = if (behind(row$protocols, row$announced) == "extension") {
        line("error", extension, " needs an update")
      } else {
        package <- if (is.na(row$package)) "xeus-r" else row$package
        line("error", extension, " needs a newer ", code(package))
      },
      unknown = line("info", extension, ", not known yet"),
      line("neutral", extension, ", not checked")
    )
  })
}

capabilities_hints <- function(x) {
  c(
    available_lines(x[!x$attached & !x$core, ], "Attach ", " with "),
    if (any(x$status %in% c("no_extension", "protocol"))) {
      list(line(
        "info",
        "See ",
        code("jupyter_sitrep()"),
        " to install what is missing."
      ))
    }
  )
}

capabilities_html <- function(x) {
  # JupyterLab aligns the cells of tables on the right.
  cell <- function(content, tag = "td") {
    sprintf("<%s style=\"text-align: left;\">%s</%s>", tag, content, tag)
  }
  rows <- function(x) {
    package <- ifelse(
      is.na(x$package),
      "xeus-r",
      html_package(x$package, x$version)
    )
    extension <- vapply(
      extension_lines(x),
      function(line) paste0(html_icon(line$kind), html_parts(line$parts)),
      character(1)
    )
    paste0(
      "<tr>",
      cell(sprintf("<code>%s</code>", html_escape(x$name))),
      cell(html_escape(x$feature)),
      cell(package),
      cell(extension),
      "</tr>",
      collapse = ""
    )
  }
  group <- function(title, x, columns = c("", "", "")) {
    if (nrow(x) == 0L) {
      return(character())
    }
    paste0(
      "<tr>",
      paste(
        cell(c(title, columns), "th"),
        collapse = ""
      ),
      "</tr>",
      rows(x)
    )
  }
  html_report(
    "<table style=\"margin: 0;\">",
    group("Core", x[x$core, ], c("Feature", "Package", "Extension")),
    group("Additional", x[!x$core, ]),
    "</table>",
    vapply(capabilities_hints(x), html_line, character(1))
  )
}
