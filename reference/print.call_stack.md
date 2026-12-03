# Print a call_stack tree

Draws a `call_stack` tree in the style of `lobstr::ast()`. A node with
children is prefixed with a solid block (`\u2588\u2500`) and a leaf is
shown as plain text; children are connected with `\u251c\u2500` and
`\u2514\u2500` branches, one level of indent per level of the tree.

A function already expanded elsewhere in the tree is marked `(seen)`,
and a call back to a function on the path from the root is marked
`(cycle)`, so neither is mistaken for a function that calls nothing.

## Usage

``` r
# S3 method for class 'call_stack'
print(x, ns = FALSE, srcref = FALSE, ...)
```

## Arguments

- x:

  A `call_stack` object, as returned by
  [`call_stack()`](https://mjfrigaard.github.io/stackcallr/reference/call_stack.md).

- ns:

  Logical. When `TRUE`, prefix each function defined in a package
  namespace with the package name
  ([`base::mean.default`](https://rdrr.io/r/base/mean.html)), as
  [`rlang::trace_back()`](https://rlang.r-lib.org/reference/trace_back.html)
  does. Default `FALSE`.

- srcref:

  Logical. When `TRUE`, add the file and line each function is defined
  at (`at utils.R:12`), for functions that have source references.
  Default `FALSE`.

- ...:

  Unused, present for compatibility with the
  [`print()`](https://rdrr.io/r/base/print.html) generic.

## Value

`x`, invisibly. Called for its side effect of printing the tree.

## Examples

``` r
print(call_stack("mean.default", max_depth = 1))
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

print(call_stack("mean", max_depth = 1), ns = TRUE)
#> █─base::mean
#> ├─base::mean.Date
#> ├─base::mean.POSIXct
#> ├─base::mean.POSIXlt
#> ├─base::mean.default
#> └─base::mean.difftime
```
