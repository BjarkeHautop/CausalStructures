# Causal Identification

Source: [`vignettes/articles/causal-identification.qmd`](https://github.com/BjarkeHautop/CausalStructures/blob/HEAD/vignettes/articles/causal-identification.qmd)

This guide expands on the [Getting Started](../../vignettes/CausalStructures.llms.md) guide with more advanced identification techniques.

``` r
library(CausalStructures)
```

## Adjustment strategies

`adjustment_set()` supports three different strategies for finding adjustment sets. Let’s build a DAG with multiple confounders and mediators, Figure 6.5 of Peters et al. ([2017](#ref-peters2017elements)):

``` r
dag <- cgraph(
  C %-->% X,
  A %-->% X + K,
  X %-->% F + D,
  K %-->% Y,
  D %-->% Y + G,
  Y %-->% H
)
plot(dag)
```

![](causal-identification_files/figure-html/example-dag-1.png)

**Parents strategy**: Adjusts for all parents of `X`. Simple but often includes unnecessary variables:

``` r
adjustment_set(dag, "X", "Y", type = "parents")
#> [1] "A" "C"
```

**Backdoor strategy**: Applies Pearl’s backdoor criterion to find valid adjustment sets that block all confounding paths:

``` r
adjustment_set(dag, "X", "Y", type = "backdoor")
#> [1] "A"
```

**Optimal strategy** (default): Computes the O-set, which minimizes the asymptotic variance of the causal effect estimator:

``` r
adjustment_set(dag, "X", "Y", type = "optimal")
#> [1] "K"
```

## Minimal separator

Sometimes we need the smallest set of variables that d-separates two nodes. `minimal_separator()` finds one:

``` r
minimal_separator(dag, "X", "Y")
#> [1] "A" "D"
```

The `restrict` argument limits the search to a specific pool of variables:

``` r
minimal_separator(dag, "X", "Y", restrict = c("D", "K"))
#> [1] "D" "K"
```

The `include` argument forces certain variables to always be in the result:

``` r
minimal_separator(dag, "X", "Y", include = "K")
#> [1] "D" "K"
```

## Frontdoor adjustment

When confounders are unobserved, the backdoor criterion doesn’t apply. Consider a graph where an unobserved confounder `U` affects both the treatment `X` and outcome `Y`:

``` r
dag2 <- cgraph(U %-->% X + Y, X %-->% M %-->% Y)
pos2 <- list(U = c(1, 1), X = c(0, 0), M = c(1, 0), Y = c(2, 0))
plot(dag2, layout = pos2)
```

![](causal-identification_files/figure-html/frontdoor-dag-1.png)

The mediator `M` is a descendant of `X`, so adjusting for it violates the backdoor criterion:

``` r
is_valid_backdoor(dag2, "X", "Y", "M")
#> [1] FALSE
```

However, `M` intercepts every causal path from `X` to `Y` and is itself unconfounded; this is exactly the *frontdoor criterion*:

``` r
is_valid_frontdoor(dag2, "X", "Y", "M")
#> [1] TRUE
```

``` r
frontdoor_set(dag2, "X", "Y")
#> [1] "M"
```

## Instrumental variables

When hidden confounders block backdoor adjustment and no suitable mediator exists for the frontdoor criterion, an *instrumental variable* (IV) can still identify the causal effect. An instrument `Z` must satisfy two conditions: it must be associated with the treatment `X` (relevance), and it can only affect the outcome `Y` through `X` (exclusion restriction).

Consider a graph where `U` is an unobserved confounder and `Z` is an available instrument, but there is no mediator on the path from `X` to `Y`:

``` r
dag3 <- cgraph(U %-->% X + Y, Z %-->% X %-->% Y)
pos3 <- list(Z = c(0, 0), X = c(1, 0), Y = c(2, 0), U = c(1.5, 1))
plot(dag3, layout = pos3)
```

![](causal-identification_files/figure-html/iv-dag-1.png)

Without a mediator, the frontdoor criterion cannot apply here:

``` r
is_valid_frontdoor(dag3, "X", "Y", "Z")
#> [1] FALSE
```

However, `Z` is a valid instrument since it is d-connected to `X`, and d-separated from `Y` once the causal edge `X --> Y` is removed, so it can only affect `Y` through `X`:

``` r
is_valid_iv(dag3, "X", "Y", "Z")
#> [1] TRUE
```

An instrument may also only be valid conditionally on a set of variables. Here `W` confounds `Z` and `Y`, so `Z` is an instrument only once we condition on `W`:

``` r
dag4 <- cgraph(W %-->% Z + Y, Z %-->% X %-->% Y, U %-->% X + Y)
pos4 <- list(W = c(1, 1), Z = c(0, 0), X = c(1, 0), Y = c(2, 0), U = c(1.5, -1))
plot(dag4, layout = pos4)
```

![](causal-identification_files/figure-html/conditional-iv-dag-1.png)

``` r
is_valid_iv(dag4, "X", "Y", "Z")
#> [1] FALSE
is_valid_iv(dag4, "X", "Y", "Z", given = "W")
#> [1] TRUE
```

`iv_set()` searches for an instrument together with a conditioning set that makes it valid, and `restrict` limits both to the observed variables:

``` r
iv_set(dag4, "X", "Y")
#> $z
#> [1] "Z"
#> 
#> $given
#> [1] "W"
is.null(iv_set(dag4, "X", "Y", restrict = c("Z", "X", "Y")))
#> [1] TRUE
```

## ADMG adjustment

In an ADMG (acyclic directed mixed graph), bidirected edges `<->` represent hidden common causes directly, without explicitly keeping the unobserved nodes in the graph. An ADMG arises naturally by projecting unobserved variables out of a DAG with `latent_project()`. Let’s project `U` out of `dag3`:

``` r
admg <- latent_project(dag3, "U")
plot(admg, layout = pos3)
```

![](causal-identification_files/figure-html/latent-project-1.png)

Removing `U` introduces `X <-> Y`, which captures its confounding effect. The functions discussed above also work on ADMGs, e.g.:

``` r
is_valid_iv(admg, "X", "Y", "Z")
#> [1] TRUE
```

## General identification

The methods discussed above are each sufficient, not necessary. CausalStructures also implements the ID algorithm of Shpitser and Pearl ([2008](#ref-shpitser2008complete)), which returns the estimand as a formula.

On a graph with an observed confounder, it recovers the familiar g-formula:

``` r
dag5 <- cgraph(Z %-->% X + Y, X %-->% Y)
id(dag5, "X", "Y")
#> [1] "Σ_{Z} P(Y | X, Z) P(Z)"
```

Unlike the criteria above, `id()` also works when no adjustment set exists at all. Recall the front-door graph from before, where `U` is an unobserved confounder of `X` and `Y`, and `M` mediates the effect of `X` on `Y`:

``` r
plot(dag2, layout = pos2)
```

![](causal-identification_files/figure-html/id-frontdoor-dag-1.png)

Projecting `U` out gives an ADMG with no valid adjustment set, yet `id()` still identifies the effect through the mediator:

``` r
admg2 <- latent_project(dag2, "U")
id(admg2, "X", "Y")
#> [1] "Σ_{M} P(M | X) (Σ_{X'} P(X') P(Y | M, X'))"
```

which is the standard front-door adjustment formula. The primed `X'` is a summation index distinct from the intervened value of `X`, following the usual convention.

Another case without an adjustment set is a time-varying treatment. Here `A0` and `A1` are treatments at two time points, and `L1` is affected by `A0` and affects `A1`:

``` r
dag6 <- cgraph(
  L0 %-->% A0 + L1 + Y,
  A0 %-->% L1 + A1 + Y,
  L1 %-->% A1 + Y,
  A1 %-->% Y
)
plot(dag6)
```

![](causal-identification_files/figure-html/time-varying-dag-1.png)

`L1` confounds the effect of `A1`, but is also a mediator of `A0`, so no adjustment set exists for the joint effect of `A0` and `A1`:

``` r
is.null(adjustment_set(dag6, c("A0", "A1"), "Y"))
#> [1] TRUE
```

`id()` returns the g-formula for time-varying treatments:

``` r
id(dag6, c("A0", "A1"), "Y")
#> [1] "Σ_{L0, L1} P(L0) P(L1 | A0, L0) P(Y | A0, A1, L0, L1)"
```

`id()` can also detect non-identifiability. Recall the instrument graph from before, with `U` projected out:

``` r
plot(admg, layout = pos3)
```

![](causal-identification_files/figure-html/id-not-identifiable-admg-1.png)

Here the causal effect cannot be identified:

``` r
is.null(id(admg, "X", "Y"))
#> [1] TRUE
```

`idc()` extends `id()` to conditional effects $P(y \mid do(x), z)$:

``` r
idc(admg2, "X", "Y", given = "M")
#> [1] "Σ_{X'} P(X') P(Y | M, X')"
```

## References

Peters, Jonas Martin, Dominik Janzing, and Bernhard Schölkopf. 2017. *Elements of Causal Inference: Foundations and Learning Algorithms: Foundations and Learning Algorithms*. Adaptive Computation and Machine Learning Series. MIT Press.

Shpitser, Ilya, and Judea Pearl. 2008. “Complete Identification Methods for the Causal Hierarchy.” *Journal of Machine Learning Research* 9: 1941–79.
