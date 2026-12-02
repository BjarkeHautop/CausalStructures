# Changelog

Source: [`NEWS.md`](https://github.com/BjarkeHautop/CausalStructures/blob/HEAD/NEWS.md)

## CausalStructures (development version)

### New features

- `cgraph()` gains `validate`: `validate = FALSE` skips checking the graph against the structural constraints of its class, for graphs known to be valid.

### Breaking changes

- `style_edges()` selects edges with `edges`, written as in `cgraph()` (e.g. `edges = K %-->% Y`), replacing `from` and `to`.

### Bug fixes

- Plots: an open-circle (`o`) endpoint no longer overlaps a square or rect node when its edge meets the node’s side at a slant or ends near a corner, and the edge’s line now starts at the circle rather than showing between it and the node.
- Plots: a dashed edge (`style_edges(lty = )`) has its dashes stretched or squeezed slightly so the line starts and ends on a whole dash, rather than ending on a gap or a dash cut short at an arrowhead or circle. Arrowheads and circles of a dashed edge are drawn with solid outlines.

## CausalStructures 0.1.0

- Initial release.
