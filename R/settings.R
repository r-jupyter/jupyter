#' JupyterLab settings, from R
#'
#' @description
#' Extensions of JupyterLab have settings, which users change in its Settings
#' Editor and which are kept between sessions. These functions give R the
#' settings of the extensions that share them with kernels:
#'
#' * `settings_get()` returns the effective settings of a plugin: the user's,
#'   and the extension's defaults for the others.
#' * `settings_observe()` calls a function when they change.
#' * `settings_set()` changes a setting **for good**, as the Settings Editor
#'   does, and `settings_reset()` goes back to its default. These are the only
#'   functions that change the user's settings.
#'
#' To let a setting drive an R option, see [settings_bind()].
#'
#' @details
#' An extension owns its settings: it declares them, their defaults and what
#' they accept, in the JSON schema that JupyterLab makes its Settings Editor
#' from. It shares them with kernels by saying so in that schema:
#'
#' ```json
#' "r-jupyter.settings": true
#' ```
#'
#' The settings of other extensions stay out of reach: they may hold secrets,
#' and a kernel may run on another computer.
#'
#' The frontend shares settings through the
#' [jupyterlab-frontend-capabilities](https://github.com/r-jupyter/jupyterlab-frontend-capabilities)
#' extension, when it connects to the kernel, and again when they change.
#' Without it, as in a terminal or a headless run, there are no settings:
#' `settings_get()` returns `default`, and observers aren't called.
#'
#' R hears from the frontend between cells only:
#'
#' * A setting changed while a cell runs reaches R once it has ended.
#' * `settings_set()` and `settings_reset()` ask, and don't wait: in the same
#'   cell, `settings_get()` still returns the previous value. When the frontend
#'   refuses, as for a value that the extension doesn't accept, it says so in a
#'   notification, and the kernel's log has the reason.
#'
#' When several browser pages are connected to the kernel, the latest change
#' wins.
#'
#' @param plugin The id of a JupyterLab plugin, a string, such as
#'   `"@r-jupyter/jupyterlab-progress:plugin"`.
#' @param key The name of a setting, a string. For `settings_get()`, `NULL`
#'   gives all the settings of the plugin.
#' @param default What to return when the frontend didn't share the setting.
#' @param value The new value. It is sent as JSON: a vector of length one is
#'   a single value, and a list, or [I()], makes it an array.
#' @param callback A function of the settings of the plugin, a named list as
#'   `settings_get(plugin)` returns. It is called between cells, when at least
#'   one has changed. An error in it goes to the kernel's log.
#'
#' @returns
#' * `settings_get()`: the value of the setting, from JSON: an array is a
#'   vector, or a list, and an object is a named list. Without a `key`, a
#'   named list.
#' * `settings_set()` and `settings_reset()`: `NULL`, invisibly.
#' * `settings_observe()`: a function without arguments that stops the
#'   observer, invisibly.
#'
#' @examples
#' settings_get("@r-jupyter/jupyterlab-progress:plugin", "display")
#'
#' stop_observing <- settings_observe(
#'   "@r-jupyter/jupyterlab-progress:plugin",
#'   function(settings) message("Progress shows in: ", settings$display)
#' )
#' stop_observing()
#'
#' \dontrun{
#' # Changes the user's settings, in every notebook
#' settings_set("@r-jupyter/jupyterlab-progress:plugin", "display", "statusbar")
#' settings_reset("@r-jupyter/jupyterlab-progress:plugin", "display")
#' }
#'
#' @name settings
NULL

# The protocol is documented with the extension, in the PROTOCOL.md of
# jupyterlab-frontend-capabilities. Settings come with what the frontend
# announces: the kernel has them before the first cell runs, and nothing waits.
# Changes go the other way, each on a comm of its own.
settings_target <- "r-jupyter.settings"
settings_protocol_version <- 1L

#' @rdname settings
#' @export
settings_get <- function(plugin, key = NULL, default = NULL) {
  check_string(plugin)
  if (!is.null(key)) {
    check_string(key)
  }
  settings <- the$settings[[plugin]]
  value <- if (is.null(key)) settings else settings[[key]]
  if (is.null(value)) default else value
}

