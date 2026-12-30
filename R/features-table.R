#' The features that installed packages offer
#'
#' @description
#' Lists the features that the installed packages offer, such as
#' notifications, with the package of each, and checks that its frontend
#' extension works in this notebook.
#'
#' The names it lists are those [setup()] takes. In a notebook, the list
#' shows as a table; in a console, as text.
#'
#' @details
#' An extension works when the frontend announced it, with a version of its
#' protocol that the package speaks. [jupyter_sitrep()] does the same check,
#' with the details of the kernel and of the frontends, and says how to
#' install what is missing, and how packages declare a feature.
#'
#' @returns A data frame with a row for each feature, core ones first, of
#'   class `jupyter_features`:
#'   * `name`: its name for [setup()].
#'   * `capability`: the capability behind it, as the package declares it and
#'     the extension announces it.
#'   * `feature`: its name, for people.
#'   * `package`, `version`: the package that offers it.
#'   * `core`: whether `library(jupyter)` and [setup()] always attach it.
#'   * `attached`: whether its package is attached.
#'   * `extension`: its frontend extension.
#'   * `required`: whether the feature needs its extension, or works without
#'     it, which only adds to it.
#'   * `status`: `"ok"` when the extension works, `"optional"` when an
#'     optional extension isn't there, or what is wrong, as in
#'     [jupyter_sitrep()].
#'   * `protocols`, `announced`: the versions of the protocol that R speaks,
#'     and those that frontends announced.
#'
#' @examples
#' features()
#' @export
features <- function() {
  new_features_table(feature_status(package_features(installed = TRUE)))
}

new_features_table <- function(status) {
  core <- is_core(status$package)
  out <- data.frame(
    name = short_names(status$capability),
    capability = status$capability,
    feature = status$feature,
    package = status$package,
    version = status$version,
    core = core,
    attached = is_attached(status$package),
    extension = status$extension,
    required = status$required,
    status = status$status,
    protocols = status$protocols,
    announced = status$announced
  )
  out <- out[order(!core, out$name), ]
  rownames(out) <- NULL
  structure(out, class = c("jupyter_features", "data.frame"))
}

# Whether x still has what its table needs: a subset of rows does, one of
# columns is shown as the data frame it is.
is_features_table <- function(x) {
  all(names(new_features_table(feature_status(new_features()))) %in% names(x))
}

#' @export
format.jupyter_features <- function(x, ...) {
  if (!is_features_table(x)) {
    return(format(as.data.frame(x), ...))
  }
  if (nrow(x) == 0L) {
    return(character())
  }
  states <- extension_lines(x)
  columns <- list(
    x$name,
    x$feature,
    paste(x$package, x$version),
    vapply(states, text_line, character(1))
  )
  columns <- lapply(columns, function(column) {
    cli::ansi_align(column, width = max(cli::ansi_nchar(column)))
  })
  rows <- trimws(do.call(paste, c(columns, sep = "  ")), "right")
  c(
    if (any(x$core)) c(text_rule("Core features"), rows[x$core]),
    if (any(!x$core)) c(text_rule("Additional features"), rows[!x$core]),
    vapply(features_hints(x), text_line, character(1))
  )
}

#' @export
print.jupyter_features <- function(x, ...) {
  if (!is_features_table(x)) {
    print(as.data.frame(x), ...)
  } else {
    cli::cat_line(format(x))
  }
  invisible(x)
}

#' @exportS3Method hera::mime_types
mime_types.jupyter_features <- function(x) {
  if (is_features_table(x)) c("text/plain", "text/html") else NextMethod()
}

#' @exportS3Method hera::mime_bundle
mime_bundle.jupyter_features <- function(
  x,
  mimetypes = hera::mime_types(x),
  ...
) {
  if (!is_features_table(x)) {
    return(NextMethod())
  }
  data <- list()
  if ("text/plain" %in% mimetypes) {
    data[["text/plain"]] <- paste(cli::ansi_strip(format(x)), collapse = "\n")
  }
  if ("text/html" %in% mimetypes) {
    data[["text/html"]] <- features_html(x)
  }
  list(data = data, metadata = list())
}

# The state of the extension of each feature, as a line.
extension_lines <- function(x) {
  lapply(seq_len(nrow(x)), function(i) {
    row <- as.list(x[i, ])
    extension <- code(row$extension)
    switch(
      row$status,
      ok = line("ok", extension),
      no_extension = line("error", extension, " is missing"),
      optional = line("neutral", extension, ", optional, not installed"),
      protocol = {
        kind <- if (row$required) "error" else "info"
        if (behind(row$protocols, row$announced) == "extension") {
          line(kind, extension, " needs an update")
        } else {
          line(kind, extension, " needs a newer ", code(row$package))
        }
      },
      unknown = line("info", extension, ", not known yet"),
      line("neutral", extension, ", not checked")
    )
  })
}

features_hints <- function(x) {
  c(
    available_lines(x[!x$attached & !x$core, ], "Attach ", " with "),
    if (any(x$status == "no_extension" | x$status == "protocol" & x$required)) {
      list(line(
        "info",
        "See ",
        run_code("jupyter_sitrep()"),
        " to install what is missing."
      ))
    }
  )
}

features_html <- function(x) {
  # JupyterLab aligns the cells of tables on the right.
  cell <- function(content, tag = "td") {
    sprintf("<%s style=\"text-align: left;\">%s</%s>", tag, content, tag)
  }
  rows <- function(x) {
    extension <- vapply(
      extension_lines(x),
      function(line) paste0(html_icon(line$kind), html_parts(line$parts)),
      character(1)
    )
    paste0(
      "<tr>",
      cell(sprintf("<code>%s</code>", html_escape(x$name))),
      cell(html_escape(x$feature)),
      cell(html_package(x$package, x$version)),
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
    vapply(features_hints(x), html_line, character(1))
  )
}
