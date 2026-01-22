# FactorGraph Overview

- get_x -> return collection
- x -> return Iterator

| Function | Short description | Return | MISC |
|:---------|:------------------|:-------|:-----|
|[`FactorGraph()`](@ref)| Empty Factor Graph |[`FactorGraph`](@ref)||
|[`numnodes(fg)`](@ref)| number factors + RVs |`int`||
|**Random Variables**||||
|[`has_rv(fg, name)`](@ref)| `name` of RV |`Bool`||
|[`rvs(fg)`](@ref)| All RVs |`ValueIterator`||
|[`get_rvs(fg, str)`](@ref)| RVs that contain `str` in their name |`Vector{RandVar}`|deprecated|
|[`get_rv(fg, name)`](@ref)|  `name` of RV  |[`RandVar`](@ref)||
|[`numrvs(fg)`](@ref)| |`int`||
|[`add_rv!(fg, rv)`](@ref)| |`Bool`||
|[`rem_rv!(fg, name)`](@ref)| |`Bool`||
|**Factors**||||
|[`has_factor(fg, name)`](@ref)| `name` of factor |`Bool`||
|[`factors(fg)`](@ref)|  All factors|`ValueIterator`||
|[`get_factor(fg, name)`](@ref)| `name` of factor |[`Factor`](@ref)||
|[`numfactors(fg)`](@ref)| |`int`||
|[`add_factor!(fg, factor)`](@ref)| |`Bool`||
|[`rem_factor!(fg, factor)`](@ref)| |`Bool`||
|**Edges**||||
|[`edges(fg, f)`](@ref)| All RVs connected to the [`Factor`](@ref) 'f'|`Set{` [RandVar](@ref) `}`||