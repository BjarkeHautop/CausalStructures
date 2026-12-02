# PAG Causal Effects

Source: [`vignettes/articles/pag-causal-effects.qmd`](https://github.com/BjarkeHautop/CausalStructures/blob/HEAD/vignettes/articles/pag-causal-effects.qmd)

Suppose you have run a causal discovery algorithm that allows for hidden confounders. What comes back is not a single graph but a PAG: a summary of every MAG that fits the data equally well, with circle marks wherever the data couldn’t decide. Can you still estimate causal effects?

Sometimes yes, sometimes only partially, and sometimes not at all. This guide shows how to tell which case you’re in. It builds on [Equivalence Classes](../../vignettes/articles/equivalence-classes.llms.md) and [Causal Identification](../../vignettes/articles/causal-identification.llms.md).

``` r
library(CausalStructures)
```

## Adjustment with a PAG

Consider the MAG from [Equivalence Classes](../../vignettes/articles/equivalence-classes.llms.md), where `A` and `B` share a hidden common cause, and `C` and `B` each cause their successor, with an added direct effect `A --> D`:

``` r
mag <- cgraph(A %<->% B, C %-->% B %-->% D, A %-->% D, class = "MAG")
pag <- mag_to_pag(mag)
plot(pag)
```

![](pag-causal-effects_files/figure-html/plot-pag-1.png)

The resulting PAG contains the circle-marked edge `A o-> B`. Depending on which MAG in the equivalence class is the true graph, this edge can correspond to either `A --> B` or `A <-> B`.

Consequently, `backdoor_set()` cannot determine an adjustment set from the PAG alone:

``` r
is.null(backdoor_set(pag, "A", "D"))
#> [1] TRUE
```

In particular, whether `B` needs to be included in an adjustment set depends on how the circle at `A` is resolved.

Not every effect here is uncertain. For the effect of `B` on `D`, the PAG admits an adjustment set that is valid for every MAG in the equivalence class. The generalized adjustment criterion (GAC) can therefore be applied directly to the PAG with `all_adjustment_sets()`:

``` r
all_adjustment_sets(pag, "B", "D", minimal = FALSE)
#> [[1]]
#> [1] "A"
#> 
#> [[2]]
#> [1] "A" "C"
```

## When the answer depends on the MAG

For the effect of `A` on `D`, no single adjustment set works for every MAG. But we can still ask: for each MAG the true graph *could* be, which adjustment set would be valid? `pagcauses()` considers MAGs compatible with the PAG and returns adjustment sets that are valid in at least one such MAG ([Wang et al. 2025](#ref-wang2025pagcauses)):

``` r
pagcauses(pag, "A", "D")
#> [[1]]
#> character(0)
#> 
#> [[2]]
#> [1] "B"
#> 
#> [[3]]
#> [1] "B" "C"
```

For this example, the empty set is valid when `A --> B`, since there is then no backdoor path from `A` to `D` through `B`. When `A <-> B`, `B` must instead be included to block the path through the hidden common cause. Thus `{B}` is a valid adjustment set in that case; nonminimal supersets such as `{B, C}` may also be returned when they are valid.

So the PAG doesn’t tell us *the* answer, but it narrows it down to a short list. If you estimate the effect once for each set, the true effect is among your estimates (up to estimation error). If they all roughly agree, the uncertainty in the graph doesn’t matter for your question.

The same procedure applies when the ambiguity occurs elsewhere in the graph. For example:

``` r
pagcauses(pag, "C", "D")
#> [[1]]
#> character(0)
```

If there is no MAG compatible with the PAG in which `D` can have a causal effect on `A`, `pagcauses()` returns no possible causal effect:

``` r
pagcauses(pag, "D", "A")
#> list()
```

This is consistent with `possible_ancestors()`.

> **NOTE:**
>
> `pagcauses()`, `possible_local_structures()`, and `maximal_local_mag()` assume that the PAG has no selection bias, matching the assumptions in the source papers. Selection bias shows up as an undirected edge in a PAG, and all three functions throw an error if the PAG has one:
>
> ``` r
> selection_pag <- cgraph(A %---% B %---% C %---% D %---% A, class = "PAG")
> pagcauses(selection_pag, "A", "B")
> #> Error:
> #> ! pagcauses (Wang, Tao, Qin & Zhou 2025) assumes no selection variables (no undirected edges)
> ```

> **NOTE:**
>
> One could enumerate all MAGs with `enumerate_mags()` and apply `backdoor_set()` to each one. However, the number of MAGs in a Markov equivalence class grows as $O(3^{(d^2-d)/2})$ with the number of nodes $d$.
>
> `pagcauses()` avoids constructing these MAGs. Instead, it uses graphical conditions to check whether a candidate adjustment set can be valid for a MAG compatible with the PAG. This reduces the complexity to $O(5^d d^6)$ ([Wang et al. 2025, sec. 3.4](#ref-wang2025pagcauses)).
>
> Depending on your graph size, the brute force approach could of course still be faster in practice.

## Local structures

`pagcauses()` builds on a smaller graphical primitive: `possible_local_structures()`. For a single node `x`, this function enumerates which subsets of its circle-marked neighbors could resolve to `x <-> v`, with the remaining circle-marked edges resolving to `x --> v`, in some consistent MAG ([Wang et al. 2023](#ref-wang2023localbk)):

``` r
possible_local_structures(pag, "A")
#> [[1]]
#> character(0)
#> 
#> [[2]]
#> [1] "B"
```

`A` has one circle-marked neighbor, `B`, so there are two local structures: the empty set, corresponding to `A --> B`, and `{B}`, corresponding to `A <-> B`. Pairing a local structure with `maximal_local_mag()` resolves the edges around `A` implied by this local background knowledge:

``` r
plot(maximal_local_mag(pag, "A", character()))
```

![](pag-causal-effects_files/figure-html/maximal-local-mag-1.png)

``` r
plot(maximal_local_mag(pag, "A", "B"))
```

![](pag-causal-effects_files/figure-html/maximal-local-mag-b-1.png)

These correspond to the two cases considered by `pagcauses(pag, "A", "D")`: the first gives `{}` as a valid adjustment set for `A` and `D`, while the second gives `{B}`. The result is returned as an `UNKNOWN` graph rather than a MAG, since local background knowledge about one node need not resolve every circle in the graph.

## General identification

The methods above are each sufficient, not necessary: an effect can be identifiable even when no adjustment set exists. `idp()` and `cidp()` implement the IDP/CIDP algorithms of Jaber et al. ([2022](#ref-jaber2022causal)), the PAG analogues of `id()` and `idc()` (see [General identification](../../vignettes/articles/causal-identification.llms.md#general-identification)): they decide identifiability of $P(y \mid do(x))$ and $P(y \mid do(x), z)$ from a PAG and, when identifiable, return the estimand.

Consider a MAG where `A` confounds `X`, `B --> X`, and `X` causes `Y`, and view its Markov equivalence class:

``` r
mag3 <- cgraph(B %-->% X, A %<->% X, A %-->% Y, X %-->% Y, class = "MAG")
pag3 <- mag_to_pag(mag3)
plot(pag3)
```

![](pag-causal-effects_files/figure-html/plot-pag3-1.png)

We can then check whether the effect of `X` on `Y` is identifiable with `idp()`:

``` r
idp(pag3, "X", "Y")
#> [1] "Σ_{A, B} (P(A, B, X, Y) / P(X | A, B))"
```

The effect is identifiable, and conditioning on `A` also identifies the conditional effect:

``` r
cidp(pag3, "X", "Y", given = "A")
#> [1] "(Σ_{B} (P(A, B, X, Y) / P(X | A, B))) / P(A)"
```

## References

Jaber, Amin, Adele Ribeiro, Jiji Zhang, and Elias Bareinboim. 2022. “Causal Identification Under Markov Equivalence: Calculus, Algorithm, and Completeness.” In *Advances in Neural Information Processing Systems*, edited by S. Koyejo, S. Mohamed, A. Agarwal, D. Belgrave, K. Cho, and A. Oh, vol. 35. Curran Associates, Inc. <https://doi.org/10.52202/068431-0266>.

Wang, Tian-Zuo, Tian Qin, and Zhi-Hua Zhou. 2023. “Sound and Complete Causal Identification with Latent Variables Given Local Background Knowledge.” *Artificial Intelligence* 322: 103964.

Wang, Tian-Zuo, Lue Tao, Tian Qin, and Zhi-Hua Zhou. 2025. “Estimating Possible Causal Effects with Latent Variables via Adjustment and Novel Rule Orientation.” *Artificial Intelligence* 347: 104387.
