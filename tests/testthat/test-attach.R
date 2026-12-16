test_that("the startup message lists the attached packages", {
  local_versions()
  expect_snapshot(cli::cat_line(attached_lines(core)))
  expect_snapshot(cli::cat_line(attached_lines(core[-1])))
  expect_identical(attached_lines(character()), character())
})

test_that("the startup message says what works in a notebook", {
  local_versions()
  expect_identical(notebook_lines(notebook_state()), character())

  kernel <- hera::local_mock_kernel()
  expect_snapshot(cli::cat_line(notebook_lines(notebook_state())))

  announce(
    kernel,
    "r-jupyter.errors" = list(protocols = 1L),
    "r-jupyter.notifications" = list(protocols = 1L)
  )
  expect_snapshot(cli::cat_line(notebook_lines(notebook_state())))

  announce(
    kernel,
    "r-jupyter.errors" = list(protocols = 1L),
    "r-jupyter.notifications" = list(protocols = 1L),
    "r-jupyter.statusbar" = list(protocols = 1L)
  )
  expect_snapshot(cli::cat_line(notebook_lines(notebook_state())))
})

test_that("library(jupyter) attaches the core packages", {
  # In a new R session, with the installed package: R CMD check installs
  # it, devtools::test() doesn't.
  skip_on_cran()
  skip_if_not_installed("callr")
  skip_if_not(
    nzchar(Sys.getenv("_R_CHECK_PACKAGE_NAME_")),
    "not in R CMD check"
  )
  out <- callr::r(
    function() {
      library(jupyter)
      search()
    },
    libpath = .libPaths()
  )
  expect_true(all(paste0("package:", jupyter_packages()) %in% out))
})
