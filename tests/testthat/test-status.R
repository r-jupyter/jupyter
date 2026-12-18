test_that("outside a kernel, features are not checked", {
  status <- feature_status(feature())
  expect_identical(status$status, "no_kernel")
})

test_that("a missing package is reported first", {
  status <- feature_status(feature(package = "not.installed"))
  expect_identical(status$status, "no_package")
})

test_that("features are unknown until a frontend announces", {
  hera::local_mock_kernel()
  expect_identical(feature_status(feature())$status, "unknown")
})

test_that("a feature works when a frontend speaks its protocol", {
  kernel <- hera::local_mock_kernel()
  announce(kernel, "r-jupyter.statusbar" = list(protocols = c(1L, 2L)))
  status <- feature_status(feature())
  expect_identical(status$status, "ok")
  expect_identical(status$announced, "1, 2")
  expect_identical(status$connections, 1L)
})

test_that("a missing extension and protocol mismatch are told apart", {
  kernel <- hera::local_mock_kernel()
  announce(kernel)
  expect_identical(feature_status(feature())$status, "no_extension")

  announce(kernel, "r-jupyter.statusbar" = list(protocols = 2L))
  status <- feature_status(feature())
  expect_identical(status$status, "protocol")
  expect_identical(behind(status$protocols, status$announced), "package")
  expect_identical(behind("3", "1, 2"), "extension")
})

test_that("each connection counts", {
  kernel <- hera::local_mock_kernel()
  announce(kernel, "r-jupyter.statusbar" = list(protocols = 1L))
  announce(kernel)
  status <- feature_status(feature())
  expect_identical(status$status, "ok")
  expect_identical(status$connections, 1L)
})

test_that("a kernel without announcements is said so", {
  hera::local_mock_kernel(
    capabilities = c("display", "clear_output", "text_plain", "comm")
  )
  state <- notebook_state()
  expect_true(state$in_kernel)
  expect_false(state$announces)
})

# A feature that works without its extension.
optional_feature <- function() {
  feature(
    feature = "Rich display",
    package = "jupyter.display",
    capability = "r-jupyter.display",
    extension = "jupyterlab-r-display",
    required = FALSE
  )
}

test_that("a feature works without its optional extension", {
  local_versions()
  kernel <- hera::local_mock_kernel()
  announce(kernel)
  status <- feature_status(optional_feature())
  expect_identical(status$status, "optional")
  expect_true(is_working(status))

  announce(kernel, "r-jupyter.display" = list(protocols = 1L))
  expect_identical(feature_status(optional_feature())$status, "ok")
})

test_that("an optional extension that doesn't work leaves the feature working", {
  local_versions()
  kernel <- hera::local_mock_kernel()
  announce(kernel, "r-jupyter.display" = list(protocols = 2L))
  status <- feature_status(optional_feature())
  expect_identical(status$status, "protocol")
  expect_true(is_working(status))
  expect_false(is_working(feature_status(feature(required = TRUE))))

  # Nothing to install: the extension needs an update, said as information.
  expect_null(install_commands(status)$python)
  hints <- features_hints(new_features_table(status))
  hints <- vapply(hints, text_line, character(1))
  expect_false(any(grepl("install what is missing", hints, fixed = TRUE)))
  table <- new_features_table(status)
  expect_snapshot({
    cli::cat_line(text_line(extension_lines(table)[[1]]))
    cli::cat_line(text_line(feature_lines(status, 1L)[[1]]))
  })
})

test_that("an optional extension is mentioned, never as an error", {
  local_versions()
  local_mocked_bindings(package_features = function(installed) {
    rbind(core_features(), optional_feature())
  })
  kernel <- hera::local_mock_kernel()
  announce(
    kernel,
    "r-jupyter.errors" = list(protocols = 1L),
    "r-jupyter.notifications" = list(protocols = 1L),
    "r-jupyter.statusbar" = list(protocols = 1L)
  )

  sitrep <- jupyter_sitrep()
  expect_snapshot(print(sitrep))
  expect_null(install_commands(sitrep)$python)

  expect_snapshot(print(features()))
})

test_that("the startup message counts a feature without its optional extension", {
  local_versions()
  local_mocked_bindings(package_features = function(installed = FALSE) {
    rbind(core_features(), optional_feature())
  })
  kernel <- hera::local_mock_kernel()
  announce(
    kernel,
    "r-jupyter.errors" = list(protocols = 1L),
    "r-jupyter.notifications" = list(protocols = 1L),
    "r-jupyter.statusbar" = list(protocols = 1L)
  )

  text <- format(new_startup(character()))
  expect_match(text, "Rich display", fixed = TRUE, all = FALSE)
  expect_no_match(text, "to install what is missing", fixed = TRUE)
})
