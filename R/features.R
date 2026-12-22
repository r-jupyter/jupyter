# A feature is what a notebook can do with r-jupyter, such as notifications.
# R sends it, through a package, and a frontend extension shows it. The
# extension announces a capability through jupyterlab-frontend-capabilities,
# with the versions of its protocol, and the kernel receives the
# announcement (see hera::frontend_has()).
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
# separated by commas. An extension is required unless the package says
# otherwise, for a feature that works without it, and that its extension
# only adds to:
#
#   Config/jupyter/extension-required: false
#
# A feature that is more than attaching its package names the exported
# function that turns it on, for setup("progress"), or with a setting, its
# first argument, for setup(progress = "notifications"):
#
#   Config/jupyter/setup: use_progress

feature_fields <- c(
  feature = "Config/jupyter/feature",
  capability = "Config/jupyter/capability",
  protocols = "Config/jupyter/protocols",
  extension = "Config/jupyter/extension",
  required = "Config/jupyter/extension-required",
  setup = "Config/jupyter/setup"
)

# A data frame of features, with a row for each. protocols is a string, such
# as "1, 2"; required, whether the feature needs its extension; setup, the
# function that turns it on, or NA.
new_features <- function(
  feature = character(),
  package = character(),
  capability = character(),
  protocols = character(),
  extension = character(),
  required = TRUE,
  setup = NA_character_
) {
  feature <- as.character(feature)
  data.frame(
    feature = feature,
    package = as.character(package),
    capability = as.character(capability),
    protocols = as.character(protocols),
    extension = as.character(extension),
    required = rep_len(as.logical(required), length(feature)),
    setup = rep_len(as.character(setup), length(feature))
  )
}

# Whether an extension is required, from Config/jupyter/extension-required:
# unless it says false or no.
parse_required <- function(required) {
  is.na(required) | !tolower(trimws(required)) %in% c("false", "no")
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
  # Descriptions may have been read without the optional fields.
  optional <- function(field) {
    if (feature_fields[[field]] %in% names(descriptions)) {
      get(field)
    } else {
      rep(NA_character_, length(feature))
    }
  }
  required <- optional("required")
  setup <- optional("setup")

  valid <- !is.na(feature) &
    !is.na(capability) &
    !is.na(extension) &
    vapply(protocols, function(p) length(parse_protocols(p)) > 0L, logical(1))

  new_features(
    feature = trimws(feature[valid]),
    package = as.character(descriptions$Package)[valid],
    capability = trimws(capability[valid]),
    protocols = protocols[valid],
    extension = trimws(extension[valid]),
    required = parse_required(required[valid]),
    setup = trimws(setup[valid])
  )
}

# The features to check: those declared by the core packages, or with
# installed = TRUE by every installed package. Sorted by feature.
package_features <- function(installed = FALSE) {
  descriptions <- package_descriptions(if (!installed) core)
  features <- declared_features(descriptions)
  features <- features[!duplicated(features$capability), ]
  features <- features[order(features$feature), ]
  rownames(features) <- NULL
  features
}
