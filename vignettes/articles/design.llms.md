# Design

Source: [`vignettes/articles/design.qmd`](https://github.com/BjarkeHautop/CausalStructures/blob/HEAD/vignettes/articles/design.qmd)

This page explains some of the choices behind CausalStructures, and what they mean for you as a user. You don’t need any of it to use the package, but it may answer a few “why does it work like this?” questions.

## Why is there a compiled library?

The algorithms in CausalStructures are not written in R. They live in the Julia package [CausalStructures.jl](https://github.com/BjarkeHautop/CausalStructures.jl), which is compiled into a shared library that `jlbind::install_library()` downloads or builds once. [jlbind](https://bjarkehautop.github.io/jlbind/) is the package that compiles the library and connects R to it; its documentation explains how this works. Every function in this package is a single call into that library, so the R and Julia packages give the same answers, and new algorithms in CausalStructures.jl can be made available in R with little extra code.

A graph made by `cgraph()` lives inside the library, and the `cgraph` object you get back refers to it. You can still save a graph with `saveRDS()` or `save()` and load it again in another session as usual.[^1]

## How CausalStructures.jl stores graphs

Since every graph lives in the compiled library, how CausalStructures.jl stores it decides which operations are fast, in R too. This section describes the Julia package’s internals; you don’t need them to use the R package.

Every graph in CausalStructures.jl precomputes and stores each node’s parents, children, spouses, and neighbors directly, so `parents()`, `children()`, `spouses()`, and `neighbors()` are effectively $O(1)$ lookups rather than scans over the whole edge set. Many higher-level algorithms, including `d_separated()`/`m_separated()`, `minimal_separator()`, and adjustment-set search, are built on these primitive operations, so their performance depends directly on the efficiency of these basic queries.

This is the same idea [Graphs.jl](https://github.com/JuliaGraphs/Graphs.jl) (the standard Julia graph library) uses for directed graphs. Its `SimpleDiGraph` stores both the children and the parents of each node, so both can be looked up directly. CausalStructures.jl extends it to every graph class by giving each node one *bucket* per kind of neighbor the class allows. A DAG has two buckets (parents and children), an ADMG three (parents, spouses, children), and a PAG nine, one for each pair of edge marks such as `o->` or `<-o`. A query for “the spouses of `X`” then reads one bucket instead of filtering all of `X`’s edges by type.

The buckets are stored in a packed compressed sparse row (CSR) format, i.e. a single vector holding the neighbors of every node, with offsets marking where each node’s buckets start. This uses less memory than storing a separate vector per node, and queries are equally fast. The downside is that a graph cannot be modified in place, so `add_edges()`, `remove_edges()`, `add_nodes()`, and `remove_nodes()` construct a new graph[^2]. When making several changes, pass them in one call, e.g. `add_edges(g, A %-->% B, B %-->% C)`.

## Footnotes

[^1]: This works through ALTREP, R’s mechanism for objects whose data lives outside R. When a `cgraph` is saved, R stores a plain description of the graph (its class, nodes and edges), and the graph is rebuilt in the library the first time it is used after loading. See [Saving Julia objects](https://bjarkehautop.github.io/jlbind/vignettes/technical-details.html#saving-julia-objects) in jlbind’s documentation for details.

[^2]: Adjacency lists would allow cheap in-place edits at the cost of more memory. Supporting several storage backends, so you can pick the one suited to your workload, may be added in the future.
