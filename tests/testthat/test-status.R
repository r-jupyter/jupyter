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
