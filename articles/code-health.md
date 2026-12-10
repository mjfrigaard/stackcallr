# Code health

## Tests

The unit tests (`testthat`) are in `tests/testthat/`, one test file for
each file in `R/`. The tests cover
[`call_stack()`](https://mjfrigaard.github.io/stackcallr/reference/call_stack.md),
[`call_tree_dir()`](https://mjfrigaard.github.io/stackcallr/reference/call_tree_dir.md),
[`call_tree_app()`](https://mjfrigaard.github.io/stackcallr/reference/call_tree_app.md),
and the R6 tracing. A helper writes small R source files to a temporary
directory, so each test builds a call tree from known code and checks
the node names, the trimming options, and the Shiny module and R6 cases.
Nothing is mocked.

Run the tests, then measure line coverage with `covr`:

``` r

testthat::test_local("..", reporter = "summary", stop_on_failure = FALSE)
#> call_stack: .................................................
#> call_tree_app: ..
#> Loading required package: shiny
#> ....................
#> call_tree_dir: ....................................................................................
#> r6: ...............
#> 
#> ══ DONE ════════════════════════════════════════════════════════════════════════
```

``` r

cov <- covr::package_coverage("..")
cov
#> stackcallr Coverage: 96.90%
#> R/call_tree_app.R: 94.03%
#> R/r6.R: 94.51%
#> R/print.R: 97.14%
#> R/call_stack.R: 97.16%
#> R/call_tree_dir.R: 98.60%
```

``` r

covr::zero_coverage(cov)
#>              filename                functions line value
#> 88     R/call_stack.R                    fn_ns  238     0
#> 99     R/call_stack.R            find_ns_calls  270     0
#> 110    R/call_stack.R            find_ns_calls  285     0
#> 137    R/call_stack.R        find_called_names  367     0
#> 171 R/call_tree_app.R            call_tree_app  108     0
#> 172 R/call_tree_app.R            call_tree_app  109     0
#> 180 R/call_tree_app.R            call_tree_app  120     0
#> 199 R/call_tree_app.R    collect_env_functions  156     0
#> 244 R/call_tree_dir.R      parse_dir_functions  160     0
#> 269 R/call_tree_dir.R         extract_func_def  205     0
#> 270 R/call_tree_dir.R         extract_func_def  207     0
#> 449         R/print.R as.data.frame.call_stack   95     0
#> 461            R/r6.R           extract_r6_def   13     0
#> 464            R/r6.R           extract_r6_def   17     0
#> 485            R/r6.R          is_r6class_call   50     0
#> 524            R/r6.R             r6_new_class  134     0
#> 544            R/r6.R                r6_target  174     0
```

Write the coverage as a markdown table:

``` r

cat(covr::coverage_to_markdown(cov), sep = "\n")
```

| File              | Coverage |
|:------------------|---------:|
| Total             |   96.90% |
| R/call_stack.R    |   97.16% |
| R/call_tree_app.R |   94.03% |
| R/call_tree_dir.R |   98.60% |
| R/print.R         |   97.14% |
| R/r6.R            |   94.51% |

Add branch coverage to see which branches of each `if` and
[`switch()`](https://rdrr.io/r/base/switch.html) the tests take:

``` r

options(covr.branch_coverage = TRUE)
cov <- covr::package_coverage("..")
```

``` r

knitr::kable(covr::tally_coverage(cov, by = "branch"), row.names = FALSE)
```

| filename          | functions                | line | column | branch | label | value |
|:------------------|:-------------------------|-----:|-------:|-------:|:------|------:|
| R/call_stack.R    | resolve_fn               |  101 |      5 |      1 | TRUE  |     1 |
| R/call_stack.R    | resolve_fn               |  101 |      5 |      2 | FALSE |    21 |
| R/call_stack.R    | resolve_fn               |  103 |     12 |      1 | TRUE  |    16 |
| R/call_stack.R    | resolve_fn               |  103 |     12 |      2 | FALSE |     5 |
| R/call_stack.R    | parse_fn_string          |  124 |      3 |      1 | TRUE  |     2 |
| R/call_stack.R    | parse_fn_string          |  124 |      3 |      2 | FALSE |    25 |
| R/call_stack.R    | parse_fn_string          |  127 |     10 |      1 | TRUE  |    20 |
| R/call_stack.R    | parse_fn_string          |  127 |     10 |      2 | FALSE |     5 |
| R/call_stack.R    | build_node               |  141 |      3 |      1 | TRUE  |    58 |
| R/call_stack.R    | build_node               |  141 |      3 |      2 | FALSE |   121 |
| R/call_stack.R    | build_node               |  149 |      3 |      1 | TRUE  |     2 |
| R/call_stack.R    | build_node               |  149 |      3 |      2 | FALSE |   119 |
| R/call_stack.R    | build_node               |  153 |      3 |      1 | TRUE  |     2 |
| R/call_stack.R    | build_node               |  153 |      3 |      2 | FALSE |   117 |
| R/call_stack.R    | build_node               |  154 |      5 |      1 | TRUE  |     1 |
| R/call_stack.R    | build_node               |  154 |      5 |      2 | FALSE |     1 |
| R/call_stack.R    | build_node               |  157 |      3 |      1 | TRUE  |    80 |
| R/call_stack.R    | build_node               |  157 |      3 |      2 | FALSE |    37 |
| R/call_stack.R    | build_node               |  163 |      5 |      1 | TRUE  |     1 |
| R/call_stack.R    | build_node               |  163 |      5 |      2 | FALSE |   167 |
| R/call_stack.R    | build_node               |  165 |     12 |      1 | TRUE  |    10 |
| R/call_stack.R    | build_node               |  165 |     12 |      2 | FALSE |   157 |
| R/call_stack.R    | build_node               |  176 |      3 |      1 | TRUE  |     3 |
| R/call_stack.R    | build_node               |  176 |      3 |      2 | FALSE |    34 |
| R/call_stack.R    | build_node               |  179 |      5 |      1 | TRUE  |     2 |
| R/call_stack.R    | build_node               |  179 |      5 |      2 | FALSE |     1 |
| R/call_stack.R    | build_node               |  198 |     22 |      1 | TRUE  |     4 |
| R/call_stack.R    | build_node               |  198 |     22 |      2 | FALSE |     1 |
| R/call_stack.R    | fn_ns                    |  228 |      3 |      1 | TRUE  |     1 |
| R/call_stack.R    | fn_ns                    |  228 |      3 |      2 | FALSE |   179 |
| R/call_stack.R    | fn_ns                    |  231 |      3 |      1 | TRUE  |    58 |
| R/call_stack.R    | fn_ns                    |  231 |      3 |      2 | FALSE |   121 |
| R/call_stack.R    | fn_ns                    |  235 |      3 |      1 | TRUE  |   104 |
| R/call_stack.R    | fn_ns                    |  235 |      3 |      2 | FALSE |    17 |
| R/call_stack.R    | fn_ns                    |  237 |     10 |      1 | TRUE  |     0 |
| R/call_stack.R    | fn_ns                    |  237 |     10 |      2 | FALSE |    17 |
| R/call_stack.R    | fn_srcref                |  249 |      3 |      1 | TRUE  |   163 |
| R/call_stack.R    | fn_srcref                |  249 |      3 |      2 | FALSE |    17 |
| R/call_stack.R    | fn_srcref                |  255 |     12 |      1 | TRUE  |    17 |
| R/call_stack.R    | fn_srcref                |  255 |     12 |      2 | FALSE |     0 |
| R/call_stack.R    | fn_srcref                |  256 |     12 |      1 | TRUE  |    17 |
| R/call_stack.R    | fn_srcref                |  256 |     12 |      2 | FALSE |     0 |
| R/call_stack.R    | find_ns_calls            |  269 |      3 |      1 | TRUE  |     0 |
| R/call_stack.R    | find_ns_calls            |  269 |      3 |      2 | FALSE |    37 |
| R/call_stack.R    | find_ns_calls            |  275 |      5 |      1 | TRUE  |   693 |
| R/call_stack.R    | find_ns_calls            |  275 |      5 |      2 | FALSE |   366 |
| R/call_stack.R    | find_ns_calls            |  279 |      5 |      1 | TRUE  |     5 |
| R/call_stack.R    | find_ns_calls            |  279 |      5 |      2 | FALSE |   361 |
| R/call_stack.R    | find_ns_calls            |  284 |      7 |      1 | TRUE  |     0 |
| R/call_stack.R    | find_ns_calls            |  284 |      7 |      2 | FALSE |  1022 |
| R/call_stack.R    | find_use_method_generic  |  306 |      5 |      1 | TRUE  |   324 |
| R/call_stack.R    | find_use_method_generic  |  306 |      5 |      2 | FALSE |   368 |
| R/call_stack.R    | find_use_method_generic  |  309 |      5 |      1 | TRUE  |     6 |
| R/call_stack.R    | find_use_method_generic  |  309 |      5 |      2 | FALSE |   362 |
| R/call_stack.R    | find_use_method_generic  |  310 |     19 |      1 | TRUE  |     5 |
| R/call_stack.R    | find_use_method_generic  |  310 |     19 |      2 | FALSE |     1 |
| R/call_stack.R    | find_use_method_generic  |  314 |      7 |      1 | TRUE  |     1 |
| R/call_stack.R    | find_use_method_generic  |  314 |      7 |      2 | FALSE |   651 |
| R/call_stack.R    | find_use_method_generic  |  322 |      3 |      1 | TRUE  |    35 |
| R/call_stack.R    | find_use_method_generic  |  322 |      3 |      2 | FALSE |     6 |
| R/call_stack.R    | find_called_names        |  366 |      3 |      1 | TRUE  |     0 |
| R/call_stack.R    | find_called_names        |  366 |      3 |      2 | FALSE |    37 |
| R/call_tree_app.R | call_tree_app            |   68 |      3 |      1 | TRUE  |     2 |
| R/call_tree_app.R | call_tree_app            |   68 |      3 |      2 | FALSE |    11 |
| R/call_tree_app.R | call_tree_app            |   80 |      3 |      1 | TRUE  |     2 |
| R/call_tree_app.R | call_tree_app            |   80 |      3 |      2 | FALSE |     9 |
| R/call_tree_app.R | call_tree_app            |   95 |      3 |      1 | TRUE  |     9 |
| R/call_tree_app.R | call_tree_app            |   95 |      3 |      2 | FALSE |     0 |
| R/call_tree_app.R | call_tree_app            |   98 |      3 |      1 | TRUE  |     1 |
| R/call_tree_app.R | call_tree_app            |   98 |      3 |      2 | FALSE |     8 |
| R/call_tree_app.R | call_tree_app            |  104 |      3 |      1 | TRUE  |     1 |
| R/call_tree_app.R | call_tree_app            |  104 |      3 |      2 | FALSE |     8 |
| R/call_tree_app.R | call_tree_app            |  107 |      5 |      1 | TRUE  |     0 |
| R/call_tree_app.R | call_tree_app            |  107 |      5 |      2 | FALSE |     1 |
| R/call_tree_app.R | call_tree_app            |  111 |     10 |      1 | TRUE  |     8 |
| R/call_tree_app.R | call_tree_app            |  111 |     10 |      2 | FALSE |     0 |
| R/call_tree_app.R | call_tree_app            |  114 |      5 |      1 | TRUE  |     6 |
| R/call_tree_app.R | call_tree_app            |  114 |      5 |      2 | FALSE |     2 |
| R/call_tree_app.R | call_tree_app            |  133 |     14 |      1 | TRUE  |     2 |
| R/call_tree_app.R | call_tree_app            |  133 |     14 |      2 | FALSE |     7 |
| R/call_tree_app.R | collect_env_functions    |  155 |      5 |      1 | TRUE  |     0 |
| R/call_tree_app.R | collect_env_functions    |  155 |      5 |      2 | FALSE |    36 |
| R/call_tree_app.R | collect_env_functions    |  159 |      5 |      1 | TRUE  |     9 |
| R/call_tree_app.R | collect_env_functions    |  159 |      5 |      2 | FALSE |    27 |
| R/call_tree_app.R | find_fn_name             |  172 |      5 |      1 | TRUE  |    10 |
| R/call_tree_app.R | find_fn_name             |  172 |      5 |      2 | FALSE |   389 |
| R/call_tree_dir.R | call_tree_dir            |  110 |      3 |      1 | TRUE  |     1 |
| R/call_tree_dir.R | call_tree_dir            |  110 |      3 |      2 | FALSE |    41 |
| R/call_tree_dir.R | call_tree_dir            |  122 |      5 |      1 | TRUE  |     3 |
| R/call_tree_dir.R | call_tree_dir            |  122 |      5 |      2 | FALSE |   212 |
| R/call_tree_dir.R | call_tree_dir            |  125 |     12 |      1 | TRUE  |    75 |
| R/call_tree_dir.R | call_tree_dir            |  125 |     12 |      2 | FALSE |   140 |
| R/call_tree_dir.R | call_tree_dir            |  133 |     14 |      1 | TRUE  |     4 |
| R/call_tree_dir.R | call_tree_dir            |  133 |     14 |      2 | FALSE |    36 |
| R/call_tree_dir.R | parse_dir_functions      |  159 |      5 |      1 | TRUE  |     0 |
| R/call_tree_dir.R | parse_dir_functions      |  159 |      5 |      2 | FALSE |    85 |
| R/call_tree_dir.R | parse_dir_functions      |  164 |     14 |      1 | TRUE  |    17 |
| R/call_tree_dir.R | parse_dir_functions      |  164 |     14 |      2 | FALSE |   177 |
| R/call_tree_dir.R | parse_dir_functions      |  165 |      7 |      1 | TRUE  |   177 |
| R/call_tree_dir.R | parse_dir_functions      |  165 |      7 |      2 | FALSE |    17 |
| R/call_tree_dir.R | parse_dir_functions      |  168 |     14 |      1 | TRUE  |    17 |
| R/call_tree_dir.R | parse_dir_functions      |  168 |     14 |      2 | FALSE |     0 |
| R/call_tree_dir.R | parse_dir_functions      |  176 |      3 |      1 | TRUE  |     1 |
| R/call_tree_dir.R | parse_dir_functions      |  176 |      3 |      2 | FALSE |    41 |
| R/call_tree_dir.R | extract_func_def         |  197 |      3 |      1 | TRUE  |     1 |
| R/call_tree_dir.R | extract_func_def         |  197 |      3 |      2 | FALSE |   200 |
| R/call_tree_dir.R | extract_func_def         |  203 |      3 |      1 | TRUE  |   199 |
| R/call_tree_dir.R | extract_func_def         |  203 |      3 |      2 | FALSE |     1 |
| R/call_tree_dir.R | extract_func_def         |  204 |     13 |      1 | TRUE  |     1 |
| R/call_tree_dir.R | extract_func_def         |  204 |     13 |      2 | FALSE |   198 |
| R/call_tree_dir.R | extract_func_def         |  205 |      7 |      1 | TRUE  |     1 |
| R/call_tree_dir.R | extract_func_def         |  205 |      7 |      2 | FALSE |     0 |
| R/call_tree_dir.R | extract_func_def         |  207 |      7 |      1 | TRUE  |   198 |
| R/call_tree_dir.R | extract_func_def         |  207 |      7 |      2 | FALSE |     0 |
| R/call_tree_dir.R | extract_func_def         |  212 |      5 |      1 | TRUE  |   180 |
| R/call_tree_dir.R | extract_func_def         |  212 |      5 |      2 | FALSE |    19 |
| R/call_tree_dir.R | find_calls               |  231 |      3 |      1 | TRUE  | 37437 |
| R/call_tree_dir.R | find_calls               |  231 |      3 |      2 | FALSE | 73066 |
| R/call_tree_dir.R | find_calls               |  233 |      5 |      1 | TRUE  | 36105 |
| R/call_tree_dir.R | find_calls               |  233 |      5 |      2 | FALSE |  1332 |
| R/call_tree_dir.R | find_calls               |  235 |      7 |      1 | TRUE  |   725 |
| R/call_tree_dir.R | find_calls               |  235 |      7 |      2 | FALSE | 35380 |
| R/call_tree_dir.R | find_calls               |  242 |     10 |      1 | TRUE  | 58781 |
| R/call_tree_dir.R | find_calls               |  242 |     10 |      2 | FALSE | 14285 |
| R/call_tree_dir.R | find_calls               |  244 |      5 |      1 | TRUE  |   760 |
| R/call_tree_dir.R | find_calls               |  244 |      5 |      2 | FALSE | 58021 |
| R/call_tree_dir.R | local_names              |  261 |      3 |      1 | TRUE  | 49960 |
| R/call_tree_dir.R | local_names              |  261 |      3 |      2 | FALSE | 25395 |
| R/call_tree_dir.R | local_names              |  266 |      3 |      1 | TRUE  | 24555 |
| R/call_tree_dir.R | local_names              |  266 |      3 |      2 | FALSE |   840 |
| R/call_tree_dir.R | local_names              |  268 |      5 |      1 | TRUE  |   185 |
| R/call_tree_dir.R | local_names              |  268 |      5 |      2 | FALSE | 24370 |
| R/call_tree_dir.R | local_names              |  270 |     12 |      1 | TRUE  |  1440 |
| R/call_tree_dir.R | local_names              |  270 |     12 |      2 | FALSE | 22930 |
| R/call_tree_dir.R | local_names              |  275 |      5 |      1 | TRUE  | 75061 |
| R/call_tree_dir.R | local_names              |  275 |      5 |      2 | FALSE |    36 |
| R/call_tree_dir.R | uses_ns                  |  291 |      3 |      1 | TRUE  |  8418 |
| R/call_tree_dir.R | uses_ns                  |  291 |      3 |      2 | FALSE | 16402 |
| R/call_tree_dir.R | uses_ns                  |  293 |      5 |      1 | TRUE  |  8109 |
| R/call_tree_dir.R | uses_ns                  |  293 |      5 |      2 | FALSE |   309 |
| R/call_tree_dir.R | uses_ns                  |  295 |      7 |      1 | TRUE  |     7 |
| R/call_tree_dir.R | uses_ns                  |  295 |      7 |      2 | FALSE |  8102 |
| R/call_tree_dir.R | uses_ns                  |  299 |      5 |      1 | TRUE  |   309 |
| R/call_tree_dir.R | uses_ns                  |  299 |      5 |      2 | FALSE |  8102 |
| R/call_tree_dir.R | uses_ns                  |  301 |      7 |      1 | TRUE  |   293 |
| R/call_tree_dir.R | uses_ns                  |  301 |      7 |      2 | FALSE |    16 |
| R/call_tree_dir.R | uses_ns                  |  302 |      9 |      1 | TRUE  |     9 |
| R/call_tree_dir.R | uses_ns                  |  302 |      9 |      2 | FALSE |   284 |
| R/call_tree_dir.R | uses_ns                  |  308 |      7 |      1 | TRUE  |    25 |
| R/call_tree_dir.R | uses_ns                  |  308 |      7 |      2 | FALSE | 24644 |
| R/call_tree_dir.R | call_items               |  330 |      5 |      1 | TRUE  |     2 |
| R/call_tree_dir.R | call_items               |  330 |      5 |      2 | FALSE |  1218 |
| R/call_tree_dir.R | expr_items               |  340 |      3 |      1 | TRUE  |    98 |
| R/call_tree_dir.R | expr_items               |  340 |      3 |      2 | FALSE |  1143 |
| R/call_tree_dir.R | expr_items               |  342 |     12 |      1 | TRUE  |     9 |
| R/call_tree_dir.R | expr_items               |  342 |     12 |      2 | FALSE |    89 |
| R/call_tree_dir.R | expr_items               |  344 |      3 |      1 | TRUE  |   558 |
| R/call_tree_dir.R | expr_items               |  344 |      3 |      2 | FALSE |   585 |
| R/call_tree_dir.R | expr_items               |  347 |      3 |      1 | TRUE  |    19 |
| R/call_tree_dir.R | expr_items               |  347 |      3 |      2 | FALSE |   566 |
| R/call_tree_dir.R | expr_items               |  354 |      3 |      1 | TRUE  |    59 |
| R/call_tree_dir.R | expr_items               |  354 |      3 |      2 | FALSE |   507 |
| R/call_tree_dir.R | expr_items               |  356 |      5 |      1 | TRUE  |    57 |
| R/call_tree_dir.R | expr_items               |  356 |      5 |      2 | FALSE |     2 |
| R/call_tree_dir.R | expr_items               |  361 |      3 |      1 | TRUE  |    26 |
| R/call_tree_dir.R | expr_items               |  361 |      3 |      2 | FALSE |   483 |
| R/call_tree_dir.R | expr_items               |  362 |      5 |      1 | TRUE  |    11 |
| R/call_tree_dir.R | expr_items               |  362 |      5 |      2 | FALSE |    15 |
| R/call_tree_dir.R | expr_items               |  367 |      3 |      1 | TRUE  |   479 |
| R/call_tree_dir.R | expr_items               |  367 |      3 |      2 | FALSE |     4 |
| R/call_tree_dir.R | expr_items               |  369 |      5 |      1 | TRUE  |   109 |
| R/call_tree_dir.R | expr_items               |  369 |      5 |      2 | FALSE |   370 |
| R/call_tree_dir.R | expr_items               |  372 |      5 |      1 | TRUE  |     2 |
| R/call_tree_dir.R | expr_items               |  372 |      5 |      2 | FALSE |   368 |
| R/call_tree_dir.R | merge_items              |  387 |     12 |      1 | TRUE  |   478 |
| R/call_tree_dir.R | merge_items              |  387 |     12 |      2 | FALSE |    30 |
| R/call_tree_dir.R | merge_items              |  389 |      5 |      1 | TRUE  |   502 |
| R/call_tree_dir.R | merge_items              |  389 |      5 |      2 | FALSE |     6 |
| R/call_tree_dir.R | merge_items              |  392 |     12 |      1 | TRUE  |     1 |
| R/call_tree_dir.R | merge_items              |  392 |     12 |      2 | FALSE |     5 |
| R/call_tree_dir.R | ns_exports               |  409 |      5 |      1 | TRUE  |     1 |
| R/call_tree_dir.R | ns_exports               |  409 |      5 |      2 | FALSE |     6 |
| R/call_tree_dir.R | expand_items             |  438 |      5 |      1 | TRUE  |   150 |
| R/call_tree_dir.R | expand_items             |  438 |      5 |      2 | FALSE |    12 |
| R/call_tree_dir.R | expand_items             |  439 |      7 |      1 | TRUE  |   149 |
| R/call_tree_dir.R | expand_items             |  439 |      7 |      2 | FALSE |     1 |
| R/call_tree_dir.R | trim_tree                |  470 |      3 |      1 | TRUE  |     6 |
| R/call_tree_dir.R | trim_tree                |  470 |      3 |      2 | FALSE |    59 |
| R/call_tree_dir.R | trim_tree                |  476 |      3 |      1 | TRUE  |     5 |
| R/call_tree_dir.R | trim_tree                |  476 |      3 |      2 | FALSE |    60 |
| R/call_tree_dir.R | prune_children           |  493 |      5 |      1 | TRUE  |    12 |
| R/call_tree_dir.R | prune_children           |  493 |      5 |      2 | FALSE |     9 |
| R/call_tree_dir.R | splice_out               |  512 |      5 |      1 | TRUE  |    12 |
| R/call_tree_dir.R | splice_out               |  512 |      5 |      2 | FALSE |   241 |
| R/call_tree_dir.R | drop_subtrees            |  527 |      5 |      1 | TRUE  |   258 |
| R/call_tree_dir.R | drop_subtrees            |  527 |      5 |      2 | FALSE |     4 |
| R/call_tree_dir.R | keep_matching            |  543 |      5 |      1 | TRUE  |     5 |
| R/call_tree_dir.R | keep_matching            |  543 |      5 |      2 | FALSE |    26 |
| R/call_tree_dir.R | keep_matching            |  547 |      7 |      1 | TRUE  |     2 |
| R/call_tree_dir.R | keep_matching            |  547 |      7 |      2 | FALSE |    24 |
| R/call_tree_dir.R | truncate_depth           |  559 |      3 |      1 | TRUE  |     6 |
| R/call_tree_dir.R | truncate_depth           |  559 |      3 |      2 | FALSE |   265 |
| R/print.R         | node_label               |   40 |      3 |      1 | TRUE  |     6 |
| R/print.R         | node_label               |   40 |      3 |      2 | FALSE |     8 |
| R/print.R         | node_label               |   44 |      3 |      1 | TRUE  |     2 |
| R/print.R         | node_label               |   44 |      3 |      2 | FALSE |    12 |
| R/print.R         | node_label               |   47 |      3 |      1 | TRUE  |     2 |
| R/print.R         | node_label               |   47 |      3 |      2 | FALSE |    12 |
| R/print.R         | node_label               |   48 |     45 |      1 | TRUE  |     2 |
| R/print.R         | node_label               |   48 |     45 |      2 | FALSE |     0 |
| R/print.R         | node_label               |   50 |      3 |      1 | TRUE  |     5 |
| R/print.R         | node_label               |   50 |      3 |      2 | FALSE |     9 |
| R/print.R         | print_children           |   62 |     15 |      1 | TRUE  |     5 |
| R/print.R         | print_children           |   62 |     15 |      2 | FALSE |     6 |
| R/print.R         | print_children           |   64 |     36 |      1 | TRUE  |     5 |
| R/print.R         | print_children           |   64 |     36 |      2 | FALSE |     6 |
| R/print.R         | as.data.frame.call_stack |   95 |     30 |      1 | TRUE  |     0 |
| R/print.R         | as.data.frame.call_stack |   95 |     30 |      2 | FALSE |   112 |
| R/r6.R            | extract_r6_def           |   11 |      3 |      1 | TRUE  |     0 |
| R/r6.R            | extract_r6_def           |   11 |      3 |      2 | FALSE |    17 |
| R/r6.R            | extract_r6_def           |   16 |      3 |      1 | TRUE  |     0 |
| R/r6.R            | extract_r6_def           |   16 |      3 |      2 | FALSE |    17 |
| R/r6.R            | extract_r6_def           |   25 |      5 |      1 | TRUE  |    29 |
| R/r6.R            | extract_r6_def           |   25 |      5 |      2 | FALSE |    22 |
| R/r6.R            | extract_r6_def           |   31 |      7 |      1 | TRUE  |    32 |
| R/r6.R            | extract_r6_def           |   31 |      7 |      2 | FALSE |    10 |
| R/r6.R            | extract_r6_def           |   33 |      9 |      1 | TRUE  |    27 |
| R/r6.R            | extract_r6_def           |   33 |      9 |      2 | FALSE |     5 |
| R/r6.R            | extract_r6_def           |   41 |     15 |      1 | TRUE  |     6 |
| R/r6.R            | extract_r6_def           |   41 |     15 |      2 | FALSE |    11 |
| R/r6.R            | is_r6class_call          |   49 |      3 |      1 | TRUE  |     0 |
| R/r6.R            | is_r6class_call          |   49 |      3 |      2 | FALSE |    17 |
| R/r6.R            | r6_method_defs           |   69 |     15 |      1 | TRUE  |     6 |
| R/r6.R            | r6_method_defs           |   69 |     15 |      2 | FALSE |    26 |
| R/r6.R            | r6_method_defs           |   73 |      5 |      1 | TRUE  |    11 |
| R/r6.R            | r6_method_defs           |   73 |      5 |      2 | FALSE |     6 |
| R/r6.R            | r6_method_defs           |   74 |     27 |      1 | TRUE  |     6 |
| R/r6.R            | r6_method_defs           |   74 |     27 |      2 | FALSE |     5 |
| R/r6.R            | r6_owner                 |   89 |      3 |      1 | TRUE  |    43 |
| R/r6.R            | r6_owner                 |   89 |      3 |      2 | FALSE |    32 |
| R/r6.R            | r6_instances             |  100 |      3 |      1 | TRUE  |   638 |
| R/r6.R            | r6_instances             |  100 |      3 |      2 | FALSE |   320 |
| R/r6.R            | r6_instances             |  103 |      3 |      1 | TRUE  |    15 |
| R/r6.R            | r6_instances             |  103 |      3 |      2 | FALSE |   305 |
| R/r6.R            | r6_instances             |  106 |      5 |      1 | TRUE  |    15 |
| R/r6.R            | r6_instances             |  106 |      5 |      2 | FALSE |     0 |
| R/r6.R            | r6_instances             |  111 |      5 |      1 | TRUE  |   883 |
| R/r6.R            | r6_instances             |  111 |      5 |      2 | FALSE |     0 |
| R/r6.R            | r6_new_class             |  120 |      3 |      1 | TRUE  |     5 |
| R/r6.R            | r6_new_class             |  120 |      3 |      2 | FALSE |    20 |
| R/r6.R            | r6_new_class             |  124 |      3 |      1 | TRUE  |    15 |
| R/r6.R            | r6_new_class             |  124 |      3 |      2 | FALSE |     5 |
| R/r6.R            | r6_new_class             |  129 |      5 |      1 | TRUE  |    10 |
| R/r6.R            | r6_new_class             |  129 |      5 |      2 | FALSE |     0 |
| R/r6.R            | r6_new_class             |  131 |      7 |      1 | TRUE  |     5 |
| R/r6.R            | r6_new_class             |  131 |      7 |      2 | FALSE |     5 |
| R/r6.R            | r6_target                |  149 |      3 |      1 | TRUE  |     2 |
| R/r6.R            | r6_target                |  149 |      3 |      2 | FALSE |    57 |
| R/r6.R            | r6_target                |  156 |      3 |      1 | TRUE  |    27 |
| R/r6.R            | r6_target                |  156 |      3 |      2 | FALSE |    30 |
| R/r6.R            | r6_target                |  159 |     12 |      1 | TRUE  |    10 |
| R/r6.R            | r6_target                |  159 |     12 |      2 | FALSE |    20 |
| R/r6.R            | r6_target                |  161 |     10 |      1 | TRUE  |     5 |
| R/r6.R            | r6_target                |  161 |     10 |      2 | FALSE |    15 |
| R/r6.R            | r6_target                |  163 |     10 |      1 | TRUE  |    15 |
| R/r6.R            | r6_target                |  163 |     10 |      2 | FALSE |     0 |
| R/r6.R            | r6_target                |  169 |      5 |      1 | TRUE  |    30 |
| R/r6.R            | r6_target                |  169 |      5 |      2 | FALSE |     5 |
| R/r6.R            | r6_module_nodes          |  186 |      5 |      1 | TRUE  |     1 |
| R/r6.R            | r6_module_nodes          |  186 |      5 |      2 | FALSE |     2 |

[`vignette("code-complexity")`](https://mjfrigaard.github.io/stackcallr/articles/code-complexity.md)
covers the size and complexity of the code.
