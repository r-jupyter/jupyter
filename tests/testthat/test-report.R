test_that("jupyter_sitrep() is a link where the frontend runs links", {
  skip_if_not_installed("jupyter.run")
  part <- list(run_code("jupyter_sitrep()"))
  plain <- "<code style=\"white-space: nowrap;\">jupyter_sitrep()</code>"

  kernel <- hera::local_mock_kernel()
  expect_identical(html_parts(part), plain)

  kernel$frontend_announce(list("r-jupyter.run" = list(protocols = 1)))
  expect_match(
    html_parts(part),
    "<a href=\"x-r-run:jupyter::jupyter_sitrep()#",
    fixed = TRUE
  )
  expect_match(html_parts(part), ">jupyter_sitrep()</a></code>", fixed = TRUE)
  expect_identical(text_parts(part), "jupyter_sitrep()")
  # Other code isn't.
  expect_no_match(html_parts(list(code("setup()"))), "<a")
})

test_that("symbols in HTML ask to be shown as text, not as emoji", {
  for (kind in c("ok", "error", "info")) {
    expect_match(html_icon(kind), "\ufe0e</span>", fixed = TRUE)
  }
})
