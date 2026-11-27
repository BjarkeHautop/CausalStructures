# Induced subgraph

Source: [`R/transform.R`](https://github.com/BjarkeHautop/CausalStructures/blob/HEAD/R/transform.R)

## Description

Returns the graph on `nodes` with every edge of `cg` between them. Errors if a node is not in `cg`.

## Usage

``` r
subgraph(cg, nodes)
```

## Arguments

|         |                                                                  |
|---------|------------------------------------------------------------------|
| `cg`    | A graph created with [`cgraph()`](cgraph.llms.md), of any class. |
| `nodes` | Character vector of node names to keep.                          |

## Value

A `cgraph`.

## Examples

``` r
dag <- cgraph(A %-->% B, B %-->% C)
subgraph(dag, c("A", "B"))
#> DAG with 2 nodes and 1 edge:
#>   nodes: A, B
#>   edges:
#>     A --> B
```
