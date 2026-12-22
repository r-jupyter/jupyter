test_that("find_packages() finds packages by capability, or by name", {
  features <- rbind(
    core_features(),
    # A package that would be found first if names came first.
    feature(feature = "C", package = "conflicted", capability = "acme.c"),
    conflicts_feature(),
    feature(feature = "Viewer", package = "acme", capability = "acme.viewer")
  )
  expect_identical(find_packages("conflicted", features), "jupyter.conflicted")
  expect_identical(
    find_packages("r-jupyter.conflicted", features),
    "jupyter.conflicted"
  )
  expect_identical(
    find_packages(c("acme.viewer", "jupyter.conflicted", "acme"), features),
    c("acme", "jupyter.conflicted")
  )
  expect_identical(find_packages(character(), features), character())
  # Core packages are attached anyway.
  expect_identical(
    find_packages(c("hera", "statusbar", "errors"), features),
    character()
  )
})

test_that("setup() says what it doesn't find, and attaches nothing", {
  local_mocked_bindings(
    package_features = function(installed = FALSE) {
      rbind(core_features(), conflicts_feature())
    },
    attach_packages = function(packages) stop("attached")
  )
  expect_snapshot(error = TRUE, {
    setup("nope")
    setup(c("conflicted", "nope", "jupyter.other"))
    setup(1)
    setup(NA_character_)
    setup(all = NA)
    setup(quiet = "yes")
  })
})

test_that("setup() attaches the core packages, and those asked for", {
  attached <- NULL
  local_mocked_bindings(
    package_features = function(installed = FALSE) {
      rbind(core_features(), conflicts_feature())
    },
    attach_packages = function(packages) attached <<- packages,
    inform_startup = function(startup) NULL
  )
  setup()
  expect_identical(attached, c("jupyter", core))
  setup("conflicted")
  expect_identical(attached, c("jupyter", core, "jupyter.conflicted"))
  setup(all = TRUE)
  expect_identical(attached, c("jupyter", core, "jupyter.conflicted"))
  expect_false(the$in_setup)
})

test_that("setup() reports, unless it is silenced", {
  reports <- 0L
  local_mocked_bindings(
    package_features = function(installed = FALSE) core_features(),
    attach_packages = function(packages) NULL,
    inform_startup = function(startup) reports <<- reports + 1L
  )
  withr::local_options(jupyter.quiet = NULL)
  setup()
  expect_identical(reports, 1L)
  setup(quiet = TRUE)
  expect_identical(reports, 1L)

  withr::local_options(jupyter.quiet = TRUE)
  setup()
  expect_identical(reports, 1L)
  setup(quiet = FALSE)
  expect_identical(reports, 2L)
})

test_that("the report tells core and additional packages apart", {
  local_versions()
  local_mocked_bindings(peacock_uri = function() "data:image/svg+xml,peacock")
  kernel <- hera::local_mock_kernel()
  announce(
    kernel,
    "r-jupyter.errors" = list(protocols = 1L),
    "r-jupyter.notifications" = list(protocols = 1L),
    "r-jupyter.statusbar" = list(protocols = 1L),
    "r-jupyter.conflicted" = list(protocols = 1L)
  )
  startup <- new_startup(
    c(core, "jupyter.conflicted"),
    features = rbind(core_features(), conflicts_feature())
  )
  expect_snapshot(print(startup))
  html <- startup_html(startup)
  expect_snapshot(cat(html))
  # The core packages are always the same: the card doesn't name them.
  expect_no_match(html, "jupyter.statusbar", fixed = TRUE)
})

test_that("the report says which installed packages offer more", {
  local_versions()
  local_mocked_bindings(peacock_uri = function() "data:image/svg+xml,peacock")
  other <- feature(feature = "Other", package = "other", capability = "other")
  one <- new_startup(core, available = conflicts_feature())
  two <- new_startup(core, available = rbind(conflicts_feature(), other))
  expect_snapshot({
    print(one)
    print(two)
  })
  expect_match(startup_html(one), "Also installed: Conflicts", fixed = TRUE)
})

