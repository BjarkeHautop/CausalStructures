# Is the compiled CausalStructures.jl library available?

Source: [`R/session.R`](https://github.com/BjarkeHautop/CausalStructures/blob/HEAD/R/session.R)

## Description

Every function of the package calls the library built (or, with `method = "download"`, downloaded) by [`jlbind::install_library()`](https://bjarkehautop.github.io/jlbind/reference/install_library.html), and errors if it is not available. When it is not, `jlbind::check_bound("CausalStructures")` says why.

## Usage

``` r
julia_ready()
```

## Value

A logical scalar.
