test_that("plot() and cgraph_plot() draw with the default layout", {
  skip_if_no_julia()
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off(), add = TRUE)

  expect_no_error(plot(test_dag()))
  expect_s3_class(plot(test_dag()), "cgraph_plot")
  expect_no_error(print(cgraph_plot(test_dag())))
})

test_that("cgraph_layout works for every layout method", {
  skip_if_no_julia()
  methods <- c(
    "sugiyama",
    "stress",
    "spring",
    "sfdp",
    "shell",
    "squaregrid"
  )

  for (m in methods) {
    coords <- cgraph_layout(test_dag(), method = m)
    expect_equal(nrow(coords), 4)
    expect_setequal(coords$name, c("A", "X", "Y", "M"))
    expect_true(is.numeric(coords$x))
    expect_true(is.numeric(coords$y))
  }
})

test_that("plot.cgraph draws with every layout method", {
  skip_if_no_julia()
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off(), add = TRUE)

  methods <- c(
    "sugiyama",
    "stress",
    "spring",
    "sfdp",
    "shell",
    "squaregrid"
  )
  for (m in methods) {
    expect_no_error(plot(test_dag(), layout = m))
  }
})

test_that("plot.cgraph draws with a pre-computed layout data.frame", {
  skip_if_no_julia()
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off(), add = TRUE)

  coords <- cgraph_layout(test_dag(), method = "stress")
  expect_no_error(plot(test_dag(), layout = coords))
})

test_that("plot.cgraph draws with a layout function", {
  skip_if_no_julia()
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off(), add = TRUE)

  expect_no_error(plot(test_dag(), layout = cgraph_layout))
})

test_that("styled plots draw without error", {
  skip_if_no_julia()
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off(), add = TRUE)

  expect_no_error(print(
    cgraph_plot(test_dag(), main = "Quick guide DAG", asp = 1) |>
      style_nodes(fill = "lightblue") |>
      style_nodes(fill = "red", nodes = "A") |>
      style_edges(col = "darkgray") |>
      style_edges(col = "blue", edges = A %-->% X) |>
      style_labels(fontsize = 8) |>
      style_title(col = "blue")
  ))
})

test_that("plot.cgraph renders every edge type without error", {
  skip_if_no_julia()
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off(), add = TRUE)

  g <- cgraph(
    "A --> B, C --- D, E <-> F, G o-> H, I o-- J, K o-o L",
    class = "UNKNOWN"
  )
  expect_no_error(plot(g, layout = "stress"))
})

test_that("plot.cgraph errors on an empty graph", {
  skip_if_no_julia()
  g <- cgraph("", class = "DAG")
  expect_error(plot(g), "empty graph")
})

test_that("plot.cgraph errors on a layout data.frame missing columns", {
  skip_if_no_julia()
  bad_layout <- data.frame(name = c("A", "X", "Y", "M"), x = 1:4)
  expect_error(
    plot(test_dag(), layout = bad_layout),
    "missing required column"
  )
})

test_that("print.cgraph_plot and plot.cgraph_plot redraw a saved plot", {
  skip_if_no_julia()
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off(), add = TRUE)

  p <- plot(test_dag())
  expect_s3_class(p, "cgraph_plot")
  expect_no_error(print(p))
  expect_no_error(plot(p))
})

test_that("node shapes draw for all or some nodes without error", {
  skip_if_no_julia()
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off(), add = TRUE)

  for (shape in c("square", "ellipse", "rect")) {
    expect_no_error(print(style_nodes(test_dag(), shape = shape)))
  }
  expect_no_error(print(style_nodes(test_dag(), shape = "square", nodes = "A")))
})


test_that("style_nodes() errors on an unknown shape", {
  skip_if_no_julia()
  expect_error(
    style_nodes(test_dag(), shape = "hexagon"),
    "Unknown node shape"
  )
})

test_that("ellipse/rect force an oblong box even for a short label", {
  ellipse <- .plot_shape_half_extents("ellipse", "A", list(fontsize = 10), 2)
  expect_true(ellipse[1] / ellipse[2] <= 1.4 + 1e-8)

  rect <- .plot_shape_half_extents("rect", "A", list(fontsize = 10), 2)
  expect_true(rect[1] / rect[2] <= 1.4 + 1e-8)
})

