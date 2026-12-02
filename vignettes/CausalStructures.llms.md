# Getting Started

Source: [`vignettes/CausalStructures.qmd`](https://github.com/BjarkeHautop/CausalStructures/blob/HEAD/vignettes/CausalStructures.qmd)

This page is a quick tour of the package using the simplest kind of causal graph, the directed acyclic graph (DAG). We assume that you have met DAGs and confounders before. If not, [Why Causal Graphs?](../vignettes/articles/why-causal-graphs.llms.md) is a gentler starting point. You don’t need to know d-separation yet; we’ll introduce it as we go.

``` r
library(CausalStructures)
```

## Constructing a graph

Let’s build a DAG with a confounder `A` that affects both `X` and `Y`, and a mediator `M` between `X` and `Y`:

``` r
dag <- cgraph(A %-->% X + Y, X %-->% M %-->% Y, class = "DAG")
dag
#> DAG with 4 nodes and 4 edges:
#>   nodes: A, M, X, Y
#>   edges:
#>     A --> X, A --> Y, X --> M, M --> Y
```

Each edge is written with an operator such as `%-->%`, `%<->%` or `%o-o%` (see [edge operators](../reference/edge-operators.llms.md)), and `+` fans an edge out to, or in from, several nodes at once. `class` says which kind of graph it is; `"DAG"` is the default (see [Graph Classes](../vignettes/articles/graph-classes.llms.md) for the others).

> **NOTE:**
>
> Every graph is checked against the structural constraints of its class when you construct it. For a DAG, this means all edges are directed (`%-->%`) and there are no cycles. Let’s try to create a DAG with a cycle:
>
> ``` r
> invalid_dag <- cgraph(A %-->% B %-->% C %-->% A)
> #> Error:
> #> ! Invalid DAG:
> #>   - directed cycles are not allowed in DAG
> ```

Since [a picture is worth a thousand words](https://en.wikipedia.org/wiki/A_picture_is_worth_a_thousand_words)[^1], let’s plot our DAG:

``` r
pos <- list(A = c(1, 1), X = c(0, 0), M = c(1, 0), Y = c(2, 0))
plot(dag, layout = pos)
```

![](CausalStructures_files/figure-html/plot-dag-1.png)

Here we placed the nodes by hand. You can also pass a layout algorithm, such as `layout = "stress"`; without `layout`, a DAG is drawn with a layered (Sugiyama) layout. See [Plotting Causal Graphs](../vignettes/articles/plot.llms.md#plot-layouts) for all options.

## Testing conditional independence

A causal graph doesn’t only say what causes what. It also tells us which variables must be statistically independent, before we have seen any data. For DAGs, the rule for reading this off the graph is called *d-separation*. Roughly, `X` and `Y` are d-separated given a set `Z` if every path between them is *blocked* by `Z`. When that happens, `X` and `Y` are independent given `Z`.

> **NOTE:**
>
> A path is blocked by `Z` if it contains a node `W` where either:
>
> - the path passes *through* `W` (`--> W -->`) or *out of* `W` (`<-- W -->`), and `W` is in `Z`; or
> - both arrows point *into* `W` (`--> W <--`, so `W` is a *collider*), and neither `W` nor any of its descendants is in `Z`.
>
> The second rule is the surprising one: conditioning on a collider *opens* the path. We’ll see this in action in [Collider bias](#collider-bias) below.

Let’s ask the graph some questions. Are `X` and `Y` independent?

``` r
d_separated(dag, "X", "Y")
#> [1] FALSE
```

No, there is a directed path `X --> M --> Y`.

If we condition on the mediator `M`, does that make them independent?

``` r
d_separated(dag, "X", "Y", given = "M")
#> [1] FALSE
```

Still no, the backdoor path via `A`, `X <-- A --> Y`, remains open.

What if we condition on both `A` and `M`?

``` r
d_separated(dag, "X", "Y", given = c("A", "M"))
#> [1] TRUE
```

Yes, now all paths are blocked.

## Finding adjustment sets

Now suppose we want to estimate the causal effect of `X` on `Y`. The backdoor path `X <-- A --> Y` introduces confounding bias, so we need to block it by conditioning on a valid adjustment set.

Let’s find one automatically:

``` r
adjustment_set(dag, "X", "Y")
#> [1] "A"
```

`{A}`, as expected: it blocks the backdoor path. Notice that it doesn’t include the mediator `M`; adjusting for `M` would block part of the very effect we want to measure.

We can also verify that a specific set is valid:

``` r
is_valid_adjustment(dag, "X", "Y", "A")
#> [1] TRUE
```

And enumerate all minimal valid adjustment sets:

``` r
all_adjustment_sets(dag, "X", "Y")
#> [[1]]
#> [1] "A"
```

In this case, `{A}` is the only minimal set that blocks the confounding.

## Collider bias

Conditioning on a variable can also open a path. In the M-bias graph below, `M` is a collider on the path `X <-- U1 --> M <-- U2 --> Y`:

``` r
mbias <- cgraph(U1 %-->% X + M, U2 %-->% M + Y, X %-->% Y)
plot(mbias)
```

![](CausalStructures_files/figure-html/mbias-dag-1.png)

`U1` and `U2` are independent, but become dependent once we condition on `M`:

``` r
d_separated(mbias, "U1", "U2")
#> [1] TRUE
d_separated(mbias, "U1", "U2", given = "M")
#> [1] FALSE
```

This means `{M}` is not a valid adjustment set, but the empty set is:

``` r
is_valid_adjustment(mbias, "X", "Y", "M")
#> [1] FALSE
is_valid_adjustment(mbias, "X", "Y", character())
#> [1] TRUE
```

If we also condition on `U1`, the path is blocked, so `{M, U1}` is also valid:

``` r
is_valid_adjustment(mbias, "X", "Y", c("M", "U1"))
#> [1] TRUE
```

## Next steps

This quick guide barely scratched the surface of what you can do with this package:

- For more on working with DAGs in the context of causal identification, see [Causal Identification](../vignettes/articles/causal-identification.llms.md).
- For what each graph class means and how to build one, see [Graph Classes](../vignettes/articles/graph-classes.llms.md); for working with equivalence classes, see [Equivalence Classes](../vignettes/articles/equivalence-classes.llms.md) and [PAG Causal Effects](../vignettes/articles/pag-causal-effects.llms.md).
- To customize plots, see [Plotting Causal Graphs](../vignettes/articles/plot.llms.md).

## Footnotes

[^1]: Especially with causal graphs.
