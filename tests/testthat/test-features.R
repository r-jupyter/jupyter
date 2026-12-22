test_that("parse_protocols() keeps the positive integers", {
  expect_identical(parse_protocols("1"), 1L)
  expect_identical(parse_protocols("1, 2"), c(1L, 2L))
  expect_identical(parse_protocols("1,x, 0, 2.5, 3"), c(1L, 3L))
  expect_identical(parse_protocols(NA_character_), integer())
})

test_that("declared_features() reads the Config/jupyter fields", {
  descriptions <- data.frame(
    Package = c("a", "b", "c"),
    Version = "1.0.0",
    "Config/jupyter/feature" = c("A", "B", NA),
    "Config/jupyter/capability" = c("cap.a", "cap.b", "cap.c"),
    "Config/jupyter/protocols" = c("1, 2", "none", "1"),
    "Config/jupyter/extension" = c("ext-a", "ext-b", "ext-c"),
    check.names = FALSE
  )
  features <- declared_features(descriptions)
  # b has no valid protocol, c no feature name.
  expect_identical(features$package, "a")
  expect_identical(features$feature, "A")
  expect_identical(features$capability, "cap.a")
  expect_identical(features$protocols, "1, 2")
  expect_identical(features$extension, "ext-a")
})

test_that("the core packages declare the core features", {
  features <- package_features()
  expect_identical(features$feature, core_features()$feature)
  expect_identical(features$package, core_features()$package)
})

test_that("package_descriptions() reads installed packages", {
  descriptions <- package_descriptions(c("hera", "not.installed"))
  expect_identical(descriptions$Package, "hera")
  expect_true(all(feature_fields %in% names(descriptions)))

  expect_identical(nrow(package_descriptions("not.installed")), 0L)
  installed <- package_descriptions()
  expect_gt(nrow(installed), 0L)
  expect_true(all(feature_fields %in% names(installed)))
})

test_that("an extension is required unless the package says otherwise", {
  expect_identical(
    parse_required(c(NA, "true", "yes", "false", "FALSE", " no ", "x")),
    c(TRUE, TRUE, TRUE, FALSE, FALSE, FALSE, TRUE)
  )

  descriptions <- data.frame(
    Package = c("a", "b"),
    Version = "1.0.0",
    "Config/jupyter/feature" = c("A", "B"),
    "Config/jupyter/capability" = c("cap.a", "cap.b"),
    "Config/jupyter/protocols" = "1",
    "Config/jupyter/extension" = c("ext-a", "ext-b"),
    "Config/jupyter/extension-required" = c(NA, "false"),
    check.names = FALSE
  )
  expect_identical(declared_features(descriptions)$required, c(TRUE, FALSE))

  # Descriptions read without the field.
  descriptions[["Config/jupyter/extension-required"]] <- NULL
  expect_identical(declared_features(descriptions)$required, c(TRUE, TRUE))
})

test_that("declared_features() reads the function that turns a feature on", {
  descriptions <- data.frame(
    Package = c("a", "b"),
    Version = "1.0.0",
    "Config/jupyter/feature" = c("A", "B"),
    "Config/jupyter/capability" = c("cap.a", "cap.b"),
    "Config/jupyter/protocols" = "1",
    "Config/jupyter/extension" = c("ext-a", "ext-b"),
    "Config/jupyter/setup" = c("use_a", NA),
    check.names = FALSE
  )
  expect_identical(declared_features(descriptions)$setup, c("use_a", NA))
})