#' @rdname settings
#' @export
settings_set <- function(plugin, key, value) {
  check_string(plugin)
  check_string(key)
  if (is.null(value)) {
    cli::cli_abort(c(
      "{.arg value} can't be {.code NULL}.",
      i = "Go back to the default with {.fn settings_reset}."
    ))
  }
  settings_request(
    list(method = "set", plugin = plugin, key = key, value = value)
  )
}

#' @rdname settings
#' @export
settings_reset <- function(plugin, key) {
  check_string(plugin)
  check_string(key)
  settings_request(list(method = "reset", plugin = plugin, key = key))
}

#' @rdname settings
#' @export
settings_observe <- function(plugin, callback) {
  check_string(plugin)
  if (!is.function(callback)) {
    cli::cli_abort(
      "{.arg callback} must be a function, not {.obj_type_friendly {callback}}."
    )
  }
  the$observer_count <- the$observer_count + 1L
  id <- sprintf("%08d", the$observer_count)
  the$observers[[id]] <- list(plugin = plugin, callback = callback)
  invisible(function() {
    the$observers[[id]] <- NULL
    invisible(NULL)
  })
}

#' Let a JupyterLab setting drive an R option
#'
#' @description
#' `settings_bind()` gives an R option the value of a JupyterLab setting, now
#' and each time the user changes the setting. It is for packages: the user
#' chooses once, in JupyterLab's Settings Editor, and the package reads an
#' ordinary option, which works everywhere.
#'
#' What the user or the notebook sets with [options()] comes first, and stays
#' in the session: it never changes the setting, and the setting no longer
#' changes it.
#'
#' @details
#' The option follows the setting as long as it has the value that the setting
#' gave it. So:
#'
#' * An option that is already set, as in an `.Rprofile`, is left alone.
#' * `options(x = value)` detaches the option from the setting, until the
#'   kernel restarts.
#' * `options(x = NULL)` lets go of that choice: the option takes the setting's
#'   value the next time it changes, or when `settings_bind()` is called again.
#'
#' Without a frontend that shares the setting, the option is left as it is:
#' give [getOption()] a default.
#'
#' A package calls it when its feature is turned on, as in the function that its
#' `Config/jupyter/setup` field names (see [setup()]), and can only suggest
#' jupyter:
#'
#' ```r
#' if (rlang::is_installed("jupyter")) {
#'   jupyter::settings_bind(
#'     "@r-jupyter/jupyterlab-progress:plugin",
#'     "display",
#'     option = "jupyter.progress.display"
#'   )
#' }
#' ```
#'
#' Binding the same option again replaces what it was bound to.
#'
#' @inheritParams settings
#' @param key The name of a setting, a string.
#' @param option The name of an R option, a string.
#'
#' @returns A function without arguments that unbinds the option, which keeps
#'   its value, invisibly.
#'
#' @seealso [settings_get()] and [settings_set()] for the settings themselves.
#'
#' @examples
#' unbind <- settings_bind(
#'   "@r-jupyter/jupyterlab-progress:plugin",
#'   "display",
#'   option = "jupyter.progress.display"
#' )
#' getOption("jupyter.progress.display", "cell")
#' unbind()
#' @export
settings_bind <- function(plugin, key, option) {
  check_string(plugin)
  check_string(key)
  check_string(option)

  binding <- list(
    plugin = plugin,
    key = key,
    # Kept from a previous binding, so that the option still follows.
    given = the$bindings[[option]]$given
  )
  the$bindings[[option]] <- binding
  settings_apply(option)

  invisible(function() {
    current <- the$bindings[[option]]
    if (identical(current[c("plugin", "key")], binding[c("plugin", "key")])) {
      the$bindings[[option]] <- NULL
    }
    invisible(NULL)
  })
}

# Gives a bound option the value of its setting, unless the session chose
# another one: the option then has a value that isn't the one given last.
settings_apply <- function(option) {
  binding <- the$bindings[[option]]
  value <- settings_get(binding$plugin, binding$key)
  current <- getOption(option)
  if (
    is.null(value) ||
      !(is.null(current) || identical(current, binding$given))
  ) {
    return(invisible())
  }
  options(stats::setNames(list(value), option))
  the$bindings[[option]]$given <- value
  invisible()
}