test_that("radius overrides label-based sizing", {
  skip_if_no_julia()
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off(), add = TRUE)

  expect_no_error(print(style_nodes(test_dag(), radius = 15)))
  expect_no_error(print(style_nodes(test_dag(), radius = 20, nodes = "A")))
})

test_that("style_edges() styles the partial-mark edge types independently", {
  skip_if_no_julia()
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off(), add = TRUE)

  g <- cgraph("A o-> B, C o-- D, E o-o F", class = "UNKNOWN")
  p <- cgraph_plot(g) |>
    style_edges(col = "red", type = "o->") |>
    style_edges(col = "blue", type = "o--") |>
    style_edges(col = "green", type = "o-o")
  expect_no_error(print(p))

  styles <- .plot_make_styles(edge_overrides = p$edge_overrides)
  cols <- vapply(
    seq_len(nrow(p$edges)),
    function(i) .plot_edge_style(p$edges, i, styles$edge_style)$col,
    character(1)
  )
  expect_identical(cols[p$edges$from == "A"], "red")
  expect_identical(cols[p$edges$from == "C"], "blue")
  expect_identical(cols[p$edges$from %in% c("E", "F")], "green")
})

test_that("circle/square always equalize half-extents regardless of label length", {
  short <- .plot_shape_half_extents(
    "circle",
    "A",
    list(fontsize = 10),
    2
  )
  expect_equal(short[1], short[2])

  long <- .plot_shape_half_extents(
    "circle",
    "A very very long label indeed",
    list(fontsize = 10),
    2
  )
  expect_equal(long[1], long[2])

  square <- .plot_shape_half_extents(
    "square",
    "A very very long label indeed",
    list(fontsize = 10),
    2
  )
  expect_equal(square[1], square[2])
})

test_that("node linestyle draws without error", {
  skip_if_no_julia()
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off(), add = TRUE)

  expect_no_error(print(style_nodes(test_dag(), linestyle = "dashed")))
})

test_that("label_nodes() overrides node text, falling back to the node name", {
  skip_if_no_julia()
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off(), add = TRUE)

  p <- label_nodes(test_dag(), A = "Confounder")
  expect_s3_class(p, "cgraph_plot")

  label_texts <- vapply(
    cgraph_grob(p)$children$cs.graph$children$node_gtree$children,
    function(g) {
      if (grepl("^label", g$name)) as.character(g$label) else NA_character_
    },
    character(1)
  )
  label_texts <- label_texts[!is.na(label_texts)]
  expect_true("Confounder" %in% label_texts)
  # A node not given a label keeps its own name
  expect_true("X" %in% label_texts)
})

test_that("layout accepts a named list of node positions", {
  skip_if_no_julia()
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off(), add = TRUE)

  dict_layout <- list(A = c(0, 1), X = c(1, 1), Y = c(2, 0.5), M = c(1.5, 0))
  expect_no_error(plot(test_dag(), layout = dict_layout))

  incomplete <- list(A = c(0, 0), X = c(1, 0))
  expect_error(
    plot(test_dag(), layout = incomplete),
    "missing a position"
  )
})

test_that("curvature draws globally and per-edge without error", {
  skip_if_no_julia()
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off(), add = TRUE)

  expect_no_error(print(style_edges(test_dag(), curvature = 0.3)))
  expect_no_error(print(
    style_edges(test_dag(), curvature = -0.2, edges = A %-->% X)
  ))
})

test_that("`edges` disambiguates parallel edges of different types", {
  skip_if_no_julia()
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off(), add = TRUE)

  admg <- cgraph("X --> Y, X <-> Y", class = "UNKNOWN")
  p <- cgraph_plot(admg) |>
    style_edges(col = "red", edges = X %-->% Y) |>
    style_edges(col = "blue", edges = X %<->% Y)
  expect_no_error(print(p))

  styles <- .plot_make_styles(edge_overrides = p$edge_overrides)
  s1 <- .plot_edge_style(p$edges, 1, styles$edge_style)
  s2 <- .plot_edge_style(p$edges, 2, styles$edge_style)
  expect_setequal(c(s1$col, s2$col), c("red", "blue"))
})

