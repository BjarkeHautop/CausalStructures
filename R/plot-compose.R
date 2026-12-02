# --- Composable plot styling ----------------------------------------------
#
# Verbs that add to a cgraph_plot (plot.R) and return it, so a plot can be
# built step by step with |>. Each one only records overrides - per node in
# `node_by`/`label_by`, per row of the plot's `edges` in `edge_overrides` -
# which the renderer puts on top of the plot_options() defaults. A later call
# wins over an earlier one for the fields both set.

.plot_gpar_fields <- c(
  "fill",
  "col",
  "lwd",
  "lty",
  "alpha",
  "lineend",
  "linejoin",
  "linemitre",
  "fontsize",
  "fontface",
  "fontfamily",
  "cex",
  "lex"
)

.plot_node_fields <- union(
  c("linestyle", "shape", "radius", "padding", "size"),
  .plot_gpar_fields
)

.plot_edge_fields <- union(
  c(
    "gap",
    "curvature",
    "path",
    "arrow_size",
    "circle_size",
    "label",
    "label_col",
    "label_fontsize",
    "label_fontface",
    "label_fontfamily",
    "label_shift",
    "label_distance",
    "label_rotation"
  ),
  .plot_gpar_fields
)

# Edge types for style_edges(type =), as in the `type` column of edges().
.plot_edge_types <- c("-->", "---", "<->", "o->", "o--", "o-o")

# The style fields passed in a verb's `...`, checked against `fields`.
.plot_style_dots <- function(dots, fields, verb) {
  nm <- names(dots)
  if (length(dots) > 0 && (is.null(nm) || any(nm == ""))) {
    stop(
      sprintf("All style fields in %s() must be named.", verb),
      call. = FALSE
    )
  }
  unknown <- setdiff(nm, fields)
  if (length(unknown) > 0) {
    stop(
      sprintf(
        "Unknown style field(s) in %s(): %s. Available: %s.",
        verb,
        paste(unknown, collapse = ", "),
        paste(fields, collapse = ", ")
      ),
      call. = FALSE
    )
  }
  dots
}

# `nodes`, checked against the plotted nodes; NULL selects every node.
.plot_select_nodes <- function(p, nodes, arg) {
  all_nodes <- p$coords$name
  if (is.null(nodes)) {
    return(all_nodes)
  }
  if (!is.character(nodes)) {
    stop(
      sprintf("`%s` must be a character vector of node names.", arg),
      call. = FALSE
    )
  }
  unknown <- setdiff(nodes, all_nodes)
  if (length(unknown) > 0) {
    stop(
      sprintf(
        "`%s` names node(s) not in the graph: %s.",
        arg,
        paste(unknown, collapse = ", ")
      ),
      call. = FALSE
    )
  }
  nodes
}

# Merges `style` into the entry of each of `nodes` in the list `by`.
.plot_merge_by_node <- function(by, nodes, style) {
  for (nm in nodes) {
    by[[nm]] <- utils::modifyList(by[[nm]] %||% list(), style)
  }
  by
}