# Follows the announcements, from when the package is loaded. Outside a kernel,
# or in one that doesn't receive them, hera makes it a no-op.
settings_start <- function() {
  settings_stop()
  the$stop_settings <- hera::frontend_on_announce(settings_announced)
  frontends <- hera::frontend_capabilities()
  for (connection in names(frontends)) {
    settings_announced(frontends[[connection]], connection)
  }
  invisible()
}

settings_stop <- function() {
  if (!is.null(the$stop_settings)) {
    the$stop_settings()
  }
  the$stop_settings <- NULL
  # The effective settings, by plugin, and what each connection announced.
  the$settings <- list()
  the$announced <- list()
  the$observers <- list()
  the$observer_count <- 0L
  the$bindings <- list()
  # The comms of requests, until they are answered: the kernel drops a comm
  # that R doesn't refer to.
  the$requests <- list()
  invisible()
}

# Called with what a connection announces, each time it does: also when
# something else than settings changed.
settings_announced <- function(capabilities, connection) {
  capability <- capabilities[[settings_target]]
  if (!settings_protocol_version %in% unlist(capability$protocols)) {
    return(invisible())
  }
  new <- as.list(capability$settings)
  old <- the$announced[[connection]]
  # Forget the connections that went away.
  the$announced <- the$announced[
    names(the$announced) %in% names(hera::frontend_capabilities())
  ]
  the$announced[[connection]] <- new

  # What this connection says again isn't a change: another page may have
  # changed the setting since, which this one doesn't know.
  changed <- Filter(
    function(plugin) {
      !identical(new[[plugin]], old[[plugin]]) &&
        !identical(new[[plugin]], the$settings[[plugin]])
    },
    names(new)
  )
  the$settings[changed] <- new[changed]

  for (option in names(the$bindings)) {
    if (the$bindings[[option]]$plugin %in% changed) {
      settings_apply(option)
    }
  }
  # After the options, which observers may read.
  for (observer in the$observers) {
    if (observer$plugin %in% changed) {
      settings_notify(observer)
    }
  }
  invisible()
}

settings_notify <- function(observer) {
  tryCatch(
    observer$callback(the$settings[[observer$plugin]]),
    error = function(cnd) {
      hera::xeusr_log(
        "An observer of the settings of {.val {observer$plugin}} failed: {conditionMessage(cnd)}",
        level = "error"
      )
    }
  )
}

# Asks the frontend to change a setting. It answers by closing the comm. Every
# page connected to the kernel does the same change.
settings_request <- function(request, call = rlang::caller_env()) {
  if (!hera::frontend_has(settings_target, settings_protocol_version)) {
    cli::cli_abort(
      c(
        "No frontend shares its settings with this kernel.",
        i = "JupyterLab does with the {.pkg jupyterlab-frontend-capabilities} extension, once it is connected."
      ),
      call = call
    )
  }
  if (is.null(the$settings[[request$plugin]])) {
    cli::cli_abort(
      c(
        "{.val {request$plugin}} doesn't share its settings with kernels.",
        i = if (length(the$settings)) {
          "These plugins do: {.val {names(the$settings)}}."
        }
      ),
      call = call
    )
  }

  comm <- hera::comm_new(settings_target, description = "settings")
  the$requests[[comm$id]] <- comm
  comm$on_close(function(message) {
    the$requests[[comm$id]] <- NULL
    reply <- message$content$data
    if (identical(reply$status, "error")) {
      hera::xeusr_log(
        "The frontend didn't change {.val {request$key}} of {.val {request$plugin}}: {reply$message %||% reply$reason}",
        level = "warning"
      )
    }
  })
  comm$open(data = c(list(version = settings_protocol_version), request))
  invisible(NULL)
}

check_string <- function(
  x,
  arg = rlang::caller_arg(x),
  call = rlang::caller_env()
) {
  if (!rlang::is_string(x) || !nzchar(x)) {
    cli::cli_abort(
      "{.arg {arg}} must be a single non-empty string, not {.obj_type_friendly {x}}.",
      call = call
    )
  }
}
