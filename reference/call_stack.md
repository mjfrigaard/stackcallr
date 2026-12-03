# Build the call tree of a function

`call_stack()` takes the name of a function, optionally namespaced (e.g.
`"dplyr::select"`), and statically parses its body. It then recursively
resolves every function it calls, building a tree of those calls, the
calls those functions make, and so on.

Resolution is static (read from the function's source code), not a
runtime trace: the function is never called.
[`UseMethod()`](https://rdrr.io/r/base/UseMethod.html) dispatch is
resolved by looking up the generic's registered S3 methods and following
each one. Namespaced calls (`pkg::fun()`, `pkg:::fun()`) are followed
when that namespace is already loaded, and show as leaves otherwise, so
no package is loaded to build the tree. Other dynamic calls
([`NextMethod()`](https://rdrr.io/r/base/UseMethod.html), S4 and R6
dispatch, and functions passed as data to
[`do.call()`](https://rdrr.io/r/base/do.call.html),
[`match.fun()`](https://rdrr.io/r/base/match.fun.html), or
[`Recall()`](https://rdrr.io/r/base/Recall.html)) show as leaves rather
than being followed further.

## Usage

``` r
call_stack(
  fn,
  max_depth = Inf,
  exclude = NULL,
  keep = NULL,
  prune = NULL,
  hide_primitives = FALSE,
  all_methods = FALSE
)
```

## Arguments

- fn:

  Character string naming a function, e.g. `"dplyr::select"`,
  `"pkg:::internal_fun"`, or `"mean"`.

- max_depth:

  Maximum recursion depth. Default `Inf`, which follows every call down
  to a primitive or a cycle already visited.

- exclude:

  Character vector of function names to drop from the tree, e.g. a
  logging helper that appears under every node. A dropped function's
  children are spliced up into its place. The root is never dropped.
  Default `NULL`, which drops nothing.

- keep:

  Character vector of regular expressions. When given, the tree is
  trimmed to nodes whose name matches one of them (with their full
  subtrees) plus the nodes on the path from the root down to each match.
  Default `NULL`, which keeps everything.

- prune:

  Character vector of function names to drop together with everything
  below them. Unlike `exclude`, children are not spliced up. Default
  `NULL`, which drops nothing.

- hide_primitives:

  Logical. When `TRUE`, calls to primitive functions
  ([`length()`](https://rdrr.io/r/base/length.html),
  [`c()`](https://rdrr.io/r/base/c.html),
  [`.Internal()`](https://rdrr.io/r/base/Internal.html),
  [`return()`](https://rdrr.io/r/base/function.html), ...) are left out
  of the tree. Default `FALSE`.

- all_methods:

  Logical. [`UseMethod()`](https://rdrr.io/r/base/UseMethod.html)
  dispatch follows only the S3 methods defined in the generic's own
  namespace by default, so the tree does not change with whichever other
  packages are loaded. `TRUE` follows every registered method.

## Value

An object of class `call_stack`: a named list with `name` (the function
name), `calls` (a list of child nodes with the same shape), `ns` (the
namespace the function is defined in, `"global"`, `"local"`, or `NA`
when it could not be resolved), `file` and `line` (where the function is
defined, `NA` without source references), and `ref` (`"seen"` for a
function already expanded elsewhere in the tree, `"cycle"` for a call
back to a function on the path from the root, otherwise `NA`).

## See also

[`print.call_stack()`](https://mjfrigaard.github.io/stackcallr/reference/print.call_stack.md)
for how the tree is drawn, and
[`as.data.frame.call_stack()`](https://mjfrigaard.github.io/stackcallr/reference/as.data.frame.call_stack.md)
for a flat table.

## Examples

``` r
call_stack("mean.default", max_depth = 1)
#> █─mean.default
#> ├─.Internal
#> ├─anyNA
#> ├─c
#> ├─floor
#> ├─is.complex
#> ├─is.logical
#> ├─is.na
#> ├─is.numeric
#> ├─isTRUE
#> ├─length
#> ├─return
#> ├─sort.int
#> ├─stop
#> ├─unique
#> ├─warning
#> └─stats::median

# a generic: UseMethod() is replaced by the methods it dispatches to
call_stack("mean", max_depth = 1)
#> █─mean
#> ├─mean.Date
#> ├─mean.POSIXct
#> ├─mean.POSIXlt
#> ├─mean.default
#> └─mean.difftime

# drop noise calls
call_stack("mean.default", max_depth = 1, exclude = "warning")
#> █─mean.default
#> ├─.Internal
#> ├─anyNA
#> ├─c
#> ├─floor
#> ├─is.complex
#> ├─is.logical
#> ├─is.na
#> ├─is.numeric
#> ├─isTRUE
#> ├─length
#> ├─return
#> ├─sort.int
#> ├─stop
#> ├─unique
#> └─stats::median

# leave out primitives such as length() and .Internal()
call_stack("mean.default", max_depth = 1, hide_primitives = TRUE)
#> █─mean.default
#> ├─isTRUE
#> ├─sort.int
#> ├─stop
#> ├─unique
#> ├─warning
#> └─stats::median
```
