# Enumerate frontdoor adjustment sets

Source: [`R/identification.R`](https://github.com/BjarkeHautop/CausalStructures/blob/HEAD/R/identification.R)

## Description

Lists all sets `Z`, containing `include` and contained in `restrict`, satisfying the front-door criterion; see [`frontdoor_set()`](frontdoor_set.llms.md) and [`is_valid_frontdoor()`](is_valid_frontdoor.llms.md).

## Usage

``` r
all_frontdoor_sets(cg, x, y, include = character(), restrict = NULL)
```

## Arguments

|  |  |
|----|----|
| `cg` | A DAG or ADMG created with [`cgraph()`](cgraph.llms.md). For an ADMG, see the note on m-separation in [`frontdoor_set()`](frontdoor_set.llms.md). |
| `x`, `y` | Exposure and outcome node name, or character vector of node names. |
| `include` | Character vector of nodes forced into every set. |
| `restrict` | Character vector of candidate nodes sets are drawn from. `NULL` (default) allows every node except `x` and `y`. |

## Value

List of character vectors (empty list if none exist).

## Examples

``` r
dag <- cgraph(U %-->% X, U %-->% Y, X %-->% Z, Z %-->% Y)
all_frontdoor_sets(dag, "X", "Y", restrict = "Z")
#> [[1]]
#> [1] "Z"
```
