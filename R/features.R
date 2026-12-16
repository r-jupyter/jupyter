# A feature is what a notebook can do with r-jupyter, such as notifications.
# R sends it, through a package or the kernel itself, and a frontend
# extension shows it. The extension announces a capability through
# jupyterlab-frontend-capabilities, with the versions of its protocol, and
# the kernel receives the announcement (see hera::frontend_has()).
#
# A package declares the feature it provides in its DESCRIPTION, so any
# package can join without a change to jupyter:
#
#   Config/jupyter/feature: Status bar
#   Config/jupyter/capability: r-jupyter.statusbar
#   Config/jupyter/protocols: 1
#   Config/jupyter/extension: jupyterlab-r-statusbar
#
# protocols lists the versions of the protocol that the package speaks,
# separated by commas.

feature_fields <- c(
  feature = "Config/jupyter/feature",
  capability = "Config/jupyter/capability",
  protocols = "Config/jupyter/protocols",
  extension = "Config/jupyter/extension"
)

# A data frame of features, with a row for each. package is NA for a
# feature of the kernel itself, and protocols is a string, such as "1, 2".
new_features <- function(
  feature = character(),
  package = character(),
  capability = character(),
  protocols = character(),
  extension = character()
) {
  data.frame(
    feature = as.character(feature),
    package = as.character(package),
    capability = as.character(capability),
    protocols = as.character(protocols),
    extension = as.character(extension)
  )
}

# The features that jupyter declares: those of the kernel itself, which no
# R package provides, and those of the core packages until they declare
# them. A declaration by a package replaces these.
#
# jupyter.htmlwidgets joins jupyter, as a core package with its feature,
# once it implements its new design (r-jupyter/roadmap#14).
builtin_features <- function() {
  new_features(
    feature = c("Errors", "Notifications", "Status bar"),
    package = c(NA, "jupyter.notifications", "jupyter.statusbar"),
    capability = c(
      "r-jupyter.errors",
      "r-jupyter.notifications",
      "r-jupyter.statusbar"
    ),
    protocols = c("1", "1", "1"),
    extension = c(
      "jupyterlab-r-errors",
      "jupyterlab-r-notifications",
      "jupyterlab-r-statusbar"
    )
  )
}

# The versions of a protocol, from a string such as "1, 2": the integers it
# lists, without the rest.
parse_protocols <- function(protocols) {
  if (is.na(protocols)) {
    return(integer())
  }
  parts <- trimws(strsplit(protocols, ",", fixed = TRUE)[[1]])
  versions <- suppressWarnings(as.integer(parts))
  versions[!is.na(versions) & versions > 0L & parts == versions]
}

# The DESCRIPTION fields that matter to features, as a data frame with a
# row for each package: Package, Version and the feature fields, NA when a
# package doesn't have them.
#
# With packages, only these, from the installed packages. Otherwise every
# installed package: this reads every DESCRIPTION, so it is for
# jupyter_sitrep(), not for library(jupyter).
package_descriptions <- function(packages = NULL) {
  columns <- c("Package", "Version", unname(feature_fields))

  if (is.null(packages)) {
    installed <- utils::installed.packages(fields = unname(feature_fields))
    installed <- installed[!duplicated(installed[, "Package"]), , drop = FALSE]
    out <- as.data.frame(installed[, columns, drop = FALSE])
    rownames(out) <- NULL
    return(out)
  }

  rows <- lapply(packages, function(package) {
    description <- suppressWarnings(
      utils::packageDescription(package, fields = columns, drop = FALSE)
    )
    if (!is.list(description)) {
      return(NULL)
    }
    list2DF(lapply(stats::setNames(columns, columns), function(field) {
      value <- description[[field]]
      if (is.null(value)) NA_character_ else as.character(value)
    }))
  })
  rows <- rows[!vapply(rows, is.null, logical(1))]
  if (length(rows) == 0L) {
    out <- as.data.frame(matrix(character(), 0L, length(columns)))
    names(out) <- columns
    return(out)
  }
  do.call(rbind, rows)
}

# The features that packages declare in their DESCRIPTION. A declaration
# without a feature, capability, extension or valid protocol is ignored.
declared_features <- function(descriptions) {
  get <- function(field) as.character(descriptions[[feature_fields[[field]]]])
  feature <- get("feature")
  capability <- get("capability")
  protocols <- get("protocols")
  extension <- get("extension")

  valid <- !is.na(feature) &
    !is.na(capability) &
    !is.na(extension) &
    vapply(protocols, function(p) length(parse_protocols(p)) > 0L, logical(1))

  new_features(
    feature = trimws(feature[valid]),
    package = as.character(descriptions$Package)[valid],
    capability = trimws(capability[valid]),
    protocols = protocols[valid],
    extension = trimws(extension[valid])
  )
}

# The features to check: those declared by the core packages, or with
# installed = TRUE by every installed package, and jupyter's own. Sorted by
# feature.
jupyter_features <- function(installed = FALSE) {
  descriptions <- package_descriptions(if (!installed) core)
  declared <- declared_features(descriptions)
  builtin <- builtin_features()
  builtin <- builtin[!builtin$capability %in% declared$capability, ]
  declared <- declared[!duplicated(declared$capability), ]

  features <- rbind(builtin, declared)
  features <- features[order(features$feature), ]
  rownames(features) <- NULL
  features
}
