# Introduction Factor Graphs
- **Random Variables** are used to model the probability of events. E.g. ``Epid`` models the probability of an epidemic. The **range** of this random variable can either be ``[true, false]``.
- In a modeling context there are several RVs: e.g. also ``Nat.Flood`` (probability of a natural flooding)
- A **world** is a specific assignment of all RV´s
- **Factors** model the relationship between the RV´s. A factor is a function that returns a **potential** to a given **assigmenent**.
- Potentials can be thought of as a compatibility score for an assignment: e.g. ``\phi(Epid = true, Nat.Flood = True)`` could be ``8``

## Factor Graph Definition
- Technically, a Factor Graph is a tuple ``(V,E)`` with the vertices ``V = R \cup \Phi`` where ``R = \{R_1, ..., R_n\}`` are the random variables and ``\Phi`` are the Factors. The edges ``E`` are thus ``E \subseteq R \times \Phi``
- ``range(R)`` are the possible values a Random Variable can take
- A factor is a n-dimensional function (n = number of connected RVs). The values of this function  (**potentials**) are given by
```math
\phi_j(R_j): (\times_{R \in R_j} range(R)) \to \mathbb{R}_{>0}
```
- Let ``R_j`` be the RVs that are connected to the j-th Factor: the joint potential is given by ``\Psi = \prod_{j=1}^m \phi_j(R_j)``
- to get probabilities the joint potential has to be normalized with ``Z = \sum_r \prod_{j=1}^m \phi_j(r_j)``:
```math
\mathbb{P}(R_1, ..., R_n) = \frac{1}{Z} \Psi
```

# API Overview
## Factor Graph

| Function | Short description | Return | MISC |
|:---------|:------------------|:-------|:-----|
|[`FactorGraph()`](@ref)| Empty Factor Graph |[`FactorGraph`](@ref)||
|[`numnodes(fg)`](@ref)| number factors + RVs |`int`||
|[`is_valid(fg)`](@ref)| Check weather a Factor Graph is valid |`Bool`||
|[`is_connected(fg)`](@ref)| all rvs are reachable from each other |`Bool`||
|**Random Variables**||||
|[`has_rv(fg, name)`](@ref)| `name` of RV |`Bool`||
|[`rvs(fg)`](@ref rvs(fg::FactorGraph))| All RVs |`ValueIterator`||
|[`get_rvs(fg, str)`](@ref)| RVs that contain `str` in their name |`Vector{`[RandVar](@ref)`}`|deprecated|
|[`get_rv(fg, name)`](@ref)|  `name` of RV  |[`RandVar`](@ref)||
|[`numrvs(fg)`](@ref)| |`int`||
|[`add_rv!(fg, rv)`](@ref)| returns `false` if RV with the given name exists already |`Bool`||
|[`rem_rv!(fg, name)`](@ref)| |`Bool`||
|[`reachable(fg, from, to)`](@ref)| [`RandVar`](@ref) from can reach [`RandVar`](@ref) to in [`FactorGraph`](@ref) fg|`Bool`||
|**Factors**||||
|[`has_factor(fg, name)`](@ref)| `name` of factor |`Bool`||
|[`factors(fg)`](@ref)|  All factors|`ValueIterator`||
|[`get_factor(fg, name)`](@ref)| `name` of factor |[`Factor`](@ref)||
|[`numfactors(fg)`](@ref)| |`int`||
|[`add_factor!(fg, factor)`](@ref)|  returns `false` if [`Factor`](@ref) with the given name exists already |`Bool`||
|[`rem_factor!(fg, factor)`](@ref)| |`Bool`||
|[`unknown_factors(fg, factor)`](@ref)| Factor is unknown when no potentials are given  |`Vector{`[Factor](@ref)`}`||
|**Edges**||||
|[`edges(fg, f)`](@ref)| All RVs connected to the [`Factor`](@ref) `f`|`Set{`[RandVar](@ref)`}`||
|[`edges(fg, rv)`](@ref)| All Factors connected to [`RandVar`](@ref) `rv`|`Set{`[Factor](@ref)`}`||
|[`add_edge!(fg, rv, f)`](@ref), [`add_edge!(fg, f, rv)`](@ref)| Add an Edge between [`Factor`](@ref) `f` and [`RandVar`](@ref) `rv`|`Bool`||
|[`has_edge(fg, f, rv)`](@ref), [`has_edge(fg, rv, f)`](@ref)| Edge between [`Factor`](@ref) `f` and [`RandVar`](@ref) `rv`|`Bool`||
|[`rem_edge!(fg, rv, f)`](@ref), [`rem_edge!(fg, f, rv)`](@ref)| Remove an Edge between [`Factor`](@ref) `f` and [`RandVar`](@ref) `rv`|`Bool`||

## Factor
| Function | Short description | Return | MISC |
|:---------|:------------------|:-------|:-----|
|[`name(factor)`](@ref name(f::Factor))| |`String`||
|[`potentials(factor)`](@ref)| | `Array`||
|[`rvs(factor)`](@ref rvs(f::Factor))| All connected Random Variables |`Vector{`[`RandVar`](@ref)`}`||
|[`potential(factor, conf)`](@ref)| Potential for a Configuration `conf`. `NaN` if not available.  | `AbstractFloat`||
|[`print_potentials(f, io)`](@ref)| Print potentials for [Factor](@ref) `f` to IO `io` | ||
|[`is_unknown(f)`](@ref)| [Factor](@ref) f has no potentials  | `Bool`||
|[`configuration_range(factor)`](@ref)| configuration range of all rvs connected to the Factor f |`Vector{Vector}`||
|[`is_valid(f)`](@ref)| Check whether the [Factor](@ref) `f` is valid (i.e., all potentials are specified) | `Bool`||


### Factor > DiscreteFactor
| Function | Short description | Return | MISC |
|:---------|:------------------|:-------|:-----|
|[`DiscreteFactor(name, rvs, ps)`](@ref)| create DiscreteFactor with a `String` name, a `Vector{`[`DiscreteRV`](@ref)`}` rvs and potentials ps |[`DiscreteFactor`](@ref)||
|[`rvs(df)`](@ref rvs(f::DiscreteFactor))| All connected [DiscreteRV](@ref) for [DiscreteFactor](@ref) `df` |`Vector{`[`DiscreteRV`](@ref)`}`||
|[`rvpos(df, drv)`](@ref)| Position of [DiscreteRV](@ref) `drv` in [DiscreteFactor](@ref) `df` | `int`||

## RandVar
| Function | Short description | Return | MISC |
|:---------|:------------------|:-------|:-----|
|[`name(rv)`](@ref name(rv::RandVar))| |`String`||
|[`range(rv)`](@ref hACP.range(rv::RandVar))| |`Vector`||
|[`evidence(rv)`](@ref)| |`Any`||
|[`set_evidence!(rv, val)`](@ref)| Set evidence to val of type `Any` |`Bool`||

### RandVar > DiscreteRV
| Function | Short description | Return | MISC |
|:---------|:------------------|:-------|:-----|
|[`DiscreteRV(name, range, evidence)`](@ref), [`DiscreteRV(name, range)`](@ref), [`DiscreteRV(name)`](@ref)| Create [`DiscreteRV`](@ref) with a `String` name, a `Vector` range and an evidence of Type `Any`. If `range` not set init with `[true, false]`. If `evidence` not set init with no evidence. |[`DiscreteRV`](@ref)||