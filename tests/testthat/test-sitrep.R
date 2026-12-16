test_that("jupyter_sitrep() outside a kernel", {
  local_versions()
  local_mocked_bindings(jupyter_features = function(installed) {
    builtin_features()
  })
  expect_snapshot(status <- jupyter_sitrep())
  expect_s3_class(status, "data.frame")
  expect_identical(unique(status$status), "no_kernel")
})

test_that("jupyter_sitrep() says what is missing, and how to install it", {
  local_versions()
  local_mocked_bindings(jupyter_features = function(installed) {
    builtin_features()
  })
  kernel <- hera::local_mock_kernel()
  expect_snapshot(jupyter_sitrep())

  announce(
    kernel,
    "r-jupyter.notifications" = list(protocols = 1L),
    "r-jupyter.statusbar" = list(protocols = 2L)
  )
  expect_snapshot(jupyter_sitrep())

  announce(kernel, "r-jupyter.notifications" = list(protocols = 1L))
  expect_snapshot(jupyter_sitrep())
})

test_that("missing packages are installed with pak", {
  status <- feature_status(rbind(
    feature(package = "not.installed"),
    feature(package = "jupyter.statusbar", feature = "Other")
  ))
  status$status <- c("no_package", "no_package")
  expect_snapshot(cli::cat_line(install_lines(status)))
})
