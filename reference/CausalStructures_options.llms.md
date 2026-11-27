# Package options

Source: [`R/session.R`](https://github.com/BjarkeHautop/CausalStructures/blob/HEAD/R/session.R)

## Description

Settings that change how `CausalStructures` behaves: one option, set with `options()`, and the number of threads, set with an environment variable.

## Options

`CausalStructures.open`  
Logical, default `TRUE`. Default for the `open` argument of [`ancestors()`](node-queries.llms.md), [`descendants()`](node-queries.llms.md), [`possible_ancestors()`](possible-queries.llms.md), [`possible_descendants()`](possible-queries.llms.md), [`anteriors()`](anteriors.llms.md), and [`posteriors()`](anteriors.llms.md): `TRUE` (open definition) excludes the query node itself from the result, `FALSE` (closed definition) includes it.

## Number of threads

[`count_dags()`](equivalence.llms.md), [`enumerate_dags()`](equivalence.llms.md), [`enumerate_mags()`](enumerate_mags.llms.md), [`pagcauses()`](pagcauses.llms.md), [`all_backdoor_sets()`](all_backdoor_sets.llms.md), [`all_adjustment_sets()`](all_adjustment_sets.llms.md), and [`all_frontdoor_sets()`](all_frontdoor_sets.llms.md) can search in parallel. By default they use one thread. To use more, set `JULIA_NUM_THREADS` to a number, or to `"auto"` for one thread per core, before loading the package:

``` r
Sys.setenv(JULIA_NUM_THREADS = "auto")
library(CausalStructures)
```

To make this permanent, set it in your `.Renviron` file instead. The number cannot be changed once the package is loaded, so restart R to change it.
