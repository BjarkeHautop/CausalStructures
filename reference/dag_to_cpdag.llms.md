# Convert a DAG to its CPDAG

Source: [`R/transform.R`](https://github.com/BjarkeHautop/CausalStructures/blob/HEAD/R/transform.R), [`R/jlbind-wrappers.R`](https://github.com/BjarkeHautop/CausalStructures/blob/HEAD/R/jlbind-wrappers.R)

## Description

Returns the CPDAG representing the Markov equivalence class (MEC) of the DAG `cg`. Unshielded colliders (v-structures) determine which edges are compelled, an initial PDAG is built from the skeleton with those orientations, and [`meek_closure()`](meek_closure.llms.md) propagates the rest.

## Usage

``` r
dag_to_cpdag(cg)
```

## Arguments

|      |                                                  |
|------|--------------------------------------------------|
| `cg` | A DAG created with [`cgraph()`](cgraph.llms.md). |

## Value

A `cgraph` of class `CPDAG`.

## Examples

``` r
dag <- cgraph(A %-->% B, B %-->% C)
dag_to_cpdag(dag)
#> CPDAG with 3 nodes and 2 edges:
#>   nodes: A, B, C
#>   edges:
#>     A --- B, B --- C
```
