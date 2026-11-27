# Apply Meek’s orientation rules

Source: [`R/transform.R`](https://github.com/BjarkeHautop/CausalStructures/blob/HEAD/R/transform.R), [`R/jlbind-wrappers.R`](https://github.com/BjarkeHautop/CausalStructures/blob/HEAD/R/jlbind-wrappers.R)

## Description

Applies Meek’s rules R1-R4 to the PDAG-family graph `cg` until no further orientation is implied, returning the resulting MPDAG.

## Usage

``` r
meek_closure(cg, check_cycles = TRUE, r4 = TRUE)
```

## Arguments

|  |  |
|----|----|
| `cg` | A PDAG-family (PDAG, CPDAG, MPDAG) graph created with [`cgraph()`](cgraph.llms.md). |
| `check_cycles` | If `TRUE` (default), check every orientation for a directed cycle it would close, and error if a rule implies one: every DAG consistent with `cg` would contain it, so `cg` has no consistent DAG extension and no MPDAG closes it. Disabling this can speed up closure when `cg` is known to admit no such cycle, but then the result is not checked to be acyclic. |
| `r4` | If `TRUE` (default), apply rule R4. Disabling this can speed up closure when `cg` is known not to need it (e.g. it has no background knowledge beyond the v-structures already encoded in it). |

## Details

- **R1**: `a --> b --- c`, `a` not adjacent to `c` implies `b --> c`.

- **R2**: `a --- b`, a directed path `a --> w --> b` exists implies `a --> b`.

- **R3**: `a --- b`, two non-adjacent parents `c, d` of `b` with `a --- c` and `a --- d` implies `a --> b`.

- **R4**: `a --- b`, `a --- c`, and `c --> d --> b`, with `c` not adjacent to `b` and `a` adjacent to `d`, implies `a --> b`.

The rules are sound: an orientation a rule implies is in every consistent DAG extension of `cg`. When `cg` has a consistent extension (see [`has_consistent_extension()`](has_consistent_extension.llms.md)), the closure is therefore unique and does not depend on the order the rules are applied in. Without one, two rules can orient the same edge in opposite directions, so the closure is not well defined; if a rule’s orientation would close a directed cycle, `meek_closure()` errors (see `check_cycles`), much like the FAIL of Algorithm 1 in Perković et al. (2017).

## Value

A `cgraph` of class `MPDAG`.

## References

Meek C (1995). “Causal inference and causal explanation with background knowledge.” In *Proceedings of UAI 1995*, 403–410.

Perkovi’c E, Kalisch M, Maathuis MH (2017). “Interpreting and using CPDAGs with background knowledge.” In *Proceedings of UAI 2017*.

## Examples

``` r
pdag <- cgraph(A %-->% B, B %---% C, class = "PDAG")
meek_closure(pdag)
#> MPDAG with 3 nodes and 2 edges:
#>   nodes: A, B, C
#>   edges:
#>     A --> B, B --> C
```
