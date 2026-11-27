# Getting Started

Source: [`vignettes/CausalStructures.qmd`](https://github.com/BjarkeHautop/CausalStructures/blob/HEAD/vignettes/CausalStructures.qmd)

This guide shows the basic usage of CausalStructures with directed acyclic graphs (DAGs).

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
plot(dag)
```

![](CausalStructures_files/figure-html/plot-dag-1.png)

For more plotting details and customization options, see [Plotting Causal Graphs](../vignettes/articles/plot.llms.md).

## Testing conditional independence

A central question in causal inference is whether two variables are conditionally independent. For DAGs, this is determined using *d-separation*.

Are `X` and `Y` independent?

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

## Next steps

This quick guide barely scratched the surface of what you can do with this package:

- For more on working with DAGs in the context of causal identification, see [Causal Identification](../vignettes/articles/causal-identification.llms.md).
- For what each graph class means and how to build one, see [Graph Classes](../vignettes/articles/graph-classes.llms.md); for working with equivalence classes, see [Equivalence Classes](../vignettes/articles/equivalence-classes.llms.md) and [PAG Causal Effects](../vignettes/articles/pag-causal-effects.llms.md).
- To customize plots, see [Plotting Causal Graphs](../vignettes/articles/plot.llms.md).

## Footnotes

[^1]: Especially with causal graphs.