#' Style the nodes, edges and labels of a plot
#'
#' Each function adds styling to a plot from [cgraph_plot()] and returns it,
#' so calls chain with `|>`. A later call wins over an earlier one, and unset
#' fields use [plot_options()]. A graph is plotted with the defaults first.
#' The
#' [plotting article](https://bjarkehautop.github.io/CausalStructures/vignettes/articles/plot.html)
#' covers every field with examples.
#'
#' @section Node fields (`style_nodes()`):
#' * `fill`, `col`, `lwd`, `linestyle`: fill and border.
#' * `shape`: `"circle"`, `"square"`, `"ellipse"`, or `"rect"`.
#' * `radius` (mm), or `padding` (mm) and `size` to fit the label.
#'
#' @section Edge fields (`style_edges()`):
#' * `col`, `lwd`, `lty`: the line; `fill`: arrowhead fill (`NA` for hollow).
#' * `arrow_size`, `circle_size`, `gap`: endpoint markers and spacing, in mm.
#' * `curvature`: how far the edge bows; `0` turns off automatic routing.
#' * `path`: waypoints, in layout coordinates.
#' * `label`, with `label_col`, `label_fontsize`, `label_fontface`,
#'   `label_fontfamily`, `label_shift`, `label_distance` and `label_rotation`.
#'
#' @section Text fields (`style_labels()`, `style_title()`):
#' `col`, `fontsize`, `fontface`, `fontfamily`, and `cex`.
#'
#' @param p A plot from [cgraph_plot()], or a graph created with [cgraph()].
#' @param ... Named style fields (see below). For `label_nodes()`, the text of
#'   each node, e.g. `X = "Exposure"`.
#' @param nodes Nodes to style, e.g. `parents(dag, "Y")`. `NULL` (default)
#'   styles every node.
#' @param edges Edges to style, written as in [cgraph()]: e.g. `K %-->% Y` or
#'   `"K --> Y, X <-> Y"`. `NULL` (default) styles every edge.
#' @param type Edge types to style, as in [edges()], e.g. `"<->"`. `NULL`
#'   (default) styles edges of any type.
#'
#' @returns The plot, a `cgraph_plot` object.
#'
#' @examplesIf julia_ready()
#' dag <- cgraph("A --> X + Y, X --> M --> Y")
#'
#' cgraph_plot(dag, main = "Mediation") |>
#'   style_nodes(fill = "lightblue", nodes = parents(dag, "Y")) |>
#'   style_nodes(shape = "square", nodes = "A") |>
#'   style_edges(col = "gray60") |>
#'   style_edges(col = "#DC143C", lwd = 2, edges = X %-->% M %-->% Y) |>
#'   style_labels(fontface = "bold", nodes = c("X", "Y")) |>
#'   label_nodes(X = "Exposure", Y = "Outcome") |>
#'   style_title(col = "navy")
#'
#' # Dash every bidirected edge of an ADMG
#' admg <- cgraph("X --> Y, X <-> Y, Y <-> Z", class = "ADMG")
#' admg |> style_edges(lty = "dashed", type = "<->")
#' @seealso [cgraph_plot()] for the layout and title, [plot_options()] for the
#'   defaults.
#' @family plotting
#' @name plot-styling
NULL

#' @rdname plot-styling
#' @export
style_nodes <- function(p, ..., nodes = NULL) {
  p <- .as_cgraph_plot(p)
  style <- .plot_style_dots(list(...), .plot_node_fields, "style_nodes")
  if (!is.null(style$shape) && !isTRUE(style$shape %in% .NODE_SHAPES)) {
    stop(
      sprintf(
        "Unknown node shape %s. Available: %s.",
        dQuote(format(style$shape), q = FALSE),
        paste(dQuote(.NODE_SHAPES, q = FALSE), collapse = ", ")
      ),
      call. = FALSE
    )
  }
  nodes <- .plot_select_nodes(p, nodes, "nodes")
  p$node_by <- .plot_merge_by_node(p$node_by, nodes, style)
  p
}

.plot_text_fields <- c(
  "col",
  "fontsize",
  "fontface",
  "fontfamily",
  "cex",
  "alpha",
  "lex"
)

#' @rdname plot-styling
#' @export
style_labels <- function(p, ..., nodes = NULL) {
  p <- .as_cgraph_plot(p)
  style <- .plot_style_dots(list(...), .plot_text_fields, "style_labels")
  nodes <- .plot_select_nodes(p, nodes, "nodes")
  p$label_by <- .plot_merge_by_node(p$label_by, nodes, style)
  p
}

#' @rdname plot-styling
#' @export
style_title <- function(p, ...) {
  p <- .as_cgraph_plot(p)
  style <- .plot_style_dots(list(...), .plot_text_fields, "style_title")
  p$title_style <- utils::modifyList(p$title_style, style)
  p
}

#' @rdname plot-styling
#' @export
label_nodes <- function(p, ...) {
  p <- .as_cgraph_plot(p)
  labels <- list(...)
  nm <- names(labels)
  if (length(labels) > 0 && (is.null(nm) || any(nm == ""))) {
    stop("All labels in label_nodes() must be named by node.", call. = FALSE)
  }
  ok <- vapply(
    labels,
    function(l) is.character(l) && length(l) == 1L,
    logical(1)
  )
  if (!all(ok)) {
    stop("Each label in label_nodes() must be a single string.", call. = FALSE)
  }
  .plot_select_nodes(p, nm, "...")
  p$labels <- utils::modifyList(p$labels, labels)
  p
}

