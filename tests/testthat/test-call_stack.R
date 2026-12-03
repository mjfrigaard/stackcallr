test_that("resolves pkg::fun and returns a call_stack", {
  result <- call_stack("stats::sd", max_depth = 1)

  expect_s3_class(result, "call_stack")
  expect_identical(result$name, "sd")
  expect_true(is.list(result$calls))
})

test_that("finds direct calls in a simple function body", {
  result <- call_stack("stats::sd", max_depth = 1)
  names <- vapply(result$calls, function(x) x$name, character(1))

  expect_true(all(c("as.double", "is.factor", "is.vector", "sqrt", "var") %in% names))
})

test_that("excludes syntax tokens and control-flow keywords", {
  result <- call_stack("stats::sd", max_depth = 1)
  names <- vapply(result$calls, function(x) x$name, character(1))

  expect_false(any(c("{", "if", "for", "<-", "+") %in% names))
})

test_that("max_depth limits recursion", {
  shallow <- call_stack("stats::sd", max_depth = 1)
  expect_true(all(vapply(shallow$calls, function(x) length(x$calls) == 0, logical(1))))
})

test_that("resolves plain function names without a package prefix", {
  result <- call_stack("mean.default", max_depth = 1)
  expect_identical(result$name, "mean.default")
})

test_that("errors on non-character or multi-element input", {
  expect_error(call_stack(mean), "single character string")
  expect_error(call_stack(c("mean", "sd")), "single character string")
})

test_that("errors when fn does not resolve to a function", {
  expect_error(call_stack("stats::not_a_real_function"), "Could not resolve")
})

test_that("errors when fn names a package that isn't installed", {
  expect_error(call_stack("notarealpkg123::fun"), "Could not resolve")
})

test_that("resolves UseMethod dispatch into registered methods", {
  result <- call_stack("mean", max_depth = 1)
  names <- vapply(result$calls, function(x) x$name, character(1))

  expect_true("mean.default" %in% names)
  expect_false("UseMethod" %in% names)
})

test_that("find_use_method_generic extracts an explicit generic name", {
  f <- function(x) UseMethod("othergeneric")
  expect_identical(find_use_method_generic(f, "myfun"), "othergeneric")
})

test_that("find_use_method_generic falls back to the function name with no arg", {
  f <- function(x) UseMethod()
  expect_identical(find_use_method_generic(f, "myfun"), "myfun")
})

test_that("find_use_method_generic returns NA when there is no UseMethod call", {
  f <- function(x) x + 1
  expect_true(is.na(find_use_method_generic(f, "myfun")))
})

test_that("find_use_method_generic handles calls with missing arguments", {
  f <- function(x) {
    y <- x[, 1]
    UseMethod("g")
  }
  expect_identical(find_use_method_generic(f, "myfun"), "g")
})

test_that("cycles do not cause infinite recursion", {
  f <- function() g()
  g <- function() f()
  environment(f) <- environment()
  environment(g) <- environment()

  fn_env <- new.env()
  assign("f", f, envir = fn_env)
  assign("g", g, envir = fn_env)
  environment(fn_env$f) <- fn_env
  environment(fn_env$g) <- fn_env

  root <- build_node("f", fn_env$f, depth = 1L, max_depth = Inf, visited = new.env())
  expect_identical(root$name, "f")
})

test_that("exclude removes named calls from the tree", {
  result <- call_stack("stats::sd", max_depth = 1, exclude = c("sqrt", "var"))
  names <- vapply(result$calls, function(x) x$name, character(1))

  expect_false(any(c("sqrt", "var") %in% names))
  expect_true("is.factor" %in% names)
})

test_that("errors on non-character exclude", {
  expect_error(call_stack("stats::sd", exclude = 1), "`exclude`")
})

test_that("follows pkg::fun and pkg:::fun calls", {
  f <- function(x) {
    stats::sd(x)
    utils:::format.object_size(x)
  }
  node <- build_node("f", f, depth = 1L, max_depth = 2L, visited = new.env())

  expect_true(all(c("stats::sd", "utils:::format.object_size") %in% child_names(node)))
  sd_node <- node$calls[[match("stats::sd", child_names(node))]]
  expect_true("var" %in% child_names(sd_node))
})

