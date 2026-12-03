# Introduction to stackcallr

``` r

library(stackcallr)
```

## Why stackcallr

When you’re reading unfamiliar code, one of the first questions is: what
does this function call? For a simple function you can just read the
body. For an S3 generic like
[`mean()`](https://rdrr.io/r/base/mean.html), the body is a single line,
`UseMethod("mean")`, and the real work happens in a method you’d have to
go find yourself.

`stackcallr` answers that question directly. Give
[`call_stack()`](https://mjfrigaard.github.io/stackcallr/reference/call_stack.md)
the name of a function, and it returns the tree of every function it
calls, the functions those call, and so on, resolving S3 dispatch along
the way.

## The basic call

[`call_stack()`](https://mjfrigaard.github.io/stackcallr/reference/call_stack.md)
takes a single string naming a function, either bare (`"mean"`) or
namespaced (`"pkg::fun"`, `"pkg:::internal_fun"`):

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
```

The result is a `call_stack` object: a tree where each node has a `name`
and a list of `calls` (its children). Printing it draws the tree.

## Limiting depth

Some call trees are deep. `max_depth` caps how many levels are followed.
For [`stats::sd()`](https://rdrr.io/r/stats/sd.html), `max_depth = 1`
returns only the functions [`sd()`](https://rdrr.io/r/stats/sd.html)
calls directly:

``` r

call_stack("stats::sd", max_depth = 1)
#> █─sd
#> ├─as.double
#> ├─is.factor
#> ├─is.vector
#> ├─sqrt
#> └─var
```

Raising it to `2` expands each of those nodes one level further:

``` r

call_stack("stats::sd", max_depth = 2)
#> █─sd
#> ├─as.double
#> ├─█─is.factor
#> │ └─inherits
#> ├─█─is.vector
#> │ └─.Internal
#> ├─sqrt
#> └─█─var
#>   ├─.Call
#>   ├─as.matrix
#>   ├─c
#>   ├─is.atomic
#>   ├─is.data.frame
#>   ├─is.na
#>   ├─is.null
#>   ├─missing
#>   ├─pmatch
#>   ├─stop
#>   └─stopifnot
```

The default, `max_depth = Inf`, follows every call all the way down. It
stops only at primitives (functions with no R-level body to inspect) and
at calls it has already followed once, so recursive or mutually
recursive functions don’t loop forever.

## Following S3 dispatch

Static analysis alone can’t tell you what `UseMethod("mean")` runs,
since that depends on the class of the argument at call time.
[`call_stack()`](https://mjfrigaard.github.io/stackcallr/reference/call_stack.md)
handles this case directly. When a function’s body calls
[`UseMethod()`](https://rdrr.io/r/base/UseMethod.html), it looks up the
methods defined in the generic’s own namespace and follows each one, in
place of a single unhelpful `UseMethod` leaf. Methods that other
packages register are left out by default, so the tree doesn’t change
with whatever else happens to be loaded. Set `all_methods = TRUE` to
follow every registered method.

``` r

call_stack("mean", max_depth = 1)
#> █─mean
#> ├─mean.Date
#> ├─mean.default
#> ├─mean.difftime
#> ├─mean.POSIXct
#> └─mean.POSIXlt
```

Each `mean.*` entry above is a real method, resolved and ready to be
expanded further with a larger `max_depth`.

## How resolution works

[`call_stack()`](https://mjfrigaard.github.io/stackcallr/reference/call_stack.md)
never runs the function you point it at. It works entirely from source:

1.  The named function is resolved to a closure via
    [`get()`](https://rdrr.io/r/base/get.html) /
    [`getExportedValue()`](https://rdrr.io/r/base/ns-reflect.html).
2.  Its body is parsed with
    [`codetools::findGlobals()`](https://rdrr.io/pkg/codetools/man/findGlobals.html)
    to list the functions it references, with R’s own syntax (`{`, `if`,
    `<-`, `+`, …) filtered out, since those aren’t calls in any
    meaningful sense.
3.  Each referenced name is looked up in the function’s own lexical
    scope, the same place R itself would resolve it. That’s how calls to
    internal, unexported helpers are found.
4.  Calls written as `pkg::fun()` or `pkg:::fun()` are found by walking
    the body, and followed when that package’s namespace is already
    loaded. A call into a namespace that isn’t loaded stays a leaf, so
    building a tree never loads a package.
5.  If the body calls
    [`UseMethod()`](https://rdrr.io/r/base/UseMethod.html), the
    generic’s methods are found and substituted in for that call.
6.  The process repeats for every function found, down to `max_depth` or
    until a cycle is detected.

## What it can’t resolve

[`UseMethod()`](https://rdrr.io/r/base/UseMethod.html) is the one form
of dynamic dispatch
[`call_stack()`](https://mjfrigaard.github.io/stackcallr/reference/call_stack.md)
follows. Everything else that decides which function to run at call time
stays unresolved, and shows up as a leaf rather than being expanded:

- [`NextMethod()`](https://rdrr.io/r/base/UseMethod.html) calls, since
  the next method depends on the class vector in play at the time.
- S4 and R6 dispatch.
- Functions named only as data, such as those passed to
  [`do.call()`](https://rdrr.io/r/base/do.call.html),
  [`match.fun()`](https://rdrr.io/r/base/match.fun.html), or
  [`Recall()`](https://rdrr.io/r/base/Recall.html).

A plain leaf in the printed tree is a primitive, a function that calls
nothing, or a call that static analysis can’t see through. A function
already expanded elsewhere in the tree is marked `(seen)`, and a call
back to a function on the path from the root is marked `(cycle)`.

## Trimming and labelling the tree

Primitives such as [`length()`](https://rdrr.io/r/base/length.html),
[`c()`](https://rdrr.io/r/base/c.html), and
[`.Internal()`](https://rdrr.io/r/base/Internal.html) fill a tree
quickly. `hide_primitives = TRUE` leaves them out:

``` r

call_stack("mean.default", max_depth = 1, hide_primitives = TRUE)
#> █─mean.default
#> ├─isTRUE
#> ├─sort.int
#> ├─stop
#> ├─unique
#> ├─warning
#> └─stats::median
```

`exclude` drops a function and splices its children up, `prune` drops a
function with everything below it, and `keep` trims the tree to the
paths that lead to names matching a regular expression. These work the
same way in
[`call_tree_dir()`](https://mjfrigaard.github.io/stackcallr/reference/call_tree_dir.md)
and
[`call_tree_app()`](https://mjfrigaard.github.io/stackcallr/reference/call_tree_app.md).

Each node also records the namespace its function is defined in, and the
file and line when the function has source references.
[`print()`](https://rdrr.io/r/base/print.html) shows them on request:

``` r

print(call_stack("mean", max_depth = 1), ns = TRUE)
#> █─base::mean
#> ├─base::mean.Date
#> ├─base::mean.default
#> ├─base::mean.difftime
#> ├─base::mean.POSIXct
#> └─base::mean.POSIXlt
```

[`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) flattens
a tree into one row per node, with a `parent` column pointing at the
calling function’s row:

``` r

head(as.data.frame(call_stack("stats::sd", max_depth = 1)))
#>   id parent depth      name    ns file line  ref
#> 1  1      0     0        sd stats <NA>   NA <NA>
#> 2  2      1     1 as.double  base <NA>   NA <NA>
#> 3  3      1     1 is.factor  base <NA>   NA <NA>
#> 4  4      1     1 is.vector  base <NA>   NA <NA>
#> 5  5      1     1      sqrt  base <NA>   NA <NA>
#> 6  6      1     1       var stats <NA>   NA <NA>
```

## How this differs from `lobstr::cst()`

If the printed trees look familiar, that’s because the block-character
style is the one `lobstr::ast()` uses. The resemblance stops at the
drawing.

`lobstr::cst()` prints the *call stack tree* at the moment you call it:
it walks [`sys.calls()`](https://rdrr.io/r/base/sys.parent.html), the
frames executing right now. You use it from inside running code, usually
mid-debug after [`browser()`](https://rdrr.io/r/base/browser.html) has
dropped you at an error.
[`sys.calls()`](https://rdrr.io/r/base/sys.parent.html),
[`traceback()`](https://rdrr.io/r/base/traceback.html), and
[`rlang::trace_back()`](https://rlang.r-lib.org/reference/trace_back.html)
(which
[`rlang::last_error()`](https://rlang.r-lib.org/reference/last_error.html)
prints) record the same kind of path. It shows exactly one path: the
sequence of calls that got you to that point. A real call stack is
linear, so there are no branches to show.

[`call_stack()`](https://mjfrigaard.github.io/stackcallr/reference/call_stack.md)
(and
[`call_tree_dir()`](https://mjfrigaard.github.io/stackcallr/reference/call_tree_dir.md)
/
[`call_tree_app()`](https://mjfrigaard.github.io/stackcallr/reference/call_tree_app.md))
work from the other direction. They never run the function. They parse
its body and recursively expand everything it *could* call, including
every branch. A generic contributes all of its
[`UseMethod()`](https://rdrr.io/r/base/UseMethod.html) dispatch targets,
not just the one method a particular run happened to hit. The result is
a tree of possibilities, not a record of an execution.

``` r

# mid-debug, "how did execution get here right now"
lobstr::cst()

# no execution at all, "what could this function call, in total"
call_stack("dplyr::select")
```

Reach for `cst()` when you’re already inside the problem. Reach for
[`call_stack()`](https://mjfrigaard.github.io/stackcallr/reference/call_stack.md)
when you want to audit a function you’d rather not execute, or map an
unfamiliar codebase before running any of it.

## Recap

[`call_stack()`](https://mjfrigaard.github.io/stackcallr/reference/call_stack.md)
maps what a function can call without running it. It follows
`pkg::fun()` calls into loaded namespaces, resolves
[`UseMethod()`](https://rdrr.io/r/base/UseMethod.html) dispatch into the
generic’s methods, and marks repeated and cyclic calls. `max_depth`,
`exclude`, `prune`, `keep`, and `hide_primitives` control how much of
the tree you see.

## Learning more

See
[`?call_stack`](https://mjfrigaard.github.io/stackcallr/reference/call_stack.md)
for the full argument reference, and
[`?print.call_stack`](https://mjfrigaard.github.io/stackcallr/reference/print.call_stack.md)
for how the tree is drawn.