test_that("sugiyama layers follow the edges in every direction", {
  skip_if_no_julia()
  g <- cgraph(A %-->% B, B %-->% C)
  pos <- function(direction) {
    coords <- cgraph_layout(g, method = "sugiyama", direction = direction)
    coords[match(c("A", "B", "C"), coords$name), ]
  }
  expect_true(all(diff(pos("right")$x) > 0))
  expect_true(all(diff(pos("left")$x) < 0))
  expect_true(all(diff(pos("down")$y) < 0))
  expect_true(all(diff(pos("up")$y) > 0))
  expect_error(cgraph_layout(g, method = "sugiyama", direction = "sideways"))
})

test_that("sugiyama works for graphs that are not DAGs", {
  skip_if_no_julia()
  cyclic <- cgraph("A --> B, B --> C, C --> A", class = "UNKNOWN")
  pag <- cgraph("A o-> B, B <-> C, C --- D", class = "UNKNOWN")
  for (g in list(cyclic, pag)) {
    coords <- cgraph_layout(g, method = "sugiyama")
    expect_setequal(coords$name, nodes(g))
    expect_true(all(is.finite(c(coords$x, coords$y))))
  }
})

test_that("the random layouts are deterministic for a given seed", {
  skip_if_no_julia()
  for (m in c("stress", "spring", "sfdp")) {
    expect_identical(
      cgraph_layout(test_dag(), method = m),
      cgraph_layout(test_dag(), method = m)
    )
    expect_false(identical(
      cgraph_layout(test_dag(), method = m, seed = 1),
      cgraph_layout(test_dag(), method = m, seed = 2)
    ))
  }
})

test_that("stress handles awkward graphs", {
  skip_if_no_julia()

  graphs <- list(
    single = cgraph("A", class = "UG"),
    pair = cgraph("A --- B", class = "UG"),
    path = cgraph("A --- B, B --- C, C --- D", class = "UG"),
    isolated = cgraph("A --> B, C, D", class = "DAG"),
    components = cgraph("A --> B, C <-> D, D <-> E", class = "ADMG")
  )
  for (g in graphs) {
    coords <- cgraph_layout(g, method = "stress")
    expect_setequal(coords$name, nodes(g))
    expect_true(all(is.finite(c(coords$x, coords$y))))
    if (nrow(coords) > 1) {
      # No two nodes on top of each other.
      expect_gt(min(stats::dist(coords[, c("x", "y")])), 1e-3)
    }
  }
})

test_that("shell and squaregrid place nodes in nodes() order", {
  skip_if_no_julia()
  shell <- cgraph_layout(test_dag(), method = "shell")
  expect_equal(shell$name, nodes(test_dag()))
  expect_equal(sqrt(shell$x^2 + shell$y^2), rep(1, 4))
  grid <- cgraph_layout(test_dag(), method = "squaregrid")
  expect_equal(grid$x, c(0, 1, 0, 1))
  expect_equal(grid$y, c(0, 0, -1, -1))
})

# The text grobs drawn for edge `i` of the plot on the current device; edge
# content is only built at draw time, so the display list is forced first.
drawn_edge_texts <- function(i) {
  grid::grid.force()
  e <- grid::grid.get(paste0("edge.", i), grep = TRUE, global = TRUE)
  if (is.list(e) && !inherits(e, "grob")) {
    e <- e[[1L]]
  }
  Filter(function(k) inherits(k, "text"), e$children)
}

test_that("edge labels are drawn on the edges they are set for", {
  skip_if_no_julia()
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off(), add = TRUE)

  g <- cgraph("A --> B, B --> C")
  print(
    cgraph_plot(g) |>
      style_edges(label_col = "navy") |>
      style_edges(label = "hello", label_shift = 0.25, edges = A %-->% B)
  )
  texts <- drawn_edge_texts(1)
  expect_length(texts, 1)
  expect_identical(texts[[1]]$label, "hello")
  expect_identical(texts[[1]]$gp$col, "navy")
  expect_length(drawn_edge_texts(2), 0)

  # A fixed rotation, in degrees.
  print(style_edges(g, label = "x", label_rotation = 30))
  expect_equal(drawn_edge_texts(1)[[1]]$rot, 30)
})

