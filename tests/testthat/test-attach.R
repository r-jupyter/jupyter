test_that("the startup message lists the attached packages", {
  local_versions()
  expect_snapshot(print(new_startup(core)))
  expect_snapshot(print(new_startup(core[-1])))
  expect_identical(format(new_startup(character())), character())
})

test_that("the startup message says what works in a notebook", {
  local_versions()
  local_core_features()
  kernel <- hera::local_mock_kernel()
  expect_snapshot(print(new_startup(character())))

  announce(
    kernel,
    "r-jupyter.errors" = list(protocols = 1L),
    "r-jupyter.notifications" = list(protocols = 1L)
  )
  expect_snapshot(print(new_startup(character())))

  announce(
    kernel,
    "r-jupyter.errors" = list(protocols = 1L),
    "r-jupyter.notifications" = list(protocols = 1L),
    "r-jupyter.statusbar" = list(protocols = 1L)
  )
  expect_snapshot(print(new_startup(character())))
})

test_that("text rules are no wider than 80 columns", {
  withr::local_options(cli.width = 200)
  local_versions()
  expect_true(all(cli::ansi_nchar(format(new_startup(core))) <= 80))
})

test_that("in a notebook, the startup message is HTML", {
  local_versions()
  local_core_features()
  local_mocked_bindings(peacock_uri = function() "data:image/svg+xml,peacock")
  kernel <- hera::local_mock_kernel()
  announce(kernel, "r-jupyter.notifications" = list(protocols = 1L))
  bundle <- hera::mime_bundle(new_startup(core))
  expect_named(bundle$data, c("text/plain", "text/html"))
  expect_snapshot(cat(bundle$data[["text/html"]]))
  expect_false(grepl("\033", bundle$data[["text/plain"]], fixed = TRUE))
})

test_that("a notebook shows the startup message, not stderr", {
  local_versions()
  kernel <- hera::local_mock_kernel()
  # Not in expect_silent(), which muffles messages, as
  # suppressPackageStartupMessages() does.
  inform_startup(new_startup(core))
  outputs <- kernel$outputs()
  expect_length(outputs, 1L)
  expect_true("text/html" %in% names(outputs[[1]]$data))
})

test_that("the startup message can be muffled", {
  local_versions()
  kernel <- hera::local_mock_kernel()
  suppressPackageStartupMessages(inform_startup(new_startup(core)))
  expect_length(kernel$outputs(), 0L)

  expect_message(
    inform_startup(new_startup(core)),
    class = "packageStartupMessage"
  )
})

test_that("outside a kernel, the startup message is text on stderr", {
  local_versions()
  expect_snapshot(inform_startup(new_startup(core)))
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

test_that("jupyter.quiet attaches without the startup message", {
  skip_if_not_installed("callr")
  skip_if_not(
    nzchar(Sys.getenv("_R_CHECK_PACKAGE_NAME_")),
    "not in R CMD check"
  )
  attach_jupyter <- function(quiet) {
    stderr <- withr::local_tempfile()
    attached <- callr::r(
      function(quiet) {
        options(jupyter.quiet = quiet)
        library(jupyter)
        search()
      },
      args = list(quiet = quiet),
      libpath = .libPaths(),
      stderr = stderr
    )
    list(attached = attached, stderr = readLines(stderr, warn = FALSE))
  }

  loud <- attach_jupyter(FALSE)
  expect_match(paste(loud$stderr, collapse = "\n"), "Attaching core r-jupyter")

  quiet <- attach_jupyter(TRUE)
  expect_identical(quiet$stderr, character())
  expect_true(all(paste0("package:", jupyter_packages()) %in% quiet$attached))
})

test_that("the peacock is an SVG image", {
  uri <- peacock_uri()
  expect_match(uri, "^data:image/svg\\+xml,%3Csvg")
  svg <- utils::URLdecode(sub("^data:image/svg\\+xml,", "", uri))
  expect_match(svg, "</svg>$")
  expect_no_match(svg, "<script", fixed = TRUE)
})
