test_that("jupyter_conflicts() finds functions masked by other packages", {
  withr::local_package("hera")
  attach(
    list(display = function(...) NULL),
    name = "package:other",
    warn.conflicts = FALSE
  )
  withr::defer(detach("package:other"))

  conflicts <- jupyter_conflicts()
  expect_s3_class(conflicts, "jupyter_conflicts")
  expect_identical(conflicts$display, c("other", "hera"))
  expect_snapshot(print(structure(
    conflicts["display"],
    class = class(conflicts)
  )))
})

test_that("a function reexported under the same name is no conflict", {
  withr::local_package("hera")
  attach(
    list(display = hera::display),
    name = "package:other",
    warn.conflicts = FALSE
  )
  withr::defer(detach("package:other"))

  expect_null(jupyter_conflicts()$display)
})

test_that("no conflicts, no lines", {
  expect_identical(
    format(structure(list(), class = "jupyter_conflicts")),
    character()
  )
})
