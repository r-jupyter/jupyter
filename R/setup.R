#' Set up a notebook for Jupyter
#'
#' @description
#' `setup()` attaches the core r-jupyter packages, as `library(jupyter)`
#' does, and the additional packages you ask for. It then says what works in
#' the notebook, the core features apart from the additional ones, and which
#' installed packages offer more.
#'
#' Use it in the first cell of a notebook, without attaching jupyter before:
#'
#' ```r
#' jupyter::setup("conflicted")
#' ```
#'
#' @details
#' An additional package is any installed package that declares the feature
#' it provides in its DESCRIPTION, as [jupyter_sitrep()] describes. Those
#' already attached, with `library()`, are reported too.
#'
#' `setup()` never installs packages. It stops before it attaches anything
#' when it doesn't find a package.
#'
#' Tools that look for the packages a notebook uses, such as renv, may not
#' see those given to `setup()`. Attach them with `library()` if you rely on
#' such a tool.
#'
#' @param packages A character vector of additional packages to attach, by
#'   the capability they declare: `"conflicted"` is the package that declares
#'   `r-jupyter.conflicted`, jupyter.conflicted. The `r-jupyter.` prefix is
#'   optional. The names of packages work too.
#' @param all Whether to attach every installed package that declares a
#'   feature. The same notebook may then attach other packages on another
#'   computer.
#' @param quiet Whether to attach the packages without the report. By
#'   default, the report shows, unless the `jupyter.quiet` option is `TRUE`.
#' @returns The names of the attached packages, core and additional,
#'   invisibly.
#'
#' @seealso [jupyter_capabilities()] for what `packages` can be, and
#'   [jupyter_sitrep()] for the details of each feature, and how to
#'   install what is missing.
#'
#' @examplesIf interactive()
#' jupyter::setup()
#' jupyter::setup("conflicted")
#' jupyter::setup(quiet = TRUE)
#' @export
setup <- function(
  packages = character(),
  all = FALSE,
  quiet = getOption("jupyter.quiet", FALSE)
) {
  if (!is.character(packages) || anyNA(packages)) {
    cli::cli_abort(
      "{.arg packages} must be a character vector, without missing values."
    )
  }
  if (!rlang::is_bool(all)) {
    cli::cli_abort("{.arg all} must be `TRUE` or `FALSE`.")
  }
  if (!rlang::is_bool(quiet)) {
    cli::cli_abort("{.arg quiet} must be `TRUE` or `FALSE`.")
  }

  features <- jupyter_features(installed = TRUE)
  candidates <- additional_packages(features)
  wanted <- find_packages(packages, features)
  if (all) {
    wanted <- union(wanted, candidates)
  }

  # library(jupyter) reports too: here, setup() does, once.
  the$in_setup <- TRUE
  on.exit(the$in_setup <- FALSE)
  attach_packages(c("jupyter", core, wanted))

  attached <- is_attached(candidates)
  additional <- candidates[attached]
  if (!quiet) {
    inform_startup(new_startup(
      c(core, additional),
      features = features[
        is_core(features$package) | features$package %in% additional,
      ],
      available = features[features$package %in% candidates[!attached], ]
    ))
  }
  invisible(c(core, additional))
}

# Whether features are core: those of the kernel itself, whose package is
# NA, and of the core packages.
is_core <- function(package) {
  is.na(package) | package %in% core
}

# The packages of features that aren't core.
additional_packages <- function(features) {
  unique(features$package[!is_core(features$package)])
}

# The names of capabilities for setup(), without r-jupyter's prefix.
short_names <- function(capabilities) {
  sub("^r-jupyter[.]", "", capabilities)
}

# The additional packages that the user asks for, by the capability of their
# feature, with or without r-jupyter's prefix, or by their own name. Core
# packages are always attached: naming them is fine.
find_packages <- function(packages, features, call = rlang::caller_env()) {
  packages <- packages[!packages %in% c("jupyter", core)]
  index <- match(packages, features$capability)
  index <- ifelse(
    is.na(index),
    match(packages, short_names(features$capability)),
    index
  )
  index <- ifelse(is.na(index), match(packages, features$package), index)

  missing <- packages[is.na(index)]
  if (length(missing)) {
    available <- features[!is_core(features$package), ]
    names <- short_names(available$capability)
    prefixed <- paste0("jupyter.", sub("^(r-)?jupyter[.]", "", missing))
    install <- pak_call(paste0("r-jupyter/", prefixed))
    cli::cli_abort(
      c(
        "Can't find {cli::qty(missing)}{?a package/packages} with a Jupyter feature for {.val {missing}}.",
        i = if (length(names)) {
          "Available: {.val {names}}. See {.code jupyter::jupyter_capabilities()}."
        },
        i = "Install r-jupyter packages with {.code {install}}.",
        i = "Attach packages without a Jupyter feature with {.fn library}."
      ),
      call = call
    )
  }
  found <- features$package[index]
  unique(found[!is_core(found)])
}

pak_call <- function(packages) {
  paste0("pak::pak(", character_code(packages), ")")
}

# The code of a character vector: "a", or c("a", "b").
character_code <- function(x) {
  quoted <- encodeString(x, quote = "\"")
  if (length(quoted) == 1L) {
    quoted
  } else {
    paste0("c(", paste(quoted, collapse = ", "), ")")
  }
}
