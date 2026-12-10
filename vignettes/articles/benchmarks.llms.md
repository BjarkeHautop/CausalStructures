# Benchmarks

Source: [`vignettes/articles/benchmarks.qmd`](https://github.com/BjarkeHautop/CausalStructures/blob/HEAD/vignettes/articles/benchmarks.qmd)

This page shows how long some common operations take. Queries such as `children()` or `d_separated()` stay fast as graphs grow. Functions that search over many candidate sets or many graphs, such as `all_adjustment_sets()` or `enumerate_dags()`, get slower quickly as the problem grows. For how graphs are stored, and why that makes queries fast, see [How CausalStructures.jl stores graphs](../../vignettes/articles/design.llms.md#how-graphs-are-stored).

``` r
library(CausalStructures)

# The median time of each expression. Memory allocated inside the library, and
# its garbage collection, is invisible to bench, so only the time is shown.
timings <- function(..., iterations = 200) {
  b <- bench::mark(..., iterations = iterations, check = FALSE)
  data.frame(expression = names(b$expression), median = format(b$median))
}
```

## Constructing graphs

Every graph is validated when it is constructed, and how long that takes depends a lot on the class. Here we build a 100-node DAG and a 100-node PAG from a string, each with and without validation (`validate = FALSE`):

``` r
# The edges of a graph as a spec string, with every node listed
spec_of <- function(g) {
  e <- edges(g)
  paste(c(nodes(g), paste(e$from, e$type, e$to)), collapse = ", ")
}
dag_spec <- spec_of(generate_graph(100, p = 0.05, seed = 1))
pag_spec <- spec_of(
  generate_graph(100, p = 0.05, class = "PAG", latents = 10, seed = 1)
)

timings(
  "DAG" = cgraph(spec = dag_spec),
  "DAG, validate = FALSE" = cgraph(spec = dag_spec, validate = FALSE),
  "PAG" = cgraph(spec = pag_spec, class = "PAG"),
  "PAG, validate = FALSE" = cgraph(spec = pag_spec, class = "PAG", validate = FALSE),
  iterations = 20
)
#>              expression  median
#> 1                   DAG 462.2µs
#> 2 DAG, validate = FALSE 413.6µs
#> 3                   PAG  22.5ms
#> 4 PAG, validate = FALSE 305.1µs
```

Checking that a DAG has no cycles is cheap. Checking a PAG is much more work: it builds a MAG from the PAG and checks that converting that MAG back gives the same PAG. This dominates the construction time. Without validation, both graphs are built in about the time it takes to read the string. Only skip validation for graphs you know are valid, see `cgraph()`.

## Queries stay fast as graphs grow

Single-hop queries such as `children()` are just slice lookups, so their runtime is essentially unchanged whether the graph has 100 nodes or 10,000:

``` r
graphs <- lapply(c(100, 1000, 10000), \(n) {
  generate_graph(n, p = 5 / n, seed = 1)
})
timings(
  "n = 100" = children(graphs[[1]], "V50"),
  "n = 1,000" = children(graphs[[2]], "V500"),
  "n = 10,000" = children(graphs[[3]], "V5000")
)
#>   expression median
#> 1    n = 100 1.62µs
#> 2  n = 1,000 1.53µs
#> 3 n = 10,000 1.54µs
```

These primitives keep more involved queries fast too, on graphs with hundreds of nodes and across graph classes:

``` r
dag <- generate_graph(500, p = 0.1, seed = 1)
mag <- generate_graph(500, p = 0.01, class = "MAG", latents = 20, seed = 1)
x <- "V10"
y <- "V290"

timings(
  "d_separated (DAG)" = d_separated(dag, x, y),
  "m_separated (MAG)" = m_separated(mag, x, y),
  "topological_sort" = topological_sort(dag),
  "minimal_separator" = minimal_separator(dag, x, y),
  "markov_blanket" = markov_blanket(dag, x)
)
#>          expression  median
#> 1 d_separated (DAG) 166.1µs
#> 2 m_separated (MAG)  15.6µs
#> 3  topological_sort  53.4µs
#> 4 minimal_separator 162.1µs
#> 5    markov_blanket  14.4µs
```

## Searching for adjustment sets

`all_backdoor_sets()`, `all_adjustment_sets()`, `all_iv_sets()`, and `all_frontdoor_sets()` search subsets of the candidate universe up to `max_size`, checking each one against the relevant validity criterion. Consequently, the runtime grows exponentially with `max_size`:

``` r
admg <- generate_graph(35, p = 0.15, class = "ADMG", latents = 8, seed = 1)
x <- "V3"
y <- "V33"

sizes <- 2:4
n_sets <- vapply(
  sizes,
  \(ms) length(all_adjustment_sets(admg, x, y, minimal = FALSE, max_size = ms)),
  integer(1)
)
cbind(
  timings(
    "max_size = 2" = all_adjustment_sets(
      admg,
      x,
      y,
      minimal = FALSE,
      max_size = 2
    ),
    "max_size = 3" = all_adjustment_sets(
      admg,
      x,
      y,
      minimal = FALSE,
      max_size = 3
    ),
    "max_size = 4" = all_adjustment_sets(
      admg,
      x,
      y,
      minimal = FALSE,
      max_size = 4
    ),
    iterations = 20
  ),
  sets = n_sets
)
#>     expression   median sets
#> 1 max_size = 2   1.39ms   33
#> 2 max_size = 3   17.4ms  272
#> 3 max_size = 4 147.79ms 1537
```

## Expensive algorithms

Here we show the runtime of some of the most expensive algorithms, and how it grows with the size of the problem.

### Exact uniform DAG sampling

`generate_graph()` uses an Erdős–Rényi model: it samples each edge independently, which is cheap regardless of `n` but is not uniform over the space of DAGs. `uniform_dag()` instead draws exactly uniformly from all labeled DAGs on `n` nodes using the recursive enumeration algorithm of Kuipers and Moffa ([2015](#ref-kuipers2015uniform)):[^1]

``` r
timings(
  "n = 10" = uniform_dag(10, seed = 1),
  "n = 20" = uniform_dag(20, seed = 1),
  "n = 40" = uniform_dag(40, seed = 1),
  iterations = 20
)
#>   expression  median
#> 1     n = 10  80.2µs
#> 2     n = 20 570.5µs
#> 3     n = 40   5.1ms
```

### Markov equivalence class enumeration

`count_dags()` and `enumerate_dags()` operate on a CPDAG, PDAG, or MPDAG by considering every DAG in its Markov equivalence class. The size of that class grows combinatorially with the number of undirected edges. For example, a clique on $k$ nodes has $k!$ consistent orientations, so the class can grow very large very quickly:

``` r
# A PDAG whose k nodes are all joined by undirected edges
clique <- function(k) {
  pairs <- utils::combn(paste0("V", seq_len(k)), 2)
  cgraph(
    spec = paste(pairs[1, ], "---", pairs[2, ], collapse = ", "),
    class = "PDAG"
  )
}
cliques <- lapply(c(5, 7, 8), clique)
vapply(cliques, count_dags, numeric(1))
#> [1]   120  5040 40320

timings(
  "count_dags, k = 5" = count_dags(cliques[[1]]),
  "count_dags, k = 7" = count_dags(cliques[[2]]),
  "count_dags, k = 8" = count_dags(cliques[[3]]),
  "enumerate_dags, k = 5" = enumerate_dags(cliques[[1]]),
  "enumerate_dags, k = 7" = enumerate_dags(cliques[[2]]),
  "enumerate_dags, k = 8" = enumerate_dags(cliques[[3]]),
  iterations = 5
)
#>              expression  median
#> 1     count_dags, k = 5 449.8µs
#> 2     count_dags, k = 7  34.9ms
#> 3     count_dags, k = 8   234ms
#> 4 enumerate_dags, k = 5 548.1µs
#> 5 enumerate_dags, k = 7  30.4ms
#> 6 enumerate_dags, k = 8 460.2ms
```

`enumerate_dags()` must materialize every DAG rather than simply count them, so it is slower and uses more memory than `count_dags()`, as the numbers above show. In R, every DAG it returns is also a `cgraph`, so keep the class small, or use `count_dags()` first to check its size.

### MAG equivalence class enumeration

`enumerate_mags()` is the PAG/MAG counterpart to `enumerate_dags()`. While `enumerate_dags()` is fairly efficient via Chickering’s recursive pruning, `enumerate_mags()` simply brute-forces every tail/arrowhead assignment for each circle endpoint in the PAG ($2^k$ candidates for $k$ circle endpoints), and keeps the candidates that are valid MAGs with the given PAG as their equivalence class. Thus, it’s considerably more expensive than `count_dags()`/`enumerate_dags()`:

``` r
# A PAG whose k nodes are all joined by o-o edges
circle_clique <- function(k) {
  pairs <- utils::combn(paste0("V", seq_len(k)), 2)
  cgraph(
    spec = paste(pairs[1, ], "o-o", pairs[2, ], collapse = ", "),
    class = "PAG"
  )
}
pags <- lapply(3:4, circle_clique)
vapply(pags, \(pag) length(enumerate_mags(pag)), integer(1))
#> [1]  23 242

timings(
  "k = 3" = enumerate_mags(pags[[1]]),
  "k = 4" = enumerate_mags(pags[[2]]),
  iterations = 5
)
#>   expression   median
#> 1      k = 3   3.17ms
#> 2      k = 4 293.79ms
```

With one more node, `k = 5`, the class has 4,457 MAGs among $2^{20}$ candidates, and `enumerate_mags()` takes tens of seconds.

> **TIP:**
>
> `count_dags()`, `enumerate_dags()`, `enumerate_mags()`, `pagcauses()`, and the whole `all_*_sets()` family[^2] parallelize their search across the library’s threads automatically once the problem is large enough to benefit. The library runs with one thread unless the `JULIA_NUM_THREADS` environment variable (a number, or `"auto"` for one per core) is set before the package is loaded, e.g. in your `.Renviron`.

## References

Kuipers, Jack, and Giusi Moffa. 2015. “Uniform Random Generation of Large Acyclic Digraphs.” *Statistics and Computing* 25 (2): 227–42.

## Footnotes

[^1]: Each call in this benchmark computes the counting table from scratch. In practice, when drawing several DAGs on `n` or fewer nodes, compute the table once with `uniform_dag_counts(n)` and pass it to every call as `counts`.

[^2]: Except for `all_iv_sets()`, since the candidate check for IV is a trivial lookup, and thus not worth it.
