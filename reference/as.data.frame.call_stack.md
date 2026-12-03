# Flatten a call_stack tree into a data frame

One row per node, in the order the tree prints, with a `parent` column
pointing at the row of the calling function, like the table behind
[`rlang::trace_back()`](https://rlang.r-lib.org/reference/trace_back.html).

## Usage

``` r
# S3 method for class 'call_stack'
as.data.frame(x, row.names = NULL, optional = FALSE, ...)
```

## Arguments

- x:

  A `call_stack` object, as returned by
  [`call_stack()`](https://mjfrigaard.github.io/stackcallr/reference/call_stack.md),
  [`call_tree_dir()`](https://mjfrigaard.github.io/stackcallr/reference/call_tree_dir.md),
  or
  [`call_tree_app()`](https://mjfrigaard.github.io/stackcallr/reference/call_tree_app.md).

- row.names, optional:

  Unused, present for compatibility with the
  [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html)
  generic.

- ...:

  Unused.

## Value

A data frame with columns `id`, `parent` (`0` for the root), `depth`
(`0` for the root), `name`, `ns`, `file`, `line`, and `ref`. Columns a
tree does not record (trees from
[`call_tree_dir()`](https://mjfrigaard.github.io/stackcallr/reference/call_tree_dir.md)
carry only names) are `NA`.

## Examples

``` r
head(as.data.frame(call_stack("mean.default", max_depth = 1)))
#>   id parent depth         name   ns file line  ref
#> 1  1      0     0 mean.default base <NA>   NA <NA>
#> 2  2      1     1    .Internal base <NA>   NA <NA>
#> 3  3      1     1        anyNA base <NA>   NA <NA>
#> 4  4      1     1            c base <NA>   NA <NA>
#> 5  5      1     1        floor base <NA>   NA <NA>
#> 6  6      1     1   is.complex base <NA>   NA <NA>
```
