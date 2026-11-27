# Check whether a PDAG has a consistent DAG extension

Source: [`R/transform.R`](https://github.com/BjarkeHautop/CausalStructures/blob/HEAD/R/transform.R), [`R/jlbind-wrappers.R`](https://github.com/BjarkeHautop/CausalStructures/blob/HEAD/R/jlbind-wrappers.R)

## Description

Checks whether the PDAG-family graph `cg` has a consistent DAG extension: a DAG with the same skeleton and v-structures as `cg` that contains every directed edge of `cg`. Equivalently, `cg` represents at least one DAG, and [`dag_from_pdag()`](dag_from_pdag.llms.md) succeeds on it.

## Usage

``` r
has_consistent_extension(cg)
```

## Arguments

|  |  |
|----|----|
| `cg` | A PDAG-family (PDAG, CPDAG, MPDAG) graph created with [`cgraph()`](cgraph.llms.md). |

## Details

Every CPDAG has one, but a PDAG or MPDAG need not: being acyclic and closed under Meek’s rules does not ensure it.

## Value

`TRUE` if a consistent DAG extension exists, `FALSE` otherwise.

## References

Dor D, Tarsi M (1992). “A simple algorithm to construct a consistent extension of a partially oriented graph.” Technical Report R-185, Cognitive Systems Laboratory, UCLA.

## Examples

``` r
has_consistent_extension(cgraph(A %---% B %---% C, class = "MPDAG"))
#> [1] TRUE
has_consistent_extension(
  cgraph(A %---% B %---% C %---% D %---% A, class = "MPDAG")
)
#> [1] FALSE
```
