all_features <- function() {
  new_features_table(feature_status(rbind(
    conflicts_feature(),
    core_features()
  )))
}

test_that("features() lists what packages offer, core first", {
  local_versions()
  local_mocked_bindings(
    package_features = function(installed = FALSE) {
      expect_true(installed)
      rbind(conflicts_feature(), core_features())
    },
    is_attached = function(packages) packages %in% core
  )
  x <- features()
  expect_identical(
    x$name,
    c("display", "errors", "notifications", "statusbar", "conflicted")
  )
  expect_identical(x$capability[[5]], "r-jupyter.conflicted")
  expect_identical(x$core, c(TRUE, TRUE, TRUE, TRUE, FALSE))
  expect_identical(x$attached, c(TRUE, TRUE, TRUE, TRUE, FALSE))
  expect_identical(
    x$package[c(2, 5)],
    c("jupyter.errors", "jupyter.conflicted")
  )
  expect_identical(unique(x$status), "no_kernel")
  expect_snapshot(print(x))
})

test_that("its names are those that setup() takes", {
  features <- rbind(core_features(), conflicts_feature())
  x <- new_features_table(feature_status(features))
  expect_identical(
    find_packages(x$name, features),
    x$package[!x$core]
  )
})

test_that("it checks the extensions", {
  local_versions()
  local_mocked_bindings(is_attached = function(packages) packages %in% core)
  kernel <- hera::local_mock_kernel()
  expect_identical(unique(all_features()$status), "unknown")
  expect_snapshot(print(all_features()))

  announce(
    kernel,
    "r-jupyter.errors" = list(protocols = 1L),
    "r-jupyter.notifications" = list(protocols = 2L),
    "r-jupyter.conflicted" = list(protocols = 1L)
  )
  x <- all_features()
  expect_identical(
    x$status,
    c("optional", "ok", "protocol", "no_extension", "ok")
  )
  expect_snapshot(print(x))
  expect_snapshot(cat(features_html(x)))
})

test_that("a subset of rows is a table, one of columns a data frame", {
  local_versions()
  x <- all_features()
  expect_true(is_features_table(x[!x$core, ]))
  expect_identical(format(x[0, ]), character())
  expect_false(is_features_table(x[c("name", "status")]))
  expect_output(print(x[c("name", "status")]), "conflicted")

  hera::local_mock_kernel()
  expect_named(hera::mime_bundle(x)$data, c("text/plain", "text/html"))
})
