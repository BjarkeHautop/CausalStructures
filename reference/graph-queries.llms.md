# Graph-level node queries

Source: [`R/construction.R`](https://github.com/BjarkeHautop/CausalStructures/blob/HEAD/R/construction.R), [`R/jlbind-wrappers.R`](https://github.com/BjarkeHautop/CausalStructures/blob/HEAD/R/jlbind-wrappers.R)

## Description

`nodes()` returns all node names in alphabetical order. `topological_sort()` returns the nodes of a DAG in topological order: for every directed edge `u --> v`, `u` appears before `v`. `exogenous_nodes()` returns the nodes with no parents.

## Usage

``` r
nodes(cg)

topological_sort(cg)

exogenous_nodes(cg, undirected_as_parents = FALSE)
```

## Arguments

[TABLE]

## Value

Character vector of node names.

## Examples

``` r
dag <- cgraph(B %-->% A, A %-->% C)
nodes(dag)
#> [1] "A" "B" "C"
topological_sort(dag)
#> [1] "B" "A" "C"
exogenous_nodes(dag)
#> [1] "B"

pdag <- cgraph(A %-->% B, B %---% C, class = "PDAG")
exogenous_nodes(pdag)
#> [1] "A" "C"
exogenous_nodes(pdag, undirected_as_parents = TRUE)
#> [1] "A"
```
