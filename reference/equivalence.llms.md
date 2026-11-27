# Count and enumerate DAGs in a Markov equivalence class

Source: [`R/identification.R`](https://github.com/BjarkeHautop/CausalStructures/blob/HEAD/R/identification.R), [`R/jlbind-wrappers.R`](https://github.com/BjarkeHautop/CausalStructures/blob/HEAD/R/jlbind-wrappers.R)

## Description

`cg` (a PDAG, CPDAG, or MPDAG) represents a Markov equivalence class (MEC) of DAGs. `enumerate_dags()` lists every DAG in that class; `count_dags()` counts them without materializing them, which is much cheaper and useful for sizing the problem before calling `enumerate_dags()`, since a MEC can be very large.

## Usage

``` r
count_dags(cg)

enumerate_dags(cg)
```

## Arguments

|      |                                                                    |
|------|--------------------------------------------------------------------|
| `cg` | A PDAG, CPDAG, or MPDAG created with [`cgraph()`](cgraph.llms.md). |

## Details

Both apply Meek closure to `cg` first to normalize it, then branch on each undirected edge in lexicographic order, rejecting orientations that would introduce a new v-structure or a directed cycle, and propagating forced orientations via Meek’s rules at each step (Chickering’s (2002) recursive listing algorithm).

## Value

For `count_dags()`, the number of DAGs (a double if it is too large for an integer). For `enumerate_dags()`, a list of `cgraph`s of class `DAG`. If `cg` has no consistent DAG extension, `0` and an empty list.

## References

Chickering DM (2002). “Learning Equivalence Classes of Bayesian-Network Structures.” *Journal of Machine Learning Research*, **2**, 445–498.

## Examples

``` r
pdag <- cgraph(A %---% B, B %---% C, class = "PDAG")
count_dags(pdag)
#> [1] 3

pdag <- cgraph(A %---% B, B %---% C, class = "PDAG")
enumerate_dags(pdag)
#> [[1]]
#> DAG with 3 nodes and 2 edges:
#>   nodes: A, B, C
#>   edges:
#>     A --> B, B --> C
#> 
#> [[2]]
#> DAG with 3 nodes and 2 edges:
#>   nodes: A, B, C
#>   edges:
#>     B --> A, B --> C
#> 
#> [[3]]
#> DAG with 3 nodes and 2 edges:
#>   nodes: A, B, C
#>   edges:
#>     B --> A, C --> B
```
