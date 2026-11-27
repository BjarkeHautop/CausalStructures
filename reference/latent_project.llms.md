# Project out latent variables

Source: [`R/transform.R`](https://github.com/BjarkeHautop/CausalStructures/blob/HEAD/R/transform.R)

## Description

Project out latent (unobserved) variables to produce an ADMG over the observed variables only.

## Usage

``` r
latent_project(cg, latents)
```

## Arguments

|           |                                                     |
|-----------|-----------------------------------------------------|
| `cg`      | A DAG created with [`cgraph()`](cgraph.llms.md).    |
| `latents` | Character vector of latent (unobserved) node names. |

## Value

A `cgraph` of class `ADMG`.

## Examples

``` r
dag <- cgraph(U %-->% A, U %-->% B, A %-->% B)
latent_project(dag, "U")
#> ADMG with 2 nodes and 2 edges:
#>   nodes: A, B
#>   edges:
#>     A --> B, A <-> B
```
