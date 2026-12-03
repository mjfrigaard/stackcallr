#' Print a call_stack tree
#'
#' @description
#' Draws a `call_stack` tree in the style of `lobstr::ast()`. A node with
#' children is prefixed with a solid block (`\u2588\u2500`) and a leaf is
#' shown as plain text; children are connected with `\u251c\u2500` and
#' `\u2514\u2500` branches, one level of indent per level of the tree.
#'
#' A function already expanded elsewhere in the tree is marked `(seen)`,
#' and a call back to a function on the path from the root is marked
#' `(cycle)`, so neither is mistaken for a function that calls nothing.
#'
#' @param x A `call_stack` object, as returned by [call_stack()].
#' @param ns Logical. When `TRUE`, prefix each function defined in a
#'   package namespace with the package name (`base::mean.default`), as
#'   `rlang::trace_back()` does. Default `FALSE`.
#' @param srcref Logical. When `TRUE`, add the file and line each function
#'   is defined at (`at utils.R:12`), for functions that have source
#'   references. Default `FALSE`.
#' @param ... Unused, present for compatibility with the `print()` generic.
#'
#' @return `x`, invisibly. Called for its side effect of printing the tree.
#'
#' @examples
#' print(call_stack("mean.default", max_depth = 1))
#'
#' print(call_stack("mean", max_depth = 1), ns = TRUE)
#'
#' @export
print.call_stack <- function(x, ns = FALSE, srcref = FALSE, ...) {
  label <- function(node) node_label(node, ns, srcref)
  cat(label(x), "\n", sep = "")
  print_children(x$calls, prefix = "", label)
  invisible(x)
}

#' @noRd
node_label <- function(node, ns = FALSE, srcref = FALSE) {
  name <- node$name
  if (ns && !is.null(node$ns) && !is.na(node$ns) &&
      !node$ns %in% c("global", "local") && !grepl("::", name, fixed = TRUE)) {
    name <- paste0(node$ns, "::", name)
  }
  if (!is.null(node$ref) && !is.na(node$ref)) {
    name <- paste0(name, " (", node$ref, ")")
  }
  if (srcref && !is.null(node$file) && !is.na(node$file)) {
    name <- paste0(name, " at ", node$file, if (!is.na(node$line)) paste0(":", node$line))
  }
  if (length(node$calls) > 0) {
    paste0("\u2588\u2500", name)
  } else {
    name
  }
}

#' @noRd
print_children <- function(calls, prefix, label = node_label) {
  n <- length(calls)
  for (i in seq_along(calls)) {
    last <- i == n
    branch <- if (last) "\u2514\u2500" else "\u251C\u2500"
    cat(prefix, branch, label(calls[[i]]), "\n", sep = "")
    child_prefix <- paste0(prefix, if (last) "  " else "\u2502 ")
    print_children(calls[[i]]$calls, child_prefix, label)
  }
}

#' Flatten a call_stack tree into a data frame
#'
#' @description
#' One row per node, in the order the tree prints, with a `parent` column
#' pointing at the row of the calling function, like the table behind
#' `rlang::trace_back()`.
#'
#' @param x A `call_stack` object, as returned by [call_stack()],
#'   [call_tree_dir()], or [call_tree_app()].
#' @param row.names,optional Unused, present for compatibility with the
#'   `as.data.frame()` generic.
#' @param ... Unused.
#'
#' @return A data frame with columns `id`, `parent` (`0` for the root),
#'   `depth` (`0` for the root), `name`, `ns`, `file`, `line`, and `ref`.
#'   Columns a tree does not record (trees from [call_tree_dir()] carry only
#'   names) are `NA`.
#'
#' @examples
#' head(as.data.frame(call_stack("mean.default", max_depth = 1)))
#'
#' @export
as.data.frame.call_stack <- function(x, row.names = NULL, optional = FALSE, ...) {
  rows <- list()
  walk <- function(node, parent, depth) {
    id <- length(rows) + 1L
    field <- function(f, na) if (is.null(node[[f]])) na else node[[f]]
    rows[[id]] <<- data.frame(
      id = id, parent = parent, depth = depth, name = node$name,
      ns = field("ns", NA_character_), file = field("file", NA_character_),
      line = field("line", NA_integer_), ref = field("ref", NA_character_),
      stringsAsFactors = FALSE
    )
    for (child in node$calls) {
      walk(child, id, depth + 1L)
    }
  }
  walk(x, 0L, 0L)
  do.call(rbind, rows)
}
