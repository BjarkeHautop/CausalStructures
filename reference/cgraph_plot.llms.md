# Plot a causal graph

Source: [`R/plot.R`](https://github.com/BjarkeHautop/CausalStructures/blob/HEAD/R/plot.R)

## Description

`cgraph_plot()` builds a plot of a `cgraph`, drawn with grid graphics when it is printed. Style it first with [`style_nodes()`](plot-styling.llms.md), [`style_edges()`](plot-styling.llms.md), [`style_labels()`](plot-styling.llms.md), [`label_nodes()`](plot-styling.llms.md) and [`style_title()`](plot-styling.llms.md). The [plotting article](https://bjarkehautop.github.io/CausalStructures/vignettes/articles/plot.html) explains the layouts and every style field, with examples.

## Usage

``` r
cgraph_plot(
  x,
  layout = NULL,
  main = NULL,
  asp = NA,
  outer_margin = grid::unit(2, "mm"),
  title_gap = grid::unit(1, "lines"),
  ...
)

## S3 method for class 'cgraph'
plot(x, ...)
```

## Arguments

[TABLE]

## Details

Unstyled nodes, edges, labels and titles use the defaults set with [`plot_options()`](plot_options.llms.md). `plot(x, ...)` is a shortcut for `print(cgraph_plot(x, ...))`.

## Value

A `cgraph_plot` object, drawn when printed (`plot()` draws it and returns it invisibly). Printing it with `newpage = FALSE` draws it into the current grid viewport instead of a new page; [`cgraph_grob()`](cgraph_grob.llms.md) gives its grid grob.

## See Also

[plot-styling](plot-styling.llms.md) for the style verbs, [`plot_options()`](plot_options.llms.md) to change the style defaults for every plot.

Other plotting: [`cgraph_grob()`](cgraph_grob.llms.md), [`cgraph_layout()`](cgraph_layout.llms.md), [`cgraph_plot_grid()`](cgraph_plot_grid.llms.md), [`plot-styling`](plot-styling.llms.md), [`plot_default_options()`](plot_default_options.llms.md), [`plot_options()`](plot_options.llms.md)

## Examples

``` r
dag <- cgraph("A --> X + Y, X --> M --> Y")
cgraph_plot(dag, main = "A DAG") # "sugiyama" layout, the default for a DAG
```

![](cgraph_plot_files/figure-html/unnamed-chunk-2-1.png)

``` r
cgraph_plot(dag, direction = "down")
```

![](cgraph_plot_files/figure-html/unnamed-chunk-2-2.png)

``` r
cgraph_plot(dag, layout = "stress", seed = 1405)
```

![](cgraph_plot_files/figure-html/unnamed-chunk-2-3.png)

``` r

# Style it step by step; it is drawn when printed
cgraph_plot(dag, main = "Styled DAG") |>
  style_nodes(fill = "lightblue", col = "navy") |>
  style_nodes(fill = "gold", nodes = "Y") |>
  style_edges(col = "gray40", lwd = 2) |>
  style_edges(col = "red", lwd = 3, from = "X", to = "M")
```

![](cgraph_plot_files/figure-html/unnamed-chunk-2-4.png)
