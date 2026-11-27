# Edge specification operators

Source: [`R/dsl.R`](https://github.com/BjarkeHautop/CausalStructures/blob/HEAD/R/dsl.R)

## Description

Infix operators that specify edges inside [`cgraph()`](cgraph.llms.md), [`add_edges()`](edge-mutation.llms.md), [`remove_edges()`](edge-mutation.llms.md), [`apply_background_knowledge()`](apply_background_knowledge.llms.md), and [`dag_to_mpdag()`](dag_to_mpdag.llms.md), e.g. `A %-->% X + Y`.

## Usage

``` r
lhs %-->% rhs

lhs %<--% rhs

lhs %---% rhs

lhs %<->% rhs

lhs %o->% rhs

lhs %<-o% rhs

lhs %o--% rhs

lhs %--o% rhs

lhs %o-o% rhs

lhs %!-->% rhs

lhs %!<--% rhs
```

## Arguments

|  |  |
|----|----|
| `lhs`, `rhs` | Node name(s): a bare symbol, a string, or a `+`-combination or `c()` of either. |

## Details

Use `+` for several nodes on one side: `A %-->% X + Y` means `A --> X` and `A --> Y`. Chaining connects consecutive nodes: `X %-->% M %-->% Y` means `X --> M` and `M --> Y`.

|          |                                     |
|:---------|:------------------------------------|
| Operator | Meaning                             |
| `%-->%`  | directed, `src --> dst`             |
| `%<--%`  | directed, `dst --> src`             |
| `%---%`  | undirected                          |
| `%<->%`  | bidirected                          |
| `%o->%`  | partially directed, `src o-> dst`   |
| `%<-o%`  | partially directed, `dst o-> src`   |
| `%o--%`  | partially undirected, `src o-- dst` |
| `%--o%`  | partially undirected, `dst o-- src` |
| `%o-o%`  | partial (both ends circle)          |

[`apply_background_knowledge()`](apply_background_knowledge.llms.md) and [`dag_to_mpdag()`](dag_to_mpdag.llms.md) also take `%!-->%` (`src --> dst` is forbidden) and `%!<--%` (`dst --> src` is forbidden), where `%-->%` and `%<--%` mean a required edge.

These functions read the operators from their `...` without evaluating them. The operators are not exported, so they can’t be used anywhere else.

## Value

None, since the operators are never called.

## Examples

``` r
dag <- cgraph(A %-->% X + Y, X %-->% M %-->% Y)
edges(dag)
#>   from to type
#> 1    A  X  -->
#> 2    A  Y  -->
#> 3    X  M  -->
#> 4    M  Y  -->
```
