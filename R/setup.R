#' Set up a notebook for Jupyter
#'
#' @description
#' `setup()` attaches the core r-jupyter packages, as `library(jupyter)`
#' does, and turns on the additional features you ask for. It then says what works in
#' the notebook, the core features apart from the additional ones, and which
#' installed packages offer more.
#'
#' Use it in the first cell of a notebook, without attaching jupyter before:
#'
#' ```r
#' jupyter::setup("conflicted")
#' ```
#'
#' A feature can take a setting, by name. Its package documents it:
#'
#' ```r
#' jupyter::setup("conflicted", progress = "notifications")
#' ```
#'
#' @details
#' Turning a feature on attaches its package, and for a package that says how,
#' with the `Config/jupyter/setup` field of its DESCRIPTION, calls its
#' function: `setup("progress")` calls `jupyter.progress::use_progress()`, and
#' `setup(progress = "notifications")` calls
#' `jupyter.progress::use_progress("notifications")`. `library()` only attaches
#' packages.
#'
#' An additional package is any installed package that declares the feature
#' it provides in its DESCRIPTION, as [jupyter_sitrep()] describes. Those
#' already attached, with `library()`, are reported too.
#'
#' `setup()` never installs packages. It stops before it attaches anything
#' when it doesn't find a package, or for a setting that a feature doesn't
#' take.
#'
#' Tools that look for the packages a notebook uses, such as renv, may not
#' see those given to `setup()`. Attach them with `library()` if you rely on
#' such a tool.
#'
#' @param ... <[`dynamic-dots`][rlang::dyn-dots]> Additional features to turn on: their names, as strings or
#'   character vectors, or arguments with their names, and the setting of each.
#'   A name is the capability that a package declares: `"conflicted"` is
#'   `r-jupyter.conflicted`, which jupyter.conflicted declares. The
#'   `r-jupyter.` prefix is optional. The names of packages work too. `!!!`
#'   splices a list of features, with their settings.
#' @param all Whether to turn on every feature of the installed packages. The
#'   same notebook may then attach other packages on another computer.
#' @param quiet Whether to attach the packages without the report. By
#'   default, the report shows, unless the `jupyter.quiet` option is `TRUE`.
#' @returns The names of the attached packages, core and additional,
#'   invisibly.
#'
#' @seealso [features()] for the features there are, and
#'   [jupyter_sitrep()] for the details of each feature, and how to
#'   install what is missing.
#'
#' @examplesIf interactive()
#' jupyter::setup()
#' jupyter::setup("conflicted")
#' jupyter::setup(progress = "notifications")
#'
#' # Features and settings kept in a list
#' features <- list("conflicted", progress = "notifications")
#' jupyter::setup(!!!features)
#'
#' jupyter::setup(quiet = TRUE)
#' @export
setup <- function(
  ...,
  all = FALSE,
  quiet = getOption("jupyter.quiet", FALSE)
) {
  asked <- asked_features(rlang::list2(...))
  if (!rlang::is_bool(all)) {
    cli::cli_abort("{.arg all} must be `TRUE` or `FALSE`.")
  }
  if (!rlang::is_bool(quiet)) {
    cli::cli_abort("{.arg quiet} must be `TRUE` or `FALSE`.")
  }

  features <- package_features(installed = TRUE)
  candidates <- additional_packages(features)
  wanted <- find_packages(asked$names, features)
  if (all) {
    wanted <- union(wanted, candidates)
  }
  calls <- setup_calls(asked, wanted, features)

  # library(jupyter) reports too: here, setup() does, once.
  the$in_setup <- TRUE
  on.exit(the$in_setup <- FALSE)
  attach_packages(c("jupyter", core, wanted))
  for (call in calls) {
    call()
  }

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

# What setup() is asked for: the names of features, from unnamed character
# vectors and from the names of the others, and the settings of the latter, by
# name.
asked_features <- function(args, call = rlang::caller_env()) {
  named <- rlang::names2(args) != ""
  unnamed <- args[!named]
  valid <- vapply(unnamed, function(x) is.character(x) && !anyNA(x), NA)
  if (!all(valid)) {
    cli::cli_abort(
      c(
        "Unnamed arguments must be names of features, as strings.",
        i = "Give a feature a setting by name: {.code setup(feature = setting)}."
      ),
      call = call
    )
  }
  names <- c(as.character(unlist(unnamed)), names(args)[named])
  settings <- args[named]
  list(names = unique(names), settings = settings)
}

# The calls that turn features on, after their packages are attached: the
# functions that the packages declare, with the setting asked for, if any.
setup_calls <- function(asked, wanted, features, call = rlang::caller_env()) {
  rows <- match_features(names(asked$settings), features)
  # By row: a feature has several names.
  repeated <- names(asked$settings)[duplicated(rows)]
  if (length(repeated)) {
    cli::cli_abort("{.val {repeated}} has several settings.", call = call)
  }
  without <- is.na(features$setup[rows])
  if (any(without)) {
    cli::cli_abort(
      c(
        "{.val {names(asked$settings)[without]}} {?doesn't/don't} take a setting.",
        i = "Use {.code {paste0('setup(', character_code(names(asked$settings)[without]), ')')}}."
      ),
      call = call
    )
  }

  on <- which(!is.na(features$setup) & features$package %in% wanted)
  lapply(union(rows, on), function(row) {
    package <- features$package[[row]]
    fun <- features$setup[[row]]
    setting <- asked$settings[rows == row]
    function() do.call(setup_function(package, fun), unname(setting))
  })
}

# The function of a package that turns its feature on.
setup_function <- function(package, fun) {
  getExportedValue(package, fun)
}

# Whether features are core: those of the core packages.
is_core <- function(package) {
  package %in% core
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
  index <- match_features(packages, features)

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
          "Available: {.val {names}}. See {.code jupyter::features()}."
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

# The rows of features by name: their capability, with or without r-jupyter's
# prefix, or their package. NA for those there aren't.
match_features <- function(names, features) {
  index <- match(names, features$capability)
  index <- ifelse(
    is.na(index),
    match(names, short_names(features$capability)),
    index
  )
  as.integer(ifelse(is.na(index), match(names, features$package), index))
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
