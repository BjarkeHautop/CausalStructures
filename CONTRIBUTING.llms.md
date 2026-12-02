# Contributing to CausalStructures

Source: [`.github/CONTRIBUTING.md`](https://github.com/BjarkeHautop/CausalStructures/blob/HEAD/.github/CONTRIBUTING.md)

Contributions are very welcome, whether that’s a bug report, a fix to a typo in these docs, or a new function. This page explains how the repository is set up and what a pull request needs. If anything here is unclear or out of date, that’s a bug too, so please [open an issue](https://github.com/BjarkeHautop/CausalStructures/issues)!

## R package or Julia package?

The algorithms live in the Julia package [CausalStructures.jl](https://github.com/BjarkeHautop/CausalStructures.jl), and every function in this package is a single call into a compiled library of it (see [Design](https://bjarkehautop.github.io/CausalStructures/vignettes/articles/design.html#why-is-there-a-compiled-library)). So:

- If a function gives a wrong answer for a valid graph, or you’d like a new algorithm, the change most likely belongs in [CausalStructures.jl](https://github.com/BjarkeHautop/CausalStructures.jl).
- Anything about the R interface belongs here: how arguments are converted, the edge-operator syntax, plotting, error messages, and these docs.

When in doubt, open an issue here and we’ll work it out.

## Getting started

Fork the [repository](https://github.com/BjarkeHautop/CausalStructures) on GitHub and clone your fork. Building the compiled library needs [Julia](https://julialang.org/install/) (\>= 1.13) on your `PATH` and the [jlbind](https://github.com/BjarkeHautop/jlbind) R package. From the repository root, build a development library with:

``` r
jlbind::build_library()
```

This compiles the binding package in `inst/julia/` into `.jlbind/`, which `pkgload::load_all()` then uses. To build against a local checkout of CausalStructures.jl instead of its release, pass its path: `jlbind::build_library(develop = "../CausalStructures.jl")`.

Each R function calls a function declared with `@rcall` in `inst/julia/src/CausalStructuresBindings.jl`. After adding one, or changing its arguments, run `jlbind::update_entrypoints()` to regenerate `R/jlbind-wrappers.R`, then rebuild the library.

## Testing

Tests use [testthat](https://testthat.r-lib.org/) and live in `tests/testthat/`. To run the whole suite:

``` r
pkgload::load_all()
testthat::test_dir("tests/testthat")
```

or a single file, with `testthat::test_file("tests/testthat/test-julia.R")`. Tests that need the compiled library are skipped if it isn’t available, so check that `julia_ready()` is `TRUE` first.

Please add or update tests for any change in behavior.

## Documentation, formatting and linting

The help pages are generated with [roxygen2](https://roxygen2.r-lib.org/), so run `roxygen2::roxygenise()` after changing a roxygen comment. `README.md` is rendered from `README.qmd` with `devtools::build_readme()`.

This documentation site is built with [quartodown](https://bjarkehautop.github.io/quartodown/). To build the site run

``` r
quartodown::build_site()
```

Code is formatted with [air](https://posit-dev.github.io/air/) and linted with [jarl](https://github.com/etiennebacher/jarl), and markdown and Quarto files are formatted with [panache](https://github.com/jolars/panache). These are set up as hooks in `.pre-commit-config.yaml`, together with checks that the help pages and `README.md` are up to date, so you can run all of them with either [prek](https://github.com/j178/prek) or [pre-commit](https://pre-commit.com/):

``` bash
prek run --all-files        # or: pre-commit run --all-files
```

To run the hooks automatically on every commit, run `prek install` (or `pre-commit install`) once.

## Changelog

Please add an entry for every user-visible change under the development version at the top of `NEWS.md`.
