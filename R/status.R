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
# - version: the version of its package, NA if it isn't installed.
# - announced: the versions of the protocol that frontends announced, as
#   "1, 2", NA when none did.
# - connections: how many connections announced a version that R speaks.
# - status:
#   - "ok": R and at least one frontend speak a common protocol.
#   - "no_package": its R package isn't installed.
#   - "no_kernel": R doesn't run in xeus-r, so there is no frontend.
#   - "unknown": no frontend announced anything (yet).
#   - "no_extension": frontends announced, but not this capability.
#   - "optional": frontends announced, but not this capability, whose
#     extension is optional: the feature works without it.
#   - "protocol": frontends announced the capability, but not a version of
#     its protocol that R speaks.
feature_status <- function(features, state = notebook_state()) {
  n <- nrow(features)
  frontends <- state$frontends

  features$version <- vapply(
    features$package,
    package_version_string,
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

    features$status[[i]] <- if (is.na(features$version[[i]])) {
      "no_package"
    } else if (!state$in_kernel) {
      "no_kernel"
    } else if (length(frontends) == 0L) {
      "unknown"
    } else if (length(announced) == 0L) {
      if (features$required[[i]]) "no_extension" else "optional"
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

# Where R gets a feature from: its package and version.
feature_source <- function(package, version) {
  if (is.na(version)) list(code(package)) else list(code(package), " ", version)
}

# A line for each feature, for jupyter_sitrep() and the startup message.
feature_lines <- function(status, connections_total) {
  lapply(seq_len(nrow(status)), function(i) {
    feature_line(as.list(status[i, ]), connections_total)
  })
}

feature_line <- function(row, connections_total) {
  source <- feature_source(row$package, row$version)
  parts <- switch(
    row$status,
    ok = c(
      list("ok", paste0(row$feature, ": ")),
      source,
      list(
        " \u00b7 ",
        protocol_text(common_protocols(row$protocols, row$announced))
      ),
      if (row$connections < connections_total) {
        list(sprintf(
          ", in %d of %d connections",
          row$connections,
          connections_total
        ))
      }
    ),
    no_package = list(
      "error",
      paste0(row$feature, ": the R package "),
      code(row$package),
      " is missing."
    ),
    no_kernel = c(list("neutral", paste0(row$feature, ": ")), source),
    unknown = c(
      list("info", paste0(row$feature, ": ")),
      source,
      list(", the frontend is not known yet.")
    ),
    no_extension = list(
      "error",
      paste0(row$feature, ": the extension "),
      code(row$extension),
      " is missing."
    ),
    optional = c(
      list("ok", paste0(row$feature, ": ")),
      source,
      list(" \u00b7 without its optional extension ", code(row$extension))
    ),
    protocol = {
      update <- if (behind(row$protocols, row$announced) == "extension") {
        row$extension
      } else {
        row$package
      }
      # An optional extension that doesn't work leaves the feature working.
      list(
        if (row$required) "error" else "info",
        paste0(row$feature, ": "),
        code(row$extension),
        paste0(" speaks protocol ", row$announced, ", and "),
        code(row$package),
        paste0(" protocol ", row$protocols, ". Update "),
        code(update),
        "."
      )
    }
  )
  do.call(line, parts)
}

# The protocols that both sides speak, from the protocols columns.
common_protocols <- function(speaks, announced) {
  intersect(parse_protocols(speaks), parse_protocols(announced))
}

# "protocol 1", or "protocols 1, 2".
protocol_text <- function(protocols) {
  paste0(
    if (length(protocols) == 1L) "protocol " else "protocols ",
    paste(protocols, collapse = ", ")
  )
}

# One line per capability that a frontend connection announced, with its
# protocols, also those that no feature declares, and in how many
# connections when not in all.
frontend_lines <- function(state) {
  frontends <- state$frontends
  if (!state$in_kernel || length(frontends) == 0L) {
    return(list())
  }
  capabilities <- sort(unique(unlist(lapply(frontends, names))))
  lapply(capabilities, function(capability) {
    per_connection <- lapply(frontends, announced_protocols, capability)
    protocols <- sort(unique(unlist(per_connection, use.names = FALSE)))
    connections <- sum(lengths(per_connection) > 0L)
    parts <- list("neutral", code(capability), " ", protocol_text(protocols))
    if (connections < length(frontends)) {
      parts <- c(
        parts,
        sprintf(", in %d of %d connections", connections, length(frontends))
      )
    }
    do.call(line, parts)
  })
}
