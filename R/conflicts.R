#' Conflicts between the r-jupyter packages and others
#'
#' Lists the functions of the attached r-jupyter packages, core and
#' additional (see [setup()]), that another attached package masks, or that mask another package's. For example,
#' hera and IRdisplay both export `display()`. Use `pkg::fun()` to call the
#' one you mean.
#'
#' @returns A list, by function name, of the attached packages that export
#'   it, the one that R finds first first, with class `jupyter_conflicts`.
#'
#' @examples
#' jupyter_conflicts()
#' @export
jupyter_conflicts <- function() {
  attached <- sub("^package:", "", grep("^package:", search(), value = TRUE))
  features <- declared_features(package_descriptions(attached))
  find_conflicts(c(jupyter_packages(), additional_packages(features)))
}

# The conflicts of these packages with any attached package.
find_conflicts <- function(packages) {
  envs <- grep("^package:", search(), value = TRUE)
  ours <- paste0("package:", packages)
  # Only the exports of our packages: devtools::load_all() also puts its
  # own versions of base functions in the package's environment.
  objects <- lapply(envs, function(env) {
    names <- ls(env)
    if (env %in% ours) {
      names <- intersect(names, getNamespaceExports(sub("^package:", "", env)))
    }
    names
  })
  names <- unique(unlist(objects, use.names = FALSE))

  where <- lapply(names, function(name) {
    envs[vapply(objects, function(o) name %in% o, logical(1))]
  })
  names(where) <- names
  where <- where[lengths(where) > 1L]
  where <- where[vapply(where, function(e) any(e %in% ours), logical(1))]
  where <- where[vapply(
    names(where),
    function(name) is_conflict(name, where[[name]]),
    logical(1)
  )]

  structure(
    lapply(where, function(e) sub("^package:", "", e)),
    class = "jupyter_conflicts"
  )
}

# Whether the packages export different functions under the same name, and
# not the same function, reexported.
is_conflict <- function(name, envs) {
  objects <- lapply(envs, function(env) get(name, envir = as.environment(env)))
  objects <- objects[vapply(objects, is.function, logical(1))]
  length(objects) > 1L &&
    !all(vapply(objects[-1], identical, logical(1), objects[[1]]))
}

conflict_lines <- function(conflicts) {
  lapply(names(conflicts), function(name) {
    packages <- conflicts[[name]]
    masked <- lapply(paste0(packages[-1], "::", name, "()"), code)
    separated <- utils::head(
      unlist(lapply(masked, function(m) list(m, ", ")), recursive = FALSE),
      -1L
    )
    do.call(
      line,
      c(
        list("error", code(paste0(packages[[1]], "::", name, "()")), " masks "),
        separated
      )
    )
  })
}

conflicts_html <- function(conflicts) {
  if (length(conflicts) == 0L) {
    return(character())
  }
  vapply(conflict_lines(conflicts), html_line, character(1))
}

#' @export
format.jupyter_conflicts <- function(x, ...) {
  if (length(x) == 0L) {
    return(character())
  }
  c(
    text_rule(left = "Conflicts", right = "jupyter_conflicts()"),
    vapply(conflict_lines(x), text_line, character(1))
  )
}

#' @export
print.jupyter_conflicts <- function(x, ...) {
  cli::cat_line(format(x))
  invisible(x)
}
