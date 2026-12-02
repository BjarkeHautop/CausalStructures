# Equivalence Classes

Source: [`vignettes/articles/equivalence-classes.qmd`](https://github.com/BjarkeHautop/CausalStructures/blob/HEAD/vignettes/articles/equivalence-classes.qmd)

So far we have assumed that you know the causal graph. Often you don’t, and you’d like to learn it from data instead (*causal discovery*). Unfortunately, data alone usually can’t tell you which way every arrow points: `X --> Y` and `X <-- Y` imply exactly the same independences, so no amount of observational data can tell them apart.

What you can learn from data is therefore a *set* of graphs that all fit equally well, called an *equivalence class*. This guide covers the graph classes that represent such classes, and shows that you can often still answer causal questions without knowing which member of the class is the true graph.

``` r
library(CausalStructures)
```

## Equivalence classes of DAGs

A PDAG (partially directed acyclic graph) is a graph whose edges may be directed or undirected, with no directed cycles. Two DAGs are Markov equivalent if and only if they have the same skeleton and the same v-structures (unshielded colliders).

Each Markov equivalence class of DAGs has a unique CPDAG (completed partially directed acyclic graph) representation. In a CPDAG, an edge is directed precisely when it has the same orientation in every DAG in the equivalence class; otherwise it remains undirected.

Given a DAG, `dag_to_cpdag()` computes its CPDAG:

``` r
dag <- cgraph(C %-->% X, A %-->% X + Y, Y %-->% Z)
cpdag <- dag_to_cpdag(dag)
pos <- list(C = c(0, 0), A = c(2, 0), X = c(1, -1), Y = c(3, -1), Z = c(4, -2))
plot(cpdag, layout = pos)
```

![](equivalence-classes_files/figure-html/plot-cpdag-1.png)

The v-structure `C --> X <-- A` appears in every DAG in the equivalence class and therefore remains directed. The edges `A --- Y` and `Y --- Z` are undirected because no v-structure or Meek rule forces their orientation.

`count_dags()` tells us how many DAGs are in the class, and `enumerate_dags()` lists them all:

``` r
count_dags(cpdag)
#> [1] 3
```

``` r
enumerate_dags(cpdag)
#> [[1]]
#> DAG with 5 nodes and 4 edges:
#>   nodes: A, C, X, Y, Z
#>   edges:
#>     A --> X, C --> X, A --> Y, Y --> Z
#> 
#> [[2]]
#> DAG with 5 nodes and 4 edges:
#>   nodes: A, C, X, Y, Z
#>   edges:
#>     Y --> A, A --> X, C --> X, Y --> Z
#> 
#> [[3]]
#> DAG with 5 nodes and 4 edges:
#>   nodes: A, C, X, Y, Z
#>   edges:
#>     Y --> A, A --> X, C --> X, Z --> Y
```

When you need one concrete DAG to work with, `dag_from_pdag()` picks one:

``` r
dag_from_pdag(cpdag)
#> DAG with 5 nodes and 4 edges:
#>   nodes: A, C, X, Y, Z
#>   edges:
#>     C --> X, A --> X, A --> Y, Y --> Z
```

You can compute adjustment sets on a CPDAG, and the result is valid for every DAG in the equivalence class:

``` r
all_adjustment_sets(cpdag, "X", "Z")
#> [[1]]
#> [1] "A"
#> 
#> [[2]]
#> [1] "Y"
```

An MPDAG (maximally oriented partially directed acyclic graph) can, for instance, arise when background knowledge is incorporated during causal discovery, orienting some edges of a CPDAG.

`meek_closure()` propagates all further orientations implied by Meek’s rules on a PDAG to obtain an MPDAG:

``` r
pdag <- cgraph(C %---% X, A %-->% X, A %---% Y, Y %-->% Z, class = "PDAG")
plot(pdag, layout = pos)
```

![](equivalence-classes_files/figure-html/pdag-1.png)

``` r
mpdag <- meek_closure(pdag)
cgraph_plot(mpdag, layout = pos) |>
  style_edges(col = "#DC143C", lwd = 3, edges = X %-->% C)
```

![](equivalence-classes_files/figure-html/meek-closure-1.png)

Here, `X --- C` was oriented to `X --> C` (in red) using Meek’s rules.

All the functions shown above work on any PDAG, CPDAG or MPDAG:

``` r
count_dags(pdag)
#> [1] 2
```

``` r
all_adjustment_sets(mpdag, "X", "Z")
#> [[1]]
#> [1] "A"
#> 
#> [[2]]
#> [1] "Y"
```

The PDAG represents two DAGs, and the adjustment sets `{A}` and `{Y}` are valid in both.

> **NOTE:**
>
> Every CPDAG represents a non-empty Markov equivalence class, so it always admits at least one consistent DAG extension and `dag_from_pdag()` is guaranteed to succeed. This is not true for a general PDAG or MPDAG: being acyclic (and, for an MPDAG, closed under Meek’s rules) is not sufficient to ensure a consistent extension exists. For example, a chordless undirected cycle is a valid PDAG and MPDAG, yet it cannot be oriented into a DAG without introducing a new v-structure:
>
> ``` r
> cg <- cgraph(A %---% B %---% C %---% D %---% A, class = "PDAG")
> is_cpdag(cg)
> #> [1] FALSE
> is_mpdag(cg)
> #> [1] TRUE
> has_consistent_extension(cg)
> #> [1] FALSE
> dag_from_pdag(cg)
> #> Error:
> #> ! PDAG cannot be extended to a DAG (Dor-Tarsi failed)
> ```

## Equivalence classes of MAGs

Maximal ancestral graphs (MAGs) naturally arise when some common causes are unobserved: every latent common cause between two observed nodes becomes a bidirected edge (`<->`) in the MAG.

Edges in a MAG are read differently from edges in a DAG. `A --> B` says that `A` is an *ancestor* of `B` (a cause, possibly through unobserved variables), not necessarily a direct cause. `A <-> B` says that neither is an ancestor of the other.

Two MAGs are Markov equivalent if they encode the same conditional independence structure over the observed variables.

Each Markov equivalence class of MAGs has a unique PAG (partial ancestral graph). Like a CPDAG for DAGs, the PAG marks each endpoint with the symbol shared by every MAG in the class. A circle (`o`) at an endpoint means that mark is not invariant; some MAGs in the class have a tail there and others have an arrowhead.

Consider a MAG where `A` and `B` share a hidden common cause, `C` directly causes `B`, and `B` directly causes `D`:

``` r
mag <- cgraph(A %<->% B, C %-->% B %-->% D, class = "MAG")
plot(mag)
```

![](equivalence-classes_files/figure-html/mag-1.png)

`mag_to_pag()` computes the PAG representing the Markov equivalence class of this MAG, so all MAGs that encode the same conditional independences:

``` r
pag <- mag_to_pag(mag)
plot(pag)
```

![](equivalence-classes_files/figure-html/mag-to-pag-1.png)

The PAG tells us which parts of the MAG the data could have revealed and which they couldn’t. The arrowheads into `B` are certain: every MAG in the class has edges pointing into `B` from both `A` and `C`. The circles at `A` and `C` are uncertain: the `A`-`B` edge could be `A --> B` or `A <-> B`, and similarly for `C`. The `B --> D` edge is certain too.

> **NOTE:**
>
> `A`, `B`, and `C` form an unshielded collider at `B`: both edges point into `B`, and `A` and `C` are non-adjacent. Colliders change which independences hold, so every MAG in the class must have the arrowheads into `B`.
>
> The `B --> D` edge follows from Zhang’s orientation rule R1 ([Zhang 2008](#ref-zhang2008completeness)). Since `A` and `D` are non-adjacent and `A o-> B`, an arrowhead at `B` on the `B`-`D` edge would make `B` a new collider between the non-adjacent `A` and `D`, which isn’t in the original MAG. So the tail at `B` is forced in all MAGs.

`enumerate_mags()` lets you explore the equivalence class:

``` r
enumerate_mags(pag)
#> [[1]]
#> MAG with 4 nodes and 3 edges:
#>   nodes: A, B, C, D
#>   edges:
#>     A --> B, C --> B, B --> D
#> 
#> [[2]]
#> MAG with 4 nodes and 3 edges:
#>   nodes: A, B, C, D
#>   edges:
#>     A <-> B, C --> B, B --> D
#> 
#> [[3]]
#> MAG with 4 nodes and 3 edges:
#>   nodes: A, B, C, D
#>   edges:
#>     A --> B, B <-> C, B --> D
#> 
#> [[4]]
#> MAG with 4 nodes and 3 edges:
#>   nodes: A, B, C, D
#>   edges:
#>     A <-> B, B <-> C, B --> D
```

You can also answer various causal inference questions, see [PAG Causal Effects](../../vignettes/articles/pag-causal-effects.llms.md) for some examples.

## References

Zhang, Jiji. 2008. “On the Completeness of Orientation Rules for Causal Discovery in the Presence of Latent Confounders and Selection Bias.” *Artificial Intelligence* 172 (16-17): 1873–96.
