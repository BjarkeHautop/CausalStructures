# Create a causal graph

Source: [`R/construction.R`](https://github.com/BjarkeHautop/CausalStructures/blob/HEAD/R/construction.R)

## Description

Builds a graph from edge expressions using the operators documented at [edge-operators](edge-operators.llms.md), e.g. `A %-->% X + Y, X %-->% M %-->% Y`. A bare node name (or `+`-combination of names) declares isolated node(s).

## Usage

``` r
cgraph(
  ...,
  spec = NULL,
  class = c("DAG", "UG", "PDAG", "CPDAG", "MPDAG", "ADMG", "AG", "MAG", "PAG", "UNKNOWN"),
  validate = TRUE
)
```

## Arguments

|  |  |
|----|----|
| `...` | Edge expressions (see [edge-operators](edge-operators.llms.md)) and/or bare node declarations. Mutually exclusive with `spec`. |
| `spec` | Graph specification string, for programmatic construction. Mutually exclusive with `...`. |
| `class` | Graph class: `"DAG"`, `"UG"`, `"PDAG"`, `"CPDAG"`, `"MPDAG"`, `"ADMG"`, `"AG"`, `"MAG"`, `"PAG"`, or `"UNKNOWN"` (no structural constraints; accepts all edge types, including multiple edges between the same pair of nodes). |
| `validate` | Whether to check the constraints of `class`. Use `FALSE` only for graphs known to be valid; results on an invalid one are undefined. |

## Details

For programmatic construction (e.g. from an edge list assembled at runtime), pass a spec string directly via `spec` instead of `...`, using the same syntax as the operators expand to (e.g. `"A --> X + Y, X --> M --> Y"`).

## Value

A `cgraph`: a reference to a graph held by the Julia library. It can be saved and loaded like any R object (e.g. with `saveRDS()`).

## Examples

``` r
dag <- cgraph(A %-->% X + Y, X %-->% M %-->% Y, class = "DAG")
cpdag <- cgraph(A %---% B %---% C, class = "CPDAG")

# equivalent to the dag above, built from a spec string
dag2 <- cgraph(spec = "A --> X + Y, X --> M --> Y", class = "DAG")

cgraph(A %-->% B, A %<->% B, class = "UNKNOWN")
#> UNKNOWN with 2 nodes and 2 edges:
#>   nodes: A, B
#>   edges:
#>     A --> B, A <-> B

# skip the structural checks, for a graph known to be valid
cgraph(spec = "A o-> B <-o C, B --> D", class = "PAG", validate = FALSE)
#> PAG with 4 nodes and 3 edges:
#>   nodes: A, B, C, D
#>   edges:
#>     A o-> B, C o-> B, B --> D
```
