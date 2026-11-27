# Compute a graph layout

Source: [`R/layout.R`](https://github.com/BjarkeHautop/CausalStructures/blob/HEAD/R/layout.R)

## Description

Computes node coordinates for [`cgraph_plot()`](cgraph_plot.llms.md).

## Usage

``` r
cgraph_layout(
  x,
  method = NULL,
  direction = c("right", "down", "up", "left"),
  seed = 1L,
  ...
)
```

## Arguments

[TABLE]

## Value

A `data.frame` with columns `name`, `x`, and `y`.

## References

Fruchterman TMJ, Reingold EM (1991). “Graph drawing by force-directed placement.” *Software: Practice and Experience*, **21**(11), 1129–1164. [doi:10.1002/spe.4380211102](https://doi.org/10.1002/spe.4380211102).\
\
Gansner ER, Koren Y, North S (2005). “Graph Drawing by Stress Majorization.” In Pach J (ed.), *Graph Drawing (GD 2004)*, volume 3383 of *Lecture Notes in Computer Science*, 239–250. [doi:10.1007/978-3-540-31843-9_25](https://doi.org/10.1007/978-3-540-31843-9_25).\
\
Hu Y (2006). “Efficient, High-Quality Force-Directed Graph Drawing.” *The Mathematica Journal*, **10**(1), 37–71.\
\
Sugiyama K, Tagawa S, Toda M (1981). “Methods for Visual Understanding of Hierarchical System Structures.” *IEEE Transactions on Systems, Man, and Cybernetics*, **11**(2), 109–125. [doi:10.1109/TSMC.1981.4308636](https://doi.org/10.1109/TSMC.1981.4308636).

## See Also

Other plotting: [`cgraph_grob()`](cgraph_grob.llms.md), [`cgraph_plot()`](cgraph_plot.llms.md), [`cgraph_plot_grid()`](cgraph_plot_grid.llms.md), [`plot-styling`](plot-styling.llms.md), [`plot_default_options()`](plot_default_options.llms.md), [`plot_options()`](plot_options.llms.md)

## Examples

``` r
dag <- cgraph(A %-->% B, B %-->% C)
cgraph_layout(dag)
#>   name x y
#> 1    A 0 0
#> 2    B 2 0
#> 3    C 4 0
cgraph_layout(dag, method = "stress")
#>   name           x           y
#> 1    A  0.59924944  0.79995414
#> 2    B  0.02209726 -0.01703984
#> 3    C -0.62134671 -0.78291430
```
