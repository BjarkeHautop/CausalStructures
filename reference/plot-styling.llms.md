# Style the nodes, edges and labels of a plot

Source: [`R/plot-compose.R`](https://github.com/BjarkeHautop/CausalStructures/blob/HEAD/R/plot-compose.R)

## Description

Each function adds styling to a plot from [`cgraph_plot()`](cgraph_plot.llms.md) and returns it, so calls chain with `|>`. A later call wins over an earlier one, and unset fields use [`plot_options()`](plot_options.llms.md). A graph is plotted with the defaults first. The [plotting article](https://bjarkehautop.github.io/CausalStructures/vignettes/articles/plot.html) covers every field with examples.

## Usage

``` r
style_nodes(p, ..., nodes = NULL)

style_labels(p, ..., nodes = NULL)

style_title(p, ...)

label_nodes(p, ...)

style_edges(p, ..., edges = NULL, type = NULL)
```

## Arguments

|  |  |
|----|----|
| `p` | A plot from [`cgraph_plot()`](cgraph_plot.llms.md), or a graph created with [`cgraph()`](cgraph.llms.md). |
| `...` | Named style fields (see below). For `label_nodes()`, the text of each node, e.g. `X = "Exposure"`. |
| `nodes` | Nodes to style, e.g. `parents(dag, "Y")`. `NULL` (default) styles every node. |
| `edges` | Edges to style, written as in [`cgraph()`](cgraph.llms.md): e.g. `K %-->% Y` or `"K --> Y, X <-> Y"`. `NULL` (default) styles every edge. |
| `type` | Edge types to style, as in [`edges()`](edges.llms.md), e.g. `"<->"`. `NULL` (default) styles edges of any type. |

## Value

The plot, a `cgraph_plot` object.

## Node fields (`style_nodes()`)

- `fill`, `col`, `lwd`, `linestyle`: fill and border.

- `shape`: `"circle"`, `"square"`, `"ellipse"`, or `"rect"`.

- `radius` (mm), or `padding` (mm) and `size` to fit the label.

## Edge fields (`style_edges()`)

- `col`, `lwd`, `lty`: the line; `fill`: arrowhead fill (`NA` for hollow).

- `arrow_size`, `circle_size`, `gap`: endpoint markers and spacing, in mm.

- `curvature`: how far the edge bows; `0` turns off automatic routing.

- `path`: waypoints, in layout coordinates.

- `label`, with `label_col`, `label_fontsize`, `label_fontface`, `label_fontfamily`, `label_shift`, `label_distance` and `label_rotation`.

## Text fields (`style_labels()`, `style_title()`)

`col`, `fontsize`, `fontface`, `fontfamily`, and `cex`.

## See Also

[`cgraph_plot()`](cgraph_plot.llms.md) for the layout and title, [`plot_options()`](plot_options.llms.md) for the defaults.

Other plotting: [`cgraph_grob()`](cgraph_grob.llms.md), [`cgraph_layout()`](cgraph_layout.llms.md), [`cgraph_plot()`](cgraph_plot.llms.md), [`cgraph_plot_grid()`](cgraph_plot_grid.llms.md), [`plot_default_options()`](plot_default_options.llms.md), [`plot_options()`](plot_options.llms.md)

## Examples

``` r
dag <- cgraph("A --> X + Y, X --> M --> Y")

cgraph_plot(dag, main = "Mediation") |>
  style_nodes(fill = "lightblue", nodes = parents(dag, "Y")) |>
  style_nodes(shape = "square", nodes = "A") |>
  style_edges(col = "gray60") |>
  style_edges(col = "#DC143C", lwd = 2, edges = X %-->% M %-->% Y) |>
  style_labels(fontface = "bold", nodes = c("X", "Y")) |>
  label_nodes(X = "Exposure", Y = "Outcome") |>
  style_title(col = "navy")
```

![](plot-styling_files/figure-html/unnamed-chunk-2-1.png)

``` r

# Dash every bidirected edge of an ADMG
admg <- cgraph("X --> Y, X <-> Y, Y <-> Z", class = "ADMG")
admg |> style_edges(lty = "dashed", type = "<->")
```

![](plot-styling_files/figure-html/unnamed-chunk-2-2.png)
