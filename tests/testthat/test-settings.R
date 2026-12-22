test_that("settings are those that the frontend shares", {
  kernel <- local_settings_kernel()
  expect_null(settings_get(progress_plugin, "display"))
  expect_identical(settings_get(progress_plugin, "display", "cell"), "cell")

  share(kernel, "statusbar", delays = 1:3)
  expect_identical(settings_get(progress_plugin, "display"), "statusbar")
  expect_identical(
    settings_get(progress_plugin),
    list(display = "statusbar", delays = 1:3)
  )
  expect_null(settings_get(progress_plugin, "nope"))
  expect_null(settings_get("acme:plugin"))
  expect_identical(settings_get("acme:plugin", default = list()), list())
})

test_that("settings announced before jupyter is loaded are there", {
  kernel <- hera::local_mock_kernel()
  share(kernel, "statusbar")
  settings_start()
  withr::defer(settings_stop())
  expect_identical(settings_get(progress_plugin, "display"), "statusbar")
})

test_that("there are no settings without a kernel, or without the protocol", {
  settings_start()
  withr::defer(settings_stop())
  withr::local_options(jupyter.test = NULL)
  expect_null(settings_get(progress_plugin, "display"))
  settings_bind(progress_plugin, "display", "jupyter.test")
  expect_null(getOption("jupyter.test"))
  expect_snapshot(error = TRUE, {
    settings_set(progress_plugin, "display", "cell")
  })

  kernel <- local_settings_kernel()
  announce(kernel)
  announce(
    kernel,
    "r-jupyter.settings" = list(
      protocols = 2L,
      settings = stats::setNames(list(list(display = "x")), progress_plugin)
    )
  )
  expect_null(settings_get(progress_plugin, "display"))
})

test_that("observers hear of the changes to their plugin", {
  kernel <- local_settings_kernel()
  page <- share(kernel, others = list("acme:plugin" = list(a = 1L)))
  seen <- list()
  stop <- settings_observe(progress_plugin, function(settings) {
    seen <<- c(seen, settings$display)
  })
  # Nothing changed, or not for this plugin.
  share(kernel, connection = page, others = list("acme:plugin" = list(a = 1L)))
  share(kernel, connection = page, others = list("acme:plugin" = list(a = 2L)))
  expect_length(seen, 0L)

  share(kernel, "statusbar", connection = page)
  share(kernel, "cell", connection = page)
  expect_identical(seen, list("statusbar", "cell"))

  stop()
  stop()
  share(kernel, "statusbar", connection = page)
  expect_length(seen, 2L)
  expect_length(the$observers, 0L)
})

test_that("an observer that fails doesn't stop the others", {
  kernel <- local_settings_kernel()
  seen <- NULL
  settings_observe(progress_plugin, function(settings) stop("oh no"))
  settings_observe(progress_plugin, function(settings) seen <<- settings)
  share(kernel)
  expect_identical(seen, list(display = "cell"))
  expect_match(kernel$logs()[[1]]$message, "oh no")
})

test_that("a bound option takes the setting, and follows it", {
  kernel <- local_settings_kernel()
  withr::local_options(jupyter.test = NULL)
  settings_bind(progress_plugin, "display", "jupyter.test")
  expect_null(getOption("jupyter.test"))

  page <- share(kernel, "notifications")
  expect_identical(getOption("jupyter.test"), "notifications")
  share(kernel, "statusbar", connection = page)
  expect_identical(getOption("jupyter.test"), "statusbar")

  # Settings that are already known apply at once.
  withr::local_options(jupyter.test2 = NULL)
  unbind <- settings_bind(progress_plugin, "display", "jupyter.test2")
  expect_identical(getOption("jupyter.test2"), "statusbar")
  unbind()
  share(kernel, "cell", connection = page)
  expect_identical(getOption("jupyter.test"), "cell")
  expect_identical(getOption("jupyter.test2"), "statusbar")
})

test_that("options have their value when observers are called", {
  kernel <- local_settings_kernel()
  withr::local_options(jupyter.test = NULL)
  seen <- NULL
  settings_observe(progress_plugin, function(settings) {
    seen <<- getOption("jupyter.test")
  })
  settings_bind(progress_plugin, "display", "jupyter.test")
  share(kernel, "statusbar")
  expect_identical(seen, "statusbar")
})

