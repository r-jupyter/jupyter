# What the kernel knows about the current notebook: whether R runs in
# xeus-r, and what each frontend connection announced.
notebook_state <- function() {
  in_kernel <- hera::is_xeusr()
  list(
    in_kernel = in_kernel,
    announces = in_kernel &&
      hera::xeusr_has_capability("frontend_capabilities"),
    frontends = if (in_kernel) hera::frontend_capabilities() else list()
  )
}

# The versions of a capability's protocol that a connection announced.
announced_protocols <- function(announced, capability) {
  protocols <- unlist(announced[[capability]]$protocols)
  if (!is.numeric(protocols)) {
    return(integer())
  }
  sort(unique(as.integer(protocols)))
}

# The state of each feature, as columns added to features:
#
# - version: the version of its package, NA if it isn't installed or the
#   feature is the kernel's.
# - announced: the versions of the protocol that frontends announced, as
#   "1, 2", NA when none did.
# - connections: how many connections announced a version that R speaks.
# - status:
#   - "ok": R and at least one frontend speak a common protocol.
#   - "no_package": its R package isn't installed.
#   - "no_kernel": R doesn't run in xeus-r, so there is no frontend.
#   - "unknown": no frontend announced anything (yet).
#   - "no_extension": frontends announced, but not this capability.
#   - "protocol": frontends announced the capability, but not a version of
#     its protocol that R speaks.
feature_status <- function(features, state = notebook_state()) {
  n <- nrow(features)
  frontends <- state$frontends

  features$version <- vapply(
    features$package,
    function(package) {
      if (is.na(package)) NA_character_ else package_version_string(package)
    },
    character(1),
    USE.NAMES = FALSE
  )
  features$announced <- rep(NA_character_, n)
  features$connections <- rep(0L, n)
  features$status <- rep(NA_character_, n)

  for (i in seq_len(n)) {
    capability <- features$capability[[i]]
    speaks <- parse_protocols(features$protocols[[i]])
    per_connection <- lapply(frontends, announced_protocols, capability)
    announced <- sort(unique(unlist(per_connection, use.names = FALSE)))
    if (length(announced)) {
      features$announced[[i]] <- paste(announced, collapse = ", ")
    }
    features$connections[[i]] <- sum(vapply(
      per_connection,
      function(protocols) any(protocols %in% speaks),
      logical(1)
    ))

    features$status[[i]] <- if (
      !is.na(features$package[[i]]) && is.na(features$version[[i]])
    ) {
      "no_package"
    } else if (!state$in_kernel) {
      "no_kernel"
    } else if (length(frontends) == 0L) {
      "unknown"
    } else if (length(announced) == 0L) {
      "no_extension"
    } else if (features$connections[[i]] == 0L) {
      "protocol"
    } else {
      "ok"
    }
  }
  features
}

# Which side is behind, when R and the frontend speak no common protocol:
# "extension" when the extension only speaks older versions than R,
# "package" otherwise.
behind <- function(protocols, announced) {
  speaks <- parse_protocols(protocols)
  frontend <- parse_protocols(announced)
  if (max(frontend) < min(speaks)) "extension" else "package"
}

# Where R gets a feature from: its package and version, or the kernel.
feature_source <- function(package, version) {
  if (is.na(package)) {
    return("in xeus-r")
  }
  if (is.na(version)) package else paste(package, version)
}

# A line for each feature, with a symbol, for jupyter_sitrep() and the
# attach message.
feature_lines <- function(status, connections_total) {
  vapply(
    seq_len(nrow(status)),
    function(i) {
      row <- as.list(status[i, ])
      source <- feature_source(row$package, row$version)
      switch(
        row$status,
        ok = {
          partial <- if (row$connections < connections_total) {
            cli::format_inline(
              ", in {row$connections} of {connections_total} connections"
            )
          }
          paste0(
            cli::col_green(cli::symbol$tick),
            " ",
            row$feature,
            ": ",
            source,
            partial
          )
        },
        no_package = paste0(
          cli::col_red(cli::symbol$cross),
          " ",
          row$feature,
          ": the R package ",
          row$package,
          " is missing."
        ),
        no_kernel = paste0(
          cli::symbol$bullet,
          " ",
          row$feature,
          ": ",
          source
        ),
        unknown = paste0(
          cli::col_cyan(cli::symbol$info),
          " ",
          row$feature,
          ": ",
          source,
          ", the frontend is not known yet."
        ),
        no_extension = paste0(
          cli::col_red(cli::symbol$cross),
          " ",
          row$feature,
          ": the extension ",
          row$extension,
          " is missing."
        ),
        protocol = {
          r_side <- if (is.na(row$package)) "xeus-r" else row$package
          update <- if (behind(row$protocols, row$announced) == "extension") {
            row$extension
          } else {
            r_side
          }
          paste0(
            cli::col_red(cli::symbol$cross),
            " ",
            row$feature,
            ": ",
            row$extension,
            " speaks protocol ",
            row$announced,
            ", and ",
            r_side,
            " protocol ",
            row$protocols,
            ". Update ",
            update,
            "."
          )
        }
      )
    },
    character(1)
  )
}
