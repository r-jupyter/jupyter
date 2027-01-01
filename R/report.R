# Messages for people, written once and shown two ways: as text in a
# console, and as HTML in a notebook. A message is a list of parts: strings,
# and code() for names and commands, which HTML shows as code.

code <- function(x) structure(as.character(x), class = "jupyter_code")

is_code <- function(x) inherits(x, "jupyter_code")

# Code of this package that a click runs, where the frontend can: see
# html_code().
run_code <- function(x) {
  structure(
    as.character(x),
    run = paste0("jupyter::", x),
    class = "jupyter_code"
  )
}

# Code in HTML. jupyter.run makes the link, and only for a frontend that handles
# it. The code is qualified, as jupyter may not be attached.
html_code <- function(x) {
  html <- html_escape(x)
  run <- attr(x, "run")
  if (!is.null(run) && can_run_links()) {
    html <- as.character(jupyter.run::run_link(run, text = as.character(x)))
  }
  paste0("<code style=\"white-space: nowrap;\">", html, "</code>")
}

can_run_links <- function() {
  rlang::is_installed("jupyter.run") &&
    tryCatch(
      hera::frontend_has("r-jupyter.run", protocol = 1L),
      error = function(cnd) FALSE
    )
}

# A line: its kind, one of "ok", "error", "info" or "neutral", and its
# parts.
line <- function(kind, ...) {
  list(kind = kind, parts = rlang::list2(...))
}

text_parts <- function(parts) {
  paste(vapply(parts, as.character, character(1)), collapse = "")
}

html_escape <- function(x) {
  x <- gsub("&", "&amp;", x, fixed = TRUE)
  x <- gsub("<", "&lt;", x, fixed = TRUE)
  x <- gsub(">", "&gt;", x, fixed = TRUE)
  gsub("\"", "&quot;", x, fixed = TRUE)
}

html_parts <- function(parts) {
  paste(
    vapply(
      parts,
      function(part) {
        if (is_code(part)) {
          html_code(part)
        } else {
          html_escape(part)
        }
      },
      character(1)
    ),
    collapse = ""
  )
}

symbols <- function() {
  list(
    ok = cli::col_green(cli::symbol$tick),
    error = cli::col_red(cli::symbol$cross),
    info = cli::col_cyan(cli::symbol$info),
    neutral = cli::symbol$bullet
  )
}

text_line <- function(line) {
  paste(symbols()[[line$kind]], text_parts(line$parts))
}

# JupyterLab's theme colours, with fallbacks for other frontends.
html_colours <- c(
  ok = "var(--jp-success-color1, #388e3c)",
  error = "var(--jp-error-color1, #d32f2f)",
  info = "var(--jp-info-color1, #0288d1)",
  neutral = "var(--jp-ui-font-color2, #757575)"
)

# With U+FE0E, which asks for text: on macOS, JupyterLab's fonts would show
# them as emoji, which ignore the colour.
html_symbols <- c(
  ok = "\u2714\ufe0e",
  error = "\u2716\ufe0e",
  info = "\u2139\ufe0e",
  neutral = "\u2022"
)

# The symbol, and a space, so that copied text reads as the console's.
html_icon <- function(kind) {
  sprintf(
    "<span style=\"color: %s;\">%s</span> ",
    html_colours[[kind]],
    html_symbols[[kind]]
  )
}

# A package and its version, kept on one line: JupyterLab lets code wrap,
# so the code and the space after it are kept from breaking too.
html_package <- function(package, version) {
  sprintf(
    "<span style=\"white-space: nowrap;\"><code style=\"white-space: nowrap;\">%s</code>&nbsp;%s</span>",
    html_escape(package),
    ifelse(is.na(version), "not installed", html_escape(version))
  )
}

html_line <- function(line) {
  paste0("<div>", html_icon(line$kind), html_parts(line$parts), "</div>")
}

# A section title, as a rule in text no wider than 80 columns, so that it
# doesn't wrap in notebooks, whose width R doesn't know.
text_rule <- function(left = "", right = "") {
  cli::rule(left = left, right = right, width = min(80L, cli::console_width()))
}

html_heading <- function(title) {
  paste0(
    "<div style=\"font-weight: 600; margin-top: 0.6em;\">",
    html_escape(title),
    "</div>"
  )
}

html_muted <- function(x) {
  paste0(
    "<span style=\"color: var(--jp-ui-font-color2, #757575);\">",
    x,
    "</span>"
  )
}

# The whole report, in the notebook's own font rather than a console's.
html_report <- function(...) {
  paste0(
    "<div class=\"r-jupyter-report\" style=\"font-family: var(--jp-ui-font-family, sans-serif); ",
    "font-size: var(--jp-ui-font-size1, 13px); line-height: 1.6;\">",
    paste(c(...), collapse = ""),
    "</div>"
  )
}

html_pre <- function(lines) {
  paste0(
    "<pre style=\"margin: 0.2em 0 0.2em 1.4em; padding: 0.4em 0.6em; ",
    "background: var(--jp-layout-color2, #eee); border-radius: 2px;\">",
    html_escape(paste(lines, collapse = "\n")),
    "</pre>"
  )
}

# Whether the kernel can show rich output now.
can_display <- function() {
  hera::is_xeusr() && hera::xeusr_has_capability("display")
}

# The peacock of r-jupyter's avatar (github.com/r-jupyter/.github, avatar/),
# as a data URI: an image, which can't run code, even in a notebook that
# isn't trusted.
peacock_uri <- function() {
  if (is.null(the$peacock)) {
    path <- system.file("peacock.svg", package = "jupyter")
    svg <- paste(
      readLines(path, warn = FALSE, encoding = "UTF-8"),
      collapse = ""
    )
    the$peacock <- paste0(
      "data:image/svg+xml,",
      utils::URLencode(svg, reserved = TRUE)
    )
  }
  the$peacock
}

# As tall as four lines of the report, whose lines are 1.6em high.
html_peacock <- function(size = "6.4em") {
  sprintf(
    "<img src=\"%s\" alt=\"r-jupyter\" width=\"83\" height=\"83\" style=\"width: %s; height: %s; flex: none;\">",
    peacock_uri(),
    size,
    size
  )
}

# The peacock on the left, and the content on its right.
html_with_peacock <- function(...) {
  paste0(
    "<div style=\"display: flex; gap: 0.9em; align-items: center;\">",
    html_peacock(),
    "<div>",
    paste(c(...), collapse = ""),
    "</div></div>"
  )
}