test_that("what the session chose comes first, and isn't saved", {
  kernel <- local_settings_kernel()
  page <- share(kernel, "cell")

  # Before the binding, as in an .Rprofile.
  withr::local_options(jupyter.test = "notifications")
  settings_bind(progress_plugin, "display", "jupyter.test")
  expect_identical(getOption("jupyter.test"), "notifications")

  # After it.
  options(jupyter.test = NULL)
  settings_bind(progress_plugin, "display", "jupyter.test")
  expect_identical(getOption("jupyter.test"), "cell")
  options(jupyter.test = "notifications")
  share(kernel, "statusbar", connection = page)
  expect_identical(getOption("jupyter.test"), "notifications")
  settings_bind(progress_plugin, "display", "jupyter.test")
  expect_identical(getOption("jupyter.test"), "notifications")
  expect_length(kernel$comms("r-jupyter.settings"), 0L)

  # NULL lets go of it, at the next change.
  options(jupyter.test = NULL)
  share(kernel, "cell", connection = page)
  expect_identical(getOption("jupyter.test"), "cell")
})

test_that("binding again keeps following", {
  kernel <- local_settings_kernel()
  withr::local_options(jupyter.test = NULL)
  page <- share(kernel, "cell")
  settings_bind(progress_plugin, "display", "jupyter.test")
  settings_bind(progress_plugin, "display", "jupyter.test")
  expect_length(the$bindings, 1L)
  share(kernel, "statusbar", connection = page)
  expect_identical(getOption("jupyter.test"), "statusbar")
})

test_that("the latest change wins, whichever page it comes from", {
  kernel <- local_settings_kernel()
  first <- share(kernel, "cell")
  second <- share(kernel, "statusbar")
  expect_identical(settings_get(progress_plugin, "display"), "statusbar")

  # The first page announces something else, and still has the old setting.
  share(kernel, "cell", connection = first)
  expect_identical(settings_get(progress_plugin, "display"), "statusbar")
  share(kernel, "notifications", connection = first)
  expect_identical(settings_get(progress_plugin, "display"), "notifications")

  # Settings outlive the pages, and what a page said goes with it.
  kernel$frontend_disconnect(first)
  kernel$frontend_disconnect(second)
  expect_identical(settings_get(progress_plugin, "display"), "notifications")
  share(kernel, "cell")
  expect_length(the$announced, 1L)
})

test_that("changing a setting asks the frontend, and changes nothing in R", {
  kernel <- local_settings_kernel()
  withr::local_options(jupyter.test = NULL)
  page <- share(kernel, "cell")
  settings_bind(progress_plugin, "display", "jupyter.test")

  expect_invisible(settings_set(progress_plugin, "display", "statusbar"))
  settings_reset(progress_plugin, "display")
  settings_set(progress_plugin, "display", I("a"))
  comms <- kernel$comms("r-jupyter.settings")
  opened <- lapply(comms, function(comm) kernel$sent(comm)[[1]]$data)
  request <- list(
    version = 1L,
    method = "set",
    plugin = progress_plugin,
    key = "display",
    value = "statusbar"
  )
  expect_identical(opened[[1]], request)
  expect_identical(
    opened[[2]],
    replace(request[1:4], "method", "reset")
  )
  expect_identical(opened[[3]]$value, list("a"))
  expect_identical(getOption("jupyter.test"), "cell")

  # The answers, and the change, which the frontend announces.
  expect_length(the$requests, 3L)
  kernel$frontend_close(comms[[1]], list(status = "ok"))
  kernel$frontend_close(comms[[2]], list(status = "ok"))
  expect_length(kernel$logs(), 0L)
  kernel$frontend_close(comms[[3]], list(status = "error", message = "No {a}."))
  expect_match(kernel$logs()[[1]]$message, "No {a}.", fixed = TRUE)
  expect_length(the$requests, 0L)

  share(kernel, "statusbar", connection = page)
  expect_identical(getOption("jupyter.test"), "statusbar")
  expect_length(kernel$comms("r-jupyter.settings"), 3L)
})

test_that("arguments are checked", {
  kernel <- local_settings_kernel()
  share(kernel)
  expect_snapshot(error = TRUE, {
    settings_get(1)
    settings_get(progress_plugin, "")
    settings_set(progress_plugin, "display", NULL)
    settings_set("acme:plugin", "a", 1)
    settings_observe(progress_plugin, "print")
    settings_bind(progress_plugin, "display", NA_character_)
  })
})