test_that("setup() attaches and reports once, in a new session", {
  skip_on_cran()
  skip_if_not_installed("callr")
  skip_if_not(
    nzchar(Sys.getenv("_R_CHECK_PACKAGE_NAME_")),
    "not in R CMD check"
  )
  stderr <- withr::local_tempfile()
  attached <- callr::r(
    function() {
      jupyter::setup()
      search()
    },
    libpath = .libPaths(),
    stderr = stderr
  )
  expect_true(all(paste0("package:", jupyter_packages()) %in% attached))
  expect_length(grep("Attaching core", readLines(stderr)), 1L)
})

# A feature with a function that turns it on.
progress_feature <- function(setup) {
  feature(
    feature = "Cell progress",
    package = "base",
    capability = "r-jupyter.progress",
    setup = setup
  )
}

test_that("asked_features() takes names, and settings by name", {
  asked <- asked_features(list("a", c("b", "c"), d = 1, e = NULL))
  expect_identical(asked$names, c("a", "b", "c", "d", "e"))
  expect_identical(asked$settings, list(d = 1, e = NULL))
  expect_identical(asked_features(list())$names, character())
})

test_that("setup() turns features on, with their settings", {
  local_mocked_bindings(
    package_features = function(installed = FALSE) {
      rbind(core_features(), conflicts_feature(), progress_feature("use"))
    },
    attach_packages = function(packages) log <<- c(log, "attach"),
    setup_function = function(package, fun) {
      function(...) log <<- c(log, paste0(package, "::", fun), ...)
    },
    inform_startup = function(startup) log <<- c(log, "report")
  )
  log <- NULL
  setup("progress", quiet = FALSE)
  expect_identical(log, c("attach", "base::use", "report"))

  log <- NULL
  setup("conflicted", progress = c("x", "y"), quiet = FALSE)
  expect_identical(log, c("attach", "base::use", "x", "y", "report"))

  # Once, with its setting, when it is named twice.
  log <- NULL
  setup("progress", progress = "x", quiet = TRUE)
  expect_identical(log, c("attach", "base::use", "x"))

  log <- NULL
  setup(all = TRUE, quiet = TRUE)
  expect_identical(log, c("attach", "base::use"))

  # Only what is asked for.
  log <- NULL
  setup("conflicted", quiet = TRUE)
  expect_identical(log, "attach")
})

test_that("setup() splices features and their settings", {
  local_mocked_bindings(
    package_features = function(installed = FALSE) {
      rbind(core_features(), conflicts_feature(), progress_feature("use"))
    },
    attach_packages = function(packages) attached <<- packages,
    setup_function = function(package, fun) function(...) settings <<- list(...)
  )
  attached <- settings <- NULL
  features <- list("conflicted", progress = c("x", "y"))
  setup(!!!features, quiet = TRUE)
  expect_true(all(c("jupyter.conflicted", "base") %in% attached))
  expect_identical(settings, list(c("x", "y")))

  # Next to others, with a computed name, and a trailing comma.
  attached <- settings <- NULL
  name <- "progress"
  setup(!!!list("conflicted"), !!name := "z", quiet = TRUE, )
  expect_true("jupyter.conflicted" %in% attached)
  expect_identical(settings, list("z"))

  attached <- settings <- NULL
  setup(!!!list(), quiet = TRUE)
  expect_false("base" %in% attached)
  expect_null(settings)
})

test_that("setup() refuses a setting that a feature doesn't take", {
  local_mocked_bindings(
    package_features = function(installed = FALSE) {
      rbind(core_features(), conflicts_feature())
    },
    attach_packages = function(packages) stop("attached")
  )
  expect_snapshot(error = TRUE, {
    setup(conflicted = "x")
    setup(statusbar = "x")
    setup(nope = "x")
    setup(conflicted = 1, jupyter.conflicted = 2)
  })
})
