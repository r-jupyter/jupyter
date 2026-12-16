#' Conflicts between the r-jupyter packages and others
#'
#' Lists the functions of the attached r-jupyter packages that another
#' attached package masks, or that mask another package's. For example,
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
  envs <- grep("^package:", search(), value = TRUE)
  ours <- paste0("package:", jupyter_packages())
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
  vapply(
    names(conflicts),
    function(name) {
      packages <- conflicts[[name]]
      masked <- paste0(packages[-1], "::", name, "()")
      paste0(
        cli::col_red(cli::symbol$cross),
        " ",
        packages[[1]],
        "::",
        name,
        "() masks ",
        paste(masked, collapse = ", ")
      )
    },
    character(1),
    USE.NAMES = FALSE
  )
}

#' @export
format.jupyter_conflicts <- function(x, ...) {
  if (length(x) == 0L) {
    return(character())
  }
  c(
    cli::rule(left = "Conflicts", right = "jupyter_conflicts()"),
    conflict_lines(x)
  )
}

#' @export
print.jupyter_conflicts <- function(x, ...) {
  cli::cat_line(format(x))
  invisible(x)
}
