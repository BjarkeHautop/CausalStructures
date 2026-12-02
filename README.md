

<!-- README.md is generated from README.qmd. Please edit that file -->

# CausalStructures <picture><source media="(prefers-color-scheme: dark)" srcset="man/figures/logo.png" /><img src="man/figures/logo-light.png" align="right" height="139" alt="CausalStructures logo" /></picture>

<!-- badges: start -->

[![Codecov test
coverage](https://codecov.io/gh/BjarkeHautop/CausalStructures/graph/badge.svg)](https://app.codecov.io/gh/BjarkeHautop/CausalStructures)
[![R-CMD-check](https://github.com/BjarkeHautop/CausalStructures/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/BjarkeHautop/CausalStructures/actions/workflows/R-CMD-check.yaml)
<!-- badges: end -->

CausalStructures is an R binding to the Julia package
[CausalStructures.jl](https://github.com/BjarkeHautop/CausalStructures.jl),
for representing, validating, and reasoning about causal graphs

## Installation

Install the latest release of CausalStructures, then download the
pre-built library of CausalStructures.jl it calls (for Linux, macOS and
Windows; no Julia needed):

``` r
pak::pak("BjarkeHautop/CausalStructures@*release")
jlbind::install_library("CausalStructures", method = "download")
```

To build the library yourself instead, which takes a few minutes and is
needed for the development version, install
[Julia](https://julialang.org/install/) (\>= 1.13) and run:

``` r
pak::pak("BjarkeHautop/CausalStructures") # development version
jlbind::install_library()
```

Either way, run `jlbind::install_library()` again (with the same
arguments) after updating CausalStructures. A library you built uses the
Julia that built it, so rerun `jlbind::install_library(force = TRUE)` if
that Julia is removed (e.g. by a `juliaup` update).

## Where to start

- **New to causal graphs?** [Why Causal
  Graphs?](https://bjarkehautop.github.io/CausalStructures/vignettes/articles/why-causal-graphs.html)
  explains what they are and why they matter, using a small example you
  can run.
- **Know DAGs, new to the package?** [Getting
  Started](https://bjarkehautop.github.io/CausalStructures/vignettes/CausalStructures.html)
  is a quick tour of the core functions.
- **Know DAGs, but not the other graph classes?** [Graph
  Classes](https://bjarkehautop.github.io/CausalStructures/vignettes/articles/graph-classes.html)
  explains what each class means, [Equivalence
  Classes](https://bjarkehautop.github.io/CausalStructures/vignettes/articles/equivalence-classes.html)
  introduces CPDAGs, MPDAGs, MAGs, and PAGs, and [Causal
  Identification](https://bjarkehautop.github.io/CausalStructures/vignettes/articles/causal-identification.html)
  introduces ADMGs.
- **Have a specific problem?** Use the table below to find the right
  graph class, then look at the articles or search the
  [reference](https://bjarkehautop.github.io/CausalStructures/reference/index.html).

## Which graph do I need?

| Your situation | Use |
|----|----|
| You know the full causal structure | `"DAG"` |
| …but some common causes are unmeasured | `"ADMG"`, or `latent_project()` a DAG |
| A discovery algorithm gave you a Markov equivalence class, assuming no hidden confounders | `"CPDAG"` |
| …and you also know the direction of some edges | `"MPDAG"` |
| A discovery algorithm gave you an equivalence class that allows hidden confounders | `"PAG"` |
| A single member of such a class | `"MAG"` |
| Something else, or you don’t want structural checks | `"UNKNOWN"` |

Pass the class to `cgraph()` as `class`. [Equivalence
Classes](https://bjarkehautop.github.io/CausalStructures/vignettes/articles/equivalence-classes.html)
explains the middle rows in more detail.

## Graph types

The following graph types are supported, shown here following the
abstract type hierarchy from CausalStructures.jl:

    CausalGraph
    ├─ DAG            Directed Acyclic Graph
    ├─ UG             Undirected Graph
    ├─ AbstractPDAG   All Partially Directed Acyclic Graphs
    │  ├─ PDAG        Partially Directed Acyclic Graph
    │  ├─ CPDAG       Completed Partially Directed Acyclic Graph
    │  └─ MPDAG       Maximally Oriented Partially Directed Acyclic Graph
    ├─ ADMG           Acyclic Directed Mixed Graph
    ├─ AbstractAG     All Ancestral Graphs
    │  ├─ AG          Ancestral Graph
    │  └─ MAG         Maximal Ancestral Graph
    ├─ PAG            Partial Ancestral Graph
    └─ UNKNOWN        No structural constraints

Each graph class encodes structural constraints, such as no cycles,
closed under Meek’s rules, etc., and these constraints are verified on
construction.

## Example

First, we define a causal graph using the `cgraph()` function, giving
its edges and its class:

``` r
library(CausalStructures)

dag <- cgraph("U --> X + M, M --> N, N --> Y, X --> Y", class = "DAG")

# Alternatively, wrap the edges in %...%, and then not use a string:
cgraph(U %-->% X + M, M %-->% N, N %-->% Y, X %-->% Y, class = "DAG")
#> DAG with 5 nodes and 5 edges:
#>   nodes: M, N, U, X, Y
#>   edges:
#>     U --> X, U --> M, M --> N, N --> Y, X --> Y
```

To estimate the causal effect of `X` on `Y` from data, we need to adjust
for (condition on) the right variables. `adjustment_set()` finds such a
set. By default it returns the *optimal* adjustment set (the O-set): of
all valid sets, it is the one that gives the most precise estimate:

``` r
adjustment_set(dag, "X", "Y", type = "optimal")
#> [1] "N"
```

Adjusting for `N` blocks the confounding path
`X <-- U --> M --> N --> Y`. Of the variables that would block it (`U`,
`M`, or `N`), `N` is closest to `Y`, so it explains the most variation
in `Y` and gives the most precise estimate.

If `U` is unobserved, we can project it out to obtain an ADMG over the
observed variables, replacing `U` with a bidirected edge `M <-> X` that
captures its confounding effect. We can then list every minimal valid
adjustment set, using the generalized adjustment criterion, which works
on graphs with hidden confounders like this one:

``` r
admg <- latent_project(dag, "U")
all_adjustment_sets(admg, "X", "Y")
#> [[1]]
#> [1] "M"
#> 
#> [[2]]
#> [1] "N"
```

Either `M` or `N` on its own blocks the confounding path
`X <-> M --> N --> Y` that `U` left behind, so both are valid.

Any graph class can be plotted, here placing the nodes by hand and
drawing the DAG and the ADMG side by side:

``` r
pos <- list(U = c(0, 1), X = c(0, 0), M = c(1, 1), N = c(2, 1), Y = c(2, 0))
cgraph_plot(dag, layout = pos, main = "DAG") |
  cgraph_plot(admg, layout = pos, main = "ADMG after projecting out U")
```

<!-- Linked by hand, as Quarto's GFM output drops the alt text of plots. -->

![The DAG and the ADMG obtained by projecting out U, side by
side.](man/figures/README-plot-1.png)

See the [documentation
site](https://bjarkehautop.github.io/CausalStructures/) for the full
documentation.

## Multi-threading

Some algorithms (`all_backdoor_sets()`, `all_adjustment_sets()`,
`all_frontdoor_sets()`, `enumerate_dags()`, `count_dags()`,
`enumerate_mags()`, `pagcauses()`) can use multiple threads. To do so,
set the `JULIA_NUM_THREADS` environment variable (a number, or `"auto"`
for one per core) *before* loading the package, for example in your
`.Renviron` file or with

``` r
Sys.setenv(JULIA_NUM_THREADS = "4")
library(CausalStructures)
```