test_that("edge labels follow the edge's angle and read upright", {
  path <- list(x = c(10, 0), y = c(10, 0))
  grob <- .plot_edge_label_grob(path, "lbl", list(fontsize = 9))
  # The edge points down-left (-135 degrees), so the text is turned to 45.
  expect_equal(grob$rot, 45)
})

test_that("numeric style fields are validated", {
  skip_if_no_julia()
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off(), add = TRUE)

  expect_error(
    print(style_edges(test_dag(), gap = -1)),
    "`gap` must be non-negative"
  )
  expect_error(
    print(style_edges(test_dag(), label = "x", label_shift = 2)),
    "`label_shift` must be between 0 and 1"
  )
  expect_error(
    print(style_edges(test_dag(), arrow_size = -1)),
    "`arrow_size` must be non-negative"
  )
  expect_error(
    print(style_nodes(test_dag(), radius = 0)),
    "`radius` must be positive"
  )
  expect_error(
    print(style_nodes(test_dag(), padding = -1, nodes = "X")),
    "`padding` must be non-negative, got -1 for node \"X\""
  )
  expect_no_error(print(style_edges(test_dag(), gap = 2)))
})

test_that("style_labels() styles single node labels", {
  skip_if_no_julia()
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off(), add = TRUE)

  p <- style_labels(test_dag(), col = "red", nodes = "A")
  label_cols <- vapply(
    Filter(
      function(g) grepl("^label", g$name),
      cgraph_grob(p)$children$cs.graph$children$node_gtree$children
    ),
    function(g) g$gp$col,
    character(1)
  )
  expect_identical(unname(label_cols[nodes(test_dag()) == "A"]), "red")
  expect_true(all(label_cols[nodes(test_dag()) != "A"] == "black"))
})

test_that(".plot_waypoints accepts matrices, data.frames, and point lists", {
  expected <- matrix(c(0, 1, 2, 3), ncol = 2, byrow = TRUE)
  expect_identical(.plot_waypoints(expected), expected)
  expect_identical(.plot_waypoints(list(c(0, 1), c(2, 3))), expected)
  expect_identical(
    .plot_waypoints(data.frame(x = c(0, 2), y = c(1, 3))),
    expected
  )
  expect_identical(.plot_waypoints(c(0, 1)), matrix(c(0, 1), ncol = 2))
  expect_error(.plot_waypoints("a"), "two-column matrix")
})

test_that("a path runs in the edge's own direction however it is selected", {
  skip_if_no_julia()
  g <- cgraph("A --- B", class = "UG")
  path <- list(c(0, 1), c(2, 3))
  forward <- style_edges(g, path = path, edges = A %---% B)
  reversed <- style_edges(g, path = path, edges = B %---% A)
  expect_identical(forward$edge_overrides, reversed$edge_overrides)
  expect_identical(
    forward$edge_overrides[[1]]$path,
    matrix(c(0, 1, 2, 3), ncol = 2, byrow = TRUE)
  )
})

test_that(".plot_clip_polyline clips a path at both node boundaries", {
  # From a circle of radius 1 at (0, 0) up through (0, 5) to a circle of
  # radius 1 at (5, 5).
  clipped <- .plot_clip_polyline(
    c(0, 0, 5),
    c(0, 5, 5),
    "circle",
    1,
    1,
    "circle",
    1,
    1
  )
  expect_equal(clipped$x, c(0, 0, 4), tolerance = 1e-6)
  expect_equal(clipped$y, c(1, 5, 5), tolerance = 1e-6)
  # Overlapping nodes leave nothing to draw.
  expect_null(.plot_clip_polyline(
    c(0, 0.5),
    c(0, 0),
    "circle",
    1,
    1,
    "circle",
    1,
    1
  ))
})