#' @rdname plot-styling
#' @export
style_edges <- function(p, ..., edges = NULL, type = NULL) {
  spec <- .plot_edge_spec(substitute(edges), parent.frame())
  p <- .as_cgraph_plot(p)
  style <- .plot_style_dots(list(...), .plot_edge_fields, "style_edges")
  if (!is.null(style$path)) {
    style$path <- .plot_waypoints(style$path)
  }
  if (!is.null(type)) {
    unknown <- setdiff(type, .plot_edge_types)
    if (length(unknown) > 0) {
      stop(
        sprintf(
          "Unknown edge type(s) %s. Available: %s.",
          paste(dQuote(unknown, q = FALSE), collapse = ", "),
          paste(dQuote(.plot_edge_types, q = FALSE), collapse = ", ")
        ),
        call. = FALSE
      )
    }
  }
  for (i in which(.plot_match_edges(p, spec, type))) {
    p$edge_overrides[i] <- list(
      utils::modifyList(p$edge_overrides[[i]] %||% list(), style)
    )
  }
  p
}

# The `edges` argument of style_edges(), captured unevaluated, as a spec string
# (NULL for none): edge operators (`K %-->% Y`, or several in `c()`/`list()`),
# or anything evaluating to a spec string such as "K --> Y, X <-> Y".
.plot_edge_spec <- function(expr, env) {
  if (is.null(expr)) {
    return(NULL)
  }
  if (.contains_edge(expr)) {
    return(.stmt_dsl(expr))
  }
  if (is.call(expr) && deparse1(expr[[1L]]) %in% c("c", "list")) {
    args <- as.list(expr)[-1L]
    if (length(args) > 0L && all(vapply(args, .contains_edge, logical(1)))) {
      return(.spec_from_calls(args))
    }
  }
  spec <- eval(expr, env)
  if (is.null(spec)) {
    return(NULL)
  }
  if (!is.character(spec) || length(spec) == 0L || anyNA(spec)) {
    stop(
      "`edges` must be edge operators (e.g. `K %-->% Y`) or a spec string ",
      "(e.g. \"K --> Y\").",
      call. = FALSE
    )
  }
  paste(spec, collapse = ", ")
}

# Notation of each edge read from `from` to `to` (`forward`) and the other way
# round (`backward`), e.g. "-->" and "<--".
.plot_edge_notations_of <- function(edges) {
  left <- c(Tail = "-", Arrow = "<", Circle = "o")
  right <- c(Tail = "-", Arrow = ">", Circle = "o")
  list(
    forward = paste0(left[edges$src_mark], "-", right[edges$dst_mark]),
    backward = paste0(left[edges$dst_mark], "-", right[edges$src_mark])
  )
}

# Which of the plot's edges are named in `spec` (NULL: all) and have a type in
# `type` (NULL: any), as a logical vector. Errors if `spec` names an edge the
# graph doesn't have.
.plot_match_edges <- function(p, spec, type) {
  edges <- p$edges
  nt <- .plot_edge_notations_of(edges)
  type_ok <- is.null(type) | nt$forward %in% type | nt$backward %in% type
  if (is.null(spec)) {
    return(type_ok)
  }
  # Parsed by the library, as a graph that takes any edges.
  wanted <- .plot_edges(jl_cgraph(spec, "UNKNOWN", TRUE))
  if (nrow(wanted) == 0L) {
    stop("`edges` names no edges.", call. = FALSE)
  }
  .plot_select_nodes(p, unique(c(wanted$from, wanted$to)), "edges")
  wn <- .plot_edge_notations_of(wanted)$forward
  selected <- rep(FALSE, nrow(edges))
  for (j in seq_len(nrow(wanted))) {
    fwd <- edges$from == wanted$from[j] &
      edges$to == wanted$to[j] &
      nt$forward == wn[j]
    bwd <- edges$from == wanted$to[j] &
      edges$to == wanted$from[j] &
      nt$backward == wn[j]
    hit <- fwd | bwd
    if (!any(hit)) {
      stop(
        sprintf(
          "`edges` names an edge not in the graph: %s %s %s.",
          wanted$from[j],
          wn[j],
          wanted$to[j]
        ),
        call. = FALSE
      )
    }
    selected <- selected | hit
  }
  selected & type_ok
}
