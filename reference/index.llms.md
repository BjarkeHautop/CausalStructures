# Function reference

## Construction

Build causal graphs.

[`cgraph()`](../reference/cgraph.llms.md)  
Create a causal graph

[`` `%–>%` ``](../reference/edge-operators.llms.md) [`` `%<–%` ``](../reference/edge-operators.llms.md) [`` `%—%` ``](../reference/edge-operators.llms.md) [`` `%<->%` ``](../reference/edge-operators.llms.md) [`` `%o->%` ``](../reference/edge-operators.llms.md) [`` `%<-o%` ``](../reference/edge-operators.llms.md) [`` `%o–%` ``](../reference/edge-operators.llms.md) [`` `%–o%` ``](../reference/edge-operators.llms.md) [`` `%o-o%` ``](../reference/edge-operators.llms.md) [`` `%!–>%` ``](../reference/edge-operators.llms.md) [`` `%!<–%` ``](../reference/edge-operators.llms.md)  
Edge specification operators

[`` `==`( ``*`<cgraph>`*`)`](../reference/cgraph-equality.llms.md) [`` `!=`( ``*`<cgraph>`*`)`](../reference/cgraph-equality.llms.md)  
Compare two graphs

## Graph queries

Whole-graph queries: nodes, edges, and adjacency.

[`nodes()`](../reference/graph-queries.llms.md) [`topological_sort()`](../reference/graph-queries.llms.md) [`exogenous_nodes()`](../reference/graph-queries.llms.md)  
Graph-level node queries

[`has_edge()`](../reference/has_edge.llms.md)  
Test whether two nodes are adjacent

[`edges()`](../reference/edges.llms.md)  
Get all edges in a graph

## Node-set queries

Relatives of a single node.

[`ancestors()`](../reference/node-queries.llms.md) [`descendants()`](../reference/node-queries.llms.md) [`parents()`](../reference/node-queries.llms.md) [`children()`](../reference/node-queries.llms.md) [`spouses()`](../reference/node-queries.llms.md)  
Node-set queries

[`markov_blanket()`](../reference/markov_blanket.llms.md)  
Markov blanket of a node

[`neighbors()`](../reference/neighbors.llms.md)  
Neighbors of a node

[`possible_ancestors()`](../reference/possible-queries.llms.md) [`possible_descendants()`](../reference/possible-queries.llms.md)  
Possible-ancestor/descendant node-set queries

[`anteriors()`](../reference/anteriors.llms.md) [`posteriors()`](../reference/anteriors.llms.md)  
Anterior/posterior node-set queries

[`possible_d_sep()`](../reference/possible_d_sep.llms.md)  
Find the D-SEP set of two nodes

[`districts()`](../reference/districts.llms.md)  
Districts of a mixed graph

## Graph class predicates

Test structural properties of a graph.

[`is_dag()`](../reference/predicates.llms.md) [`is_pdag()`](../reference/predicates.llms.md) [`is_cpdag()`](../reference/predicates.llms.md) [`is_mpdag()`](../reference/predicates.llms.md) [`is_ug()`](../reference/predicates.llms.md) [`is_admg()`](../reference/predicates.llms.md) [`is_ag()`](../reference/predicates.llms.md) [`is_mag()`](../reference/predicates.llms.md) [`is_pag()`](../reference/predicates.llms.md) [`is_simple()`](../reference/predicates.llms.md) [`is_acyclic()`](../reference/predicates.llms.md)  
Graph class predicates

## Transformations

Derive a new graph from an existing one.

[`skeleton()`](../reference/skeleton.llms.md)  
Drop edge marks to an undirected graph

[`moralize()`](../reference/moralize.llms.md)  
Moralize a graph

[`dag_to_cpdag()`](../reference/dag_to_cpdag.llms.md)  
Convert a DAG to its CPDAG

[`dag_from_pdag()`](../reference/dag_from_pdag.llms.md)  
Extend a PDAG to a consistent DAG

[`has_consistent_extension()`](../reference/has_consistent_extension.llms.md)  
Check whether a PDAG has a consistent DAG extension

[`meek_closure()`](../reference/meek_closure.llms.md)  
Apply Meek's orientation rules

[`apply_background_knowledge()`](../reference/apply_background_knowledge.llms.md)  
Apply background knowledge to a PDAG

[`dag_to_mpdag()`](../reference/dag_to_mpdag.llms.md)  
Convert a DAG to its MPDAG

[`ag_to_mag()`](../reference/ag_to_mag.llms.md)  
Convert an AG to a Markov equivalent MAG

[`mag_to_pag()`](../reference/mag_to_pag.llms.md)  
Map a MAG to its PAG equivalence class

[`mag_from_pag()`](../reference/mag_from_pag.llms.md)  
Resolve a PAG to a representative MAG

[`subgraph()`](../reference/subgraph.llms.md)  
Induced subgraph

[`latent_project()`](../reference/latent_project.llms.md)  
Project out latent variables

[`exogenize()`](../reference/exogenize.llms.md)  
Make nodes exogenous

[`normalize_latent_structure()`](../reference/normalize_latent_structure.llms.md)  
Normalize latent structure

[`condition_marginalize()`](../reference/condition_marginalize.llms.md)  
Condition and marginalize a graph

## Mutation and reclassification

Add or remove edges/nodes, or change a graph’s tagged class.

[`add_edges()`](../reference/edge-mutation.llms.md) [`remove_edges()`](../reference/edge-mutation.llms.md)  
Add or remove edges

[`add_nodes()`](../reference/node-mutation.llms.md) [`remove_nodes()`](../reference/node-mutation.llms.md)  
Add or remove isolated nodes

[`reclass()`](../reference/reclass.llms.md)  
Reclassify a graph

## Separation and identification

d-/m-separation and adjustment/frontdoor/IV identification.

[`d_separated()`](../reference/d_separated.llms.md)  
Test d-separation

[`m_separated()`](../reference/m_separated.llms.md)  
Test m-separation

[`minimal_separator()`](../reference/minimal_separator.llms.md)  
Find a minimal separator

[`adjustment_set()`](../reference/adjustment_set.llms.md)  
Find an adjustment set

[`frontdoor_set()`](../reference/frontdoor_set.llms.md)  
Find a frontdoor adjustment set

[`is_valid_backdoor()`](../reference/is_valid_backdoor.llms.md)  
Validate a backdoor adjustment set

[`all_backdoor_sets()`](../reference/all_backdoor_sets.llms.md)  
Enumerate backdoor adjustment sets

[`all_frontdoor_sets()`](../reference/all_frontdoor_sets.llms.md)  
Enumerate frontdoor adjustment sets

[`is_valid_adjustment()`](../reference/is_valid_adjustment.llms.md)  
Validate an adjustment set

[`all_adjustment_sets()`](../reference/all_adjustment_sets.llms.md)  
Enumerate all valid adjustment sets

[`is_valid_frontdoor()`](../reference/is_valid_frontdoor.llms.md)  
Validate a frontdoor criterion set

[`is_valid_iv()`](../reference/is_valid_iv.llms.md)  
Validate instrumental variables

[`all_iv_sets()`](../reference/all_iv_sets.llms.md)  
Enumerate all valid instrumental variable sets

[`iv_set()`](../reference/iv_set.llms.md)  
Find an instrument and its conditioning set

[`backdoor_set()`](../reference/backdoor_set.llms.md)  
Find a generalized backdoor set

[`id()`](../reference/id.llms.md) [`idc()`](../reference/id.llms.md)  
Identify an interventional distribution

[`idp()`](../reference/idp.llms.md) [`cidp()`](../reference/idp.llms.md)  
Identify an interventional distribution from a PAG

## Local IDA

Local structure-learning identification (IDA and its variants).

[`possible_parent_sets()`](../reference/possible_parent_sets.llms.md)  
Enumerate possible parent sets (local IDA)

[`possible_joint_parent_sets()`](../reference/possible_joint_parent_sets.llms.md)  
Enumerate possible joint parent sets (joint-IDA)

[`possible_optimal_adjustment_sets()`](../reference/possible_optimal_adjustment_sets.llms.md)  
Enumerate possible optimal adjustment sets (O-set-based IDA)

[`possible_local_structures()`](../reference/possible_local_structures.llms.md)  
Enumerate valid local structures at a node of a PAG

[`maximal_local_mag()`](../reference/maximal_local_mag.llms.md)  
Build the maximal local MAG for a local structure

[`pagcauses()`](../reference/pagcauses.llms.md)  
Find every possible causal effect in a PAG (PAGcauses)

## Equivalence classes

Count and enumerate Markov equivalent graphs.

[`count_dags()`](../reference/equivalence.llms.md) [`enumerate_dags()`](../reference/equivalence.llms.md)  
Count and enumerate DAGs in a Markov equivalence class

[`markov_equivalent()`](../reference/markov_equivalent.llms.md)  
Test whether two graphs are Markov equivalent

[`enumerate_mags()`](../reference/enumerate_mags.llms.md)  
Enumerate MAGs in a PAG equivalence class

## Metrics

Compare two graphs, e.g. a learned graph with the true one.

[`hd()`](../reference/hamming.llms.md) [`shd()`](../reference/hamming.llms.md)  
Hamming distances between two graphs

[`aid()`](../reference/aid.llms.md)  
Adjustment Identification Distance

[`separation_distance()`](../reference/separation_distance.llms.md)  
Separation distance between two graphs

[`sc_metric()`](../reference/sc-metrics.llms.md) [`markov_metric()`](../reference/sc-metrics.llms.md) [`faithfulness_metric()`](../reference/sc-metrics.llms.md)  
Separation/connection metrics between two graphs

## Generation and simulation

[`simulate_data()`](../reference/simulate_data.llms.md)  
Simulate data from a DAG

[`generate_graph()`](../reference/generate_graph.llms.md)  
Generate a random graph

[`uniform_dag()`](../reference/uniform_dag.llms.md) [`uniform_dag_counts()`](../reference/uniform_dag.llms.md)  
Generate a uniformly random DAG

## Plotting

[`cgraph_plot()`](../reference/cgraph_plot.llms.md) [`plot(`*`<cgraph>`*`)`](../reference/cgraph_plot.llms.md)  
Plot a causal graph

[`style_nodes()`](../reference/plot-styling.llms.md) [`style_labels()`](../reference/plot-styling.llms.md) [`style_title()`](../reference/plot-styling.llms.md) [`label_nodes()`](../reference/plot-styling.llms.md) [`style_edges()`](../reference/plot-styling.llms.md)  
Style the nodes, edges and labels of a plot

[`cgraph_plot_grid()`](../reference/cgraph_plot_grid.llms.md) [`Ops(`*`<cgraph_plot>`*`)`](../reference/cgraph_plot_grid.llms.md) [`Ops(`*`<cgraph_plots>`*`)`](../reference/cgraph_plot_grid.llms.md)  
Arrange several plots in one figure

[`cgraph_grob()`](../reference/cgraph_grob.llms.md)  
Grid grob of a causal graph plot

[`cgraph_layout()`](../reference/cgraph_layout.llms.md)  
Compute a graph layout

[`plot_options()`](../reference/plot_options.llms.md)  
Get or set global default plot styles

[`plot_default_options()`](../reference/plot_default_options.llms.md)  
Default plot styling options

## Setup

Check that the compiled CausalStructures.jl library is available, and package options.

[`julia_ready()`](../reference/julia_ready.llms.md)  
Is the compiled CausalStructures.jl library available?

[`CausalStructures_options`](../reference/CausalStructures_options.llms.md)  
Package options
