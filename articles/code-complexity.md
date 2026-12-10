# Code complexity

Test coverage shows which lines run during the tests. It doesn’t show
where the code is hardest to read and change.
[`glockr::glockr_report()`](https://mjfrigaard.github.io/glockr/) fills
that gap: it counts the lines, comments, and cyclomatic complexity of
each source file with [`scc`](https://github.com/boyter/scc), then
checks which functions are named in `tests/`.

``` r

report <- glockr::glockr_report("..")
report
#> <glockr_report> stackcallr (R pkg)
#> Source:     6 files, 842 SLOC, 59% comments
#> Tests:      test:code 0.81, 37/48 functions never named in tests
#> Complexity: 34.3 per 100 SLOC; top 20% of files hold 63%
#> Hotspot:    call_tree_dir.R (112)
#> Large:      call_tree_dir.R (338)
#> DRYness:    0.67
#> Untested:   print.call_stack, node_label, print_children, as.data.frame.call_stack, collect_env_functions, find_fn_name, parse_dir_functions, local_names, expr_items, merge_items, ns_exports, expand_items, check_trim_args, trim_tree, prune_children, drop_subtrees, keep_matching, truncate_depth, with_calls, extract_r6_def, is_r6class_call, r6_method_defs, r6_owner, r6_instances, r6_new_class, is_dollar, r6_target, r6_module_nodes, resolve_fn, parse_fn_string, new_node, fn_ns, fn_srcref, find_ns_calls, resolve_s3_methods, find_called_names, fn_key
#> Flags:      untested functions; complexity hotspot; split large files
```

## Metrics and thresholds

The table below compares each metric to the threshold that raises a
flag.

| Metric                   | Value                   | Flag when        |
|:-------------------------|:------------------------|:-----------------|
| Source files             | 6                       |                  |
| Source lines of code     | 842                     |                  |
| Comment %                | 59                      | \< 15            |
| Test:Code                | 0.81                    | \< 0.5           |
| Untested functions       | 37/48                   | \> 30%           |
| Complexity per 100 SLOC  | 34.3                    |                  |
| Top 20% complexity share | 63%                     |                  |
| Most complex file        | `call_tree_dir.R` (112) | complexity \> 60 |
| Files over 300 SLOC      | 1                       | \> 0             |
| DRYness                  | 0.67                    | \< 0.6           |

Flags: untested functions; complexity hotspot; split large files.

## Most complex files

The table below lists the source files from the highest cyclomatic
complexity (the number of independent paths through the code) to the
lowest. `call_tree_dir.R` sits near the top because it holds
[`call_tree_dir()`](https://mjfrigaard.github.io/stackcallr/reference/call_tree_dir.md)
and the code that parses a directory of R files, finds each function’s
calls, and trims the tree by depth, exclusion, and module options.

| File | Code | Comments | Complexity | Complexity per 100 lines | DRYness |
|:---|---:|---:|---:|---:|---:|
| call_tree_dir.R | 338 | 200 | 112 | 33.1 | 0.64 |
| r6.R | 138 | 41 | 69 | 50.0 | 0.63 |
| call_stack.R | 214 | 137 | 65 | 30.4 | 0.67 |
| call_tree_app.R | 98 | 66 | 22 | 22.4 | 0.76 |
| print.R | 52 | 53 | 21 | 40.4 | 0.77 |
| stackcallr-package.R | 2 | 3 | 0 | 0.0 | 1.00 |

## Untested functions

Any function whose name never appears in a file under `tests/` is listed
below.

- `print.call_stack`
- `node_label`
- `print_children`
- `as.data.frame.call_stack`
- `collect_env_functions`
- `find_fn_name`
- `parse_dir_functions`
- `local_names`
- `expr_items`
- `merge_items`
- `ns_exports`
- `expand_items`
- `check_trim_args`
- `trim_tree`
- `prune_children`
- `drop_subtrees`
- `keep_matching`
- `truncate_depth`
- `with_calls`
- `extract_r6_def`
- `is_r6class_call`
- `r6_method_defs`
- `r6_owner`
- `r6_instances`
- `r6_new_class`
- `is_dollar`
- `r6_target`
- `r6_module_nodes`
- `resolve_fn`
- `parse_fn_string`
- `new_node`
- `fn_ns`
- `fn_srcref`
- `find_ns_calls`
- `resolve_s3_methods`
- `find_called_names`
- `fn_key`

This list comes from a name match, not line coverage. See
[`vignette("code-health")`](https://mjfrigaard.github.io/stackcallr/articles/code-health.md)
for line coverage with `covr`.

## Reproducing the report

To run the report yourself, install `glockr` from GitHub and point it at
the package root:

``` r

# install.packages("pak")
pak::pak("mjfrigaard/glockr")
glockr::glockr_report(".")
```

`glockr` needs `scc` on the `PATH`. If `scc` lives somewhere else, set
`options(glockr.scc_path = "/path/to/scc")`.
