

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

Install CausalStructures from GitHub:

``` r
pak::pak("BjarkeHautop/CausalStructures")
```

CausalStructures needs [Julia](https://julialang.org/) (\>= 1.13); see
https://julialang.org/install/ for the recommended way to install Julia.
Once the package is installed, build the compiled CausalStructures.jl
library it calls with

``` r
jlbind::install_library()
```

This takes a few minutes while Julia downloads and compiles the
dependencies, and needs to be redone after installing or updating
CausalStructures (or any other package built on
[jlbind](https://github.com/BjarkeHautop/jlbind), since they share one
compiled library). Pass `julia = "/path/to/julia"` (or set the `JULIA`
environment variable) to use a Julia other than the one on the `PATH`.

The compiled library uses the runtime of the Julia that built it, so run
`jlbind::install_library(force = TRUE)` again if that Julia is removed
(for example by a `juliaup` update).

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

`adjustment_set()` finds a set of variables that identifies the causal
effect of `X` on `Y`, here via the O-set, which minimizes the asymptotic
variance of the effect estimator:

``` r
adjustment_set(dag, "X", "Y", type = "optimal")
#> [1] "N"
```

If `U` is unobserved, we can project it out to obtain an ADMG over the
observed variables, replacing `U` with a bidirected edge `M <-> X` that
captures its confounding effect. We can then enumerate all valid
adjustment sets under the generalized adjustment criterion:

``` r
admg <- latent_project(dag, "U")
all_adjustment_sets(admg, "X", "Y")
#> [[1]]
#> [1] "M"
#> 
#> [[2]]
#> [1] "N"
```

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
