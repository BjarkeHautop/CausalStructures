# Grid grob of a causal graph plot

Source: [`R/plot.R`](https://github.com/BjarkeHautop/CausalStructures/blob/HEAD/R/plot.R)

## Description

The grid grob that draws a plot built with [`cgraph_plot()`](cgraph_plot.llms.md) or `plot()`, or an arrangement of plots from [`cgraph_plot_grid()`](cgraph_plot_grid.llms.md), e.g. to embed it in another grid-based figure. `grid::grid.draw()` also draws a `cgraph_plot` directly.

## Usage

``` r
cgraph_grob(x)
```

## Arguments

|  |  |
|----|----|
| `x` | A `cgraph_plot` or `cgraph_plots` object, or a graph created with [`cgraph()`](cgraph.llms.md) (plotted with the defaults). |

## Value

A grid grob (a `gTree`).

## See Also

Other plotting: [`cgraph_layout()`](cgraph_layout.llms.md), [`cgraph_plot()`](cgraph_plot.llms.md), [`cgraph_plot_grid()`](cgraph_plot_grid.llms.md), [`plot-styling`](plot-styling.llms.md), [`plot_default_options()`](plot_default_options.llms.md), [`plot_options()`](plot_options.llms.md)

## Examples

``` r
p <- cgraph_plot(cgraph("A --> X + Y, X --> Y"))
g <- cgraph_grob(p)
```

![](cgraph_grob_files/figure-html/unnamed-chunk-2-1.png)

``` r
grid::grid.newpage()
grid::grid.draw(g)
```

![](cgraph_grob_files/figure-html/unnamed-chunk-2-2.png)