test_that("a pkg::fun call that does not resolve is a leaf", {
  f <- function() notarealpkg123::fun()
  node <- build_node("f", f, depth = 1L, max_depth = Inf, visited = new.env())

  expect_identical(child_names(node), "notarealpkg123::fun")
  expect_length(node$calls[[1]]$calls, 0)
})

local_fns <- function(code) {
  fn_env <- new.env(parent = globalenv())
  exprs <- parse(text = code, keep.source = TRUE)
  for (e in exprs) eval(e, fn_env)
  fn_env
}

test_that("nodes record their namespace", {
  result <- call_stack("stats::sd", max_depth = 1)
  df <- as.data.frame(result)

  expect_identical(result$ns, "stats")
  expect_identical(df$ns[df$name == "var"], "stats")
  expect_identical(df$ns[df$name == "is.factor"], "base")
})

test_that("print(ns = TRUE) prefixes namespaces", {
  out <- capture.output(print(call_stack("stats::sd", max_depth = 1), ns = TRUE))
  expect_identical(out[1], "\u2588\u2500stats::sd")
  expect_true(any(grepl("base::is.factor$", out)))
})

test_that("S3 dispatch follows only the generic's own namespace by default", {
  own <- call_stack("mean", max_depth = 1)
  expect_true(all(as.data.frame(own)$ns == "base"))

  all <- call_stack("mean", max_depth = 1, all_methods = TRUE)
  expect_gte(length(all$calls), length(own$calls))
})

test_that("cycles and repeats are marked", {
  env <- local_fns("f <- function() { g(); h() }
                    g <- function() { h(); f() }
                    h <- function() k()
                    k <- function() NULL")
  node <- build_node("f", env$f, 1L, Inf, new.env())
  df <- as.data.frame(structure(node, class = "call_stack"))

  expect_identical(df$ref[df$name == "f" & df$depth == 2], "cycle")
  expect_identical(df$ref[df$name == "h" & df$depth == 1], "seen")
  expect_true(is.na(df$ref[df$name == "k"]))
  out <- capture.output(print(structure(node, class = "call_stack")))
  expect_true(any(grepl("f (cycle)", out, fixed = TRUE)))
})

test_that("a repeated function with no calls is not marked", {
  env <- local_fns("f <- function() { g(); h() }
                    g <- function() h()
                    h <- function() NULL")
  node <- build_node("f", env$f, 1L, Inf, new.env())
  expect_true(all(is.na(as.data.frame(structure(node, class = "call_stack"))$ref)))
})

test_that("hide_primitives drops primitive calls", {
  result <- call_stack("mean.default", max_depth = 1, hide_primitives = TRUE)
  names <- child_names(result)

  expect_false(any(c(".Internal", "length", "return", "c") %in% names))
  expect_true("isTRUE" %in% names)
  expect_error(call_stack("mean", hide_primitives = NA), "hide_primitives")
})

test_that("as.data.frame flattens the tree with parent ids", {
  df <- as.data.frame(call_stack("stats::sd", max_depth = 1))

  expect_named(df, c("id", "parent", "depth", "name", "ns", "file", "line", "ref"))
  expect_identical(df$parent[1], 0L)
  expect_true(all(df$parent[-1] == 1L))
  expect_identical(nrow(df), 1L + length(call_stack("stats::sd", max_depth = 1)$calls))
})

test_that("nodes record source file and line when srcrefs exist", {
  env <- local_fns("f <- function() g()\n\ng <- function() NULL")
  node <- structure(build_node("f", env$f, 1L, Inf, new.env()), class = "call_stack")

  expect_identical(node$calls[[1]]$line, 3L)
  out <- capture.output(print(node, srcref = TRUE))
  expect_match(out[2], "g at .*:3$")
})

test_that("keep and prune trim call_stack trees", {
  kept <- call_stack("stats::sd", max_depth = 2, keep = "^is\\.factor$")
  expect_identical(child_names(kept), "is.factor")

  pruned <- call_stack("stats::sd", max_depth = 2, prune = "var")
  expect_false("var" %in% all_names(pruned))
  expect_error(call_stack("stats::sd", prune = 1), "`prune`")
})