test_that("explicit edge paths draw and widen the plotted range", {
  skip_if_no_julia()
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off(), add = TRUE)

  p <- cgraph_plot(
    cgraph("A --> B"),
    layout = list(A = c(0, 0), B = c(1, 0))
  ) |>
    style_edges(path = c(0.5, 2), edges = A %-->% B)
  expect_no_error(print(p))
  expect_identical(cgraph_grob(p)$children$cs.graph$cs_y_range, c(0, 2))
})

test_that("sugiyama routes long edges through bend points", {
  skip_if_no_julia()
  g <- cgraph("A --> X, X --> Y, A --> Y")
  routed <- .plot_sugiyama(g, "right")
  edges <- .plot_edges(g)
  long <- which(edges$from == "A" & edges$to == "Y")
  expect_gt(nrow(routed$paths[[long]]), 0)
  expect_identical(nrow(routed$paths[[which(edges$to == "X")]]), 0L)
  expect_identical(routed$coords$name, nodes(g))

  # Parallel edges between one pair keep fanning out instead.
  admg <- cgraph("X --> Y, X <-> Y", class = "ADMG")
  expect_true(all(vapply(.plot_sugiyama(admg, "right")$paths, is.null, NA)))

  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off(), add = TRUE)
  expect_no_error(plot(g, layout = "sugiyama", direction = "down"))
})

test_that("| and / arrange plots, flattening chains of one operator", {
  skip_if_no_julia()
  p <- cgraph_plot(test_dag())

  row <- p | p | p
  expect_s3_class(row, "cgraph_plots")
  expect_equal(c(row$nrow, row$ncol), c(1L, 3L))

  col <- p / p
  expect_equal(c(col$nrow, col$ncol), c(2L, 1L))

  nested <- (p | p) / p
  expect_equal(c(nested$nrow, nested$ncol), c(2L, 1L))
  expect_s3_class(nested$plots[[1]], "cgraph_plots")

  # A graph is plotted with the defaults
  expect_s3_class((test_dag() | p)$plots[[1]], "cgraph_plot")
  expect_error(p + p, "combine only with")
  expect_error(style_nodes(p | p, fill = "red"), "before arranging")
})

test_that("cgraph_plot_grid() sizes the grid and checks its arguments", {
  skip_if_no_julia()
  p <- cgraph_plot(test_dag())
  ps <- rep(list(p), 5)

  g <- cgraph_plot_grid(ps)
  expect_equal(c(g$nrow, g$ncol), c(2L, 3L))
  g <- cgraph_plot_grid(ps, nrow = 1)
  expect_equal(c(g$nrow, g$ncol), c(1L, 5L))
  g <- cgraph_plot_grid(p, p, ncol = 1)
  expect_equal(c(g$nrow, g$ncol), c(2L, 1L))

  expect_error(cgraph_plot_grid(ps, nrow = 2, ncol = 2), "room for 4")
  expect_error(cgraph_plot_grid(), "at least one")
  expect_error(cgraph_plot_grid(p, p, widths = 1), "one per column")
  expect_error(cgraph_plot_grid(p, p, spacing = 1), "grid::unit")
})

test_that("arranged plots draw without error", {
  skip_if_no_julia()
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off(), add = TRUE)

  p <- cgraph_plot(test_dag(), main = "A")
  expect_no_error(print((p | style_nodes(p, fill = "salmon")) / p))
  expect_no_error(print(cgraph_plot_grid(
    p,
    p,
    p,
    byrow = FALSE,
    widths = c(2, 1),
    spacing = grid::unit(5, "mm")
  )))
  expect_s3_class(cgraph_grob(p | p), "gTree")
})

test_that("asp = 1 gives one x-unit the same length as one y-unit", {
  skip_if_no_julia()
  grDevices::pdf(NULL, width = 9, height = 4)
  on.exit(grDevices::dev.off(), add = TRUE)

  g <- cgraph("A --> B, B --> C, C --> D", class = "UNKNOWN")
  sq <- list(A = c(0, 0), B = c(1, 0), C = c(1, 1), D = c(0, 1))
  grid::grid.newpage()
  grid::grid.draw(cgraph_grob(cgraph_plot(g, layout = sq, asp = 1)))
  grid::seekViewport("cs.vp")
  w <- grid::convertWidth(grid::unit(1, "npc"), "mm", valueOnly = TRUE)
  h <- grid::convertHeight(grid::unit(1, "npc"), "mm", valueOnly = TRUE)
  expect_equal(w, h, tolerance = 1e-6)
})

