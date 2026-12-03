# stackcallr

`stackcallr` inspects the call tree of an R function without running it.
Point it at a function name and it reads the source to find every
function that function calls, the functions those call, and so on. It
also follows S3 methods reached through
[`UseMethod()`](https://rdrr.io/r/base/UseMethod.html) dispatch.

## Installation

`stackcallr` isn’t on CRAN. Install the development version from GitHub:

``` r

# install.packages("pak")
pak::pak("mjfrigaard/stackcallr")
```

## Usage

[`call_stack()`](https://mjfrigaard.github.io/stackcallr/reference/call_stack.md)
takes the name of a function as a string, bare or namespaced, and
returns the tree of functions it calls. The example below stops two
levels down:

``` r

library(stackcallr)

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

For a generic,
[`call_stack()`](https://mjfrigaard.github.io/stackcallr/reference/call_stack.md)
resolves [`UseMethod()`](https://rdrr.io/r/base/UseMethod.html) dispatch
into the methods defined in the generic’s own namespace
(`all_methods = TRUE` follows every registered method), rather than
stopping at `UseMethod` itself. Every `mean.*` node below is a real
method, ready to be expanded further with a larger `max_depth`:

``` r

call_stack("mean", max_depth = 1)
#> █─mean
#> ├─mean.Date
#> ├─mean.default
#> ├─mean.difftime
#> ├─mean.POSIXct
#> └─mean.POSIXlt
```

Recursion depth is controlled with `max_depth` (default `Inf`, which
follows every call down to primitives or a detected cycle). A function
already expanded elsewhere prints as `(seen)`, and a call back up the
path as `(cycle)`.

## Shiny module trees

[`call_tree_dir()`](https://mjfrigaard.github.io/stackcallr/reference/call_tree_dir.md)
and
[`call_tree_app()`](https://mjfrigaard.github.io/stackcallr/reference/call_tree_app.md)
build the same kind of tree for a Shiny app, either from a directory of
`.R` files on disk or from a `shiny.appobj`. Both take a `modules_only`
argument that prunes the tree down to the functions `root` calls plus
functions calling `NS()` or `moduleServer()`. Deeper wrapper functions
are spliced out, so the modules underneath them stay visible:

``` r

app_dir <- tempfile("app")
dir.create(app_dir)
writeLines(
  'launch <- function() { shinyApp(ui = app_ui(), server = app_server) }',
  file.path(app_dir, "launch.R")
)
writeLines('app_ui <- function() { mod_a_ui("a") }', file.path(app_dir, "app_ui.R"))
writeLines(
  'app_server <- function(input, output, session) { mod_a_server("a") }',
  file.path(app_dir, "app_server.R")
)
writeLines('mod_a_ui <- function(id) { ns <- NS(id) }', file.path(app_dir, "mod_a_ui.R"))
writeLines(
  'mod_a_server <- function(id) { moduleServer(id, function(input, output, session) {}) }',
  file.path(app_dir, "mod_a_server.R")
)

call_tree_dir(app_dir, root = "launch", modules_only = TRUE)
#> █─launch
#> ├─█─app_ui
#> │ └─mod_a_ui
#> └─█─app_server
#>   └─mod_a_server
```

Neither function requires shiny to be installed for `stackcallr` itself
to work; shiny is in `Suggests`, needed only if you’re building a
`shiny.appobj` to pass in.

## Functions

- `call_stack(fn, max_depth = Inf, exclude = NULL, keep = NULL, prune = NULL, hide_primitives = FALSE, all_methods = FALSE)`:
  the main entry point. Resolves `fn` to a function, then recursively
  walks its body via
  [`codetools::findGlobals()`](https://rdrr.io/pkg/codetools/man/findGlobals.html),
  following `pkg::fun()` calls into loaded namespaces and S3 dispatch
  where it finds [`UseMethod()`](https://rdrr.io/r/base/UseMethod.html)
  calls.
- `call_tree_dir(path, root, modules_only = FALSE, exclude = NULL, max_depth = Inf, keep = NULL, prune = NULL, include_ns = NULL, include_defaults = FALSE)`:
  parses a directory of `.R` files and builds the call tree for every
  function in it, without loading or running any of it.
- `call_tree_app(app, app_fun, ui_fun, server_fun, modules_only = FALSE, exclude = NULL, max_depth = Inf, keep = NULL, prune = NULL)`:
  builds the call tree of a Shiny app object by inspecting a
  `shiny.appobj`’s server function and its enclosing environment.
- `print.call_stack(x, ns = FALSE, srcref = FALSE)`: renders the tree
  returned by any of the three, in the style of `lobstr::ast()`,
  optionally with package prefixes and source locations.
- [`as.data.frame.call_stack()`](https://mjfrigaard.github.io/stackcallr/reference/as.data.frame.call_stack.md):
  flattens a tree into one row per node, with `parent` and `depth`
  columns.

The three tree builders also take `exclude`, a character vector of
function names to drop, such as a logging helper that appears under
every node. Each dropped function’s children are spliced up into its
place.
[`call_tree_dir()`](https://mjfrigaard.github.io/stackcallr/reference/call_tree_dir.md)
and
[`call_tree_app()`](https://mjfrigaard.github.io/stackcallr/reference/call_tree_app.md)
also take `prune` (drop a function and its subtree), `keep` (regular
expressions to keep), and `max_depth`;
[`call_tree_dir()`](https://mjfrigaard.github.io/stackcallr/reference/call_tree_dir.md)
adds `include_ns` (show calls to other packages) and `include_defaults`
(read default argument values).
[`call_tree_dir()`](https://mjfrigaard.github.io/stackcallr/reference/call_tree_dir.md)
also reads R6 classes and names each method `Class$method`.

See
[`vignette("stackcallr")`](https://mjfrigaard.github.io/stackcallr/articles/stackcallr.md)
for how
[`call_stack()`](https://mjfrigaard.github.io/stackcallr/reference/call_stack.md)
resolves a function, and
[`vignette("shiny-modules")`](https://mjfrigaard.github.io/stackcallr/articles/shiny-modules.md)
for
[`call_tree_dir()`](https://mjfrigaard.github.io/stackcallr/reference/call_tree_dir.md)
and
[`call_tree_app()`](https://mjfrigaard.github.io/stackcallr/reference/call_tree_app.md).