test_that("a thick node border stays clear of edge ends", {
  skip_if_no_julia()
  p <- cgraph_plot(cgraph(A %-->% B)) |> style_nodes(lwd = 25)
  g <- cgraph_grob(p)
  nodes <- grid::getGrob(g, "node_gtree")
  r_drawn <- grid::convertWidth(nodes$children[[1]]$r, "mm", valueOnly = TRUE)
  stroke_half_mm <- 25 / 192 * 25.4
  geom <- grid::getGrob(g, "edge.1")$geom_to
  expect_equal(geom$hw, r_drawn + stroke_half_mm)
})

test_that("open circles clear square and ellipse nodes at a slant", {
  # Leaving the right side of a square of half-width 5 at 60 degrees: one
  # radius out along the edge would put the circle 0.5 into the square.
  dir <- c(cos(pi / 3), sin(pi / 3))
  cc <- .plot_circle_mark_center(5, 2, dir, 1, 0, 0, "square", 5, 5)
  expect_equal(
    .shape_distance(cc[1], cc[2], 0, 0, "square", 5, 5),
    1,
    tolerance = 1e-4
  )
  expect_equal(cc, c(5, 2) + 2 * dir, tolerance = 1e-4)

  # Head-on into a circle node it sits one radius out.
  expect_equal(
    .plot_circle_mark_center(5, 0, c(1, 0), 1, 0, 0, "circle", 5, 5),
    c(6, 0),
    tolerance = 1e-4
  )

  # A point on a wide ellipse's boundary, leaving at a slant.
  th <- 0.3
  tip <- c(6 * cos(th), 3 * sin(th))
  cc <- .plot_circle_mark_center(
    tip[1],
    tip[2],
    c(1, 0),
    1,
    0,
    0,
    "ellipse",
    6,
    3
  )
  expect_equal(
    .shape_distance(cc[1], cc[2], 0, 0, "ellipse", 6, 3),
    1,
    tolerance = 1e-3
  )
})

test_that("dashes are fitted to start and end on a whole dash", {
  expect_identical(.plot_lty_pattern("dashed"), c(4L, 4L))
  expect_identical(.plot_lty_pattern(4), c(1L, 3L, 4L, 3L))
  expect_identical(.plot_lty_pattern("1F"), c(1L, 15L))
  expect_null(.plot_lty_pattern("solid"))
  expect_null(.plot_lty_pattern(0))

  d <- .plot_fit_dashes(c(0, 4, 4), c(0, 0, 6), c(4, 4), 0.3)
  ends <- split(data.frame(x = d$x, y = d$y), d$id)
  first <- ends[[1]]
  last <- ends[[length(ends)]]
  expect_equal(c(first$x[1], first$y[1]), c(0, 0))
  expect_equal(c(last$x[nrow(last)], last$y[nrow(last)]), c(4, 6))
  # Every dash has the same arc length, as does every gap.
  arc <- function(p) sum(sqrt(diff(p$x)^2 + diff(p$y)^2))
  k <- length(ends)
  expect_equal(unname(vapply(ends, arc, numeric(1))), rep(10 / (2 * k - 1), k))

  # A short edge still gets dash-gap-dash.
  expect_length(unique(.plot_fit_dashes(c(0, 1), c(0, 0), c(4, 4), 0.3)$id), 2)
})

test_that("dashed edges draw as solid dashes with solid marks", {
  skip_if_no_julia()
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off(), add = TRUE)

  g <- cgraph("A o-> B", class = "UNKNOWN")
  print(style_edges(g, lty = "dashed"))
  grid::grid.force()
  e <- grid::grid.get("edge.1", grep = TRUE, global = TRUE)
  if (is.list(e) && !inherits(e, "grob")) {
    e <- e[[1L]]
  }
  kinds <- vapply(e$children, function(k) class(k)[1], character(1))
  expect_true(all(c("polyline", "polygon", "circle") %in% kinds))
  for (k in e$children) {
    expect_identical(k$gp$lty, "solid")
  }
})
