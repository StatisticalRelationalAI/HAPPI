# Introduction Parameterized Factor Graphs
- First-order view on Random Variables: `Sick.alice` and `Sick.Bob` to `Sick(E)` where `E` is a logical variable
- **Logical Variable (LogVar)**: variable with possible values (constants) e.g. "E can be Alice or Bob" ``domain(E) = {Alice, Bob}``
- **Constraint**: a constraint (set of valid assignments) on the logvars e.g. ``(X, {Alice})`` only Alice is allowed
- **Parameterized Random Variable (PRV)**: a "lifted" Random Variable (actually a set of RVs) e.g. ``Salery(E)`` where ``E`` is a logvar
- **Parameterized Factor (Parfactor)**: factor for PRVs, e.g. ``\phi(Salery(e), Gender(e))``. A Factor maps potentials to configurations of the connected PRVs.
- **Counting Random Variable (CRV)**: when the arguments order does not matter: represent the possible assignment to undistiguishable random variables by a set of histograms. (assignment = the value of occurence of each element in the union of domains)
- **ground(PFG)** corresponding factor graph to Paramterized Factor Graph
- Evidence in PFGs with evidence Parfactors: if value r is observed for a grounding of A, set up Parfactor `g_e` with a constraint restricting the constants to the observed `A`. Range value r mapped to 1 and all range values `r' \neq r` to `0`

# Parameterized Factor Graphs
- A **PFG** ``G`` is a tuple ``(V,E)`` with the vertices ``V = R \cup \Phi`` where ``R = \{R_1, ..., R_n\}`` are the parameterized random variables and ``\Phi`` are the Parameterized Factors. The edges ``E`` are thus ``E \subseteq R \times \Phi``
- Given Logvars ``L_1,\dots, L_n`` a Parameterized Random Variable ``A(L_1,\dots, L_n)`` represents a **set of random variables**. Its range is denoted by ``\mathcal{R(A)}``
- A Parfactor for PRVs ``\mathcal{A}=A_1,\dots, A_n`` is a mapping 
```math
\phi: \times_{i=1}^{n} \mathcal{R}(A_i) \to \mathbb{R}_{>0}
```
- Counting Random Variable (CRV): ``\#_{X}[A_{|C}]`` for PRV `A` if the arguments are **commutative** use histograms
    - it is counted only over one logical variable ````
    - Histogram `h=\{(v_i, n_i)\}_{i=1}^{m}` with `m = |ran(A)|` the number of buckets given by `v_i \in ran(A)`. `n_i` is then the number of instances in the bucket `v_i`. The shorthand is just `[n_1, \dots, n_m]`
- The joint potential and probabilities can be computed given ``ground(G)`` which is a Factor Graph. (See there)
- A constraint is a tuple ``(\mathcal{X},C_{\mathcal{X}})`` where ``\mathcal{X}`` is a sequence of logvars and ``C_{\mathcal{X}}`` are the values that ``\mathcal{X_i}`` is allowed to take

## Grounding
- Grounding of Parfactor: Given a Parfactor `g` the `gr(g)` obtains a set of factors ``\{f_i\}_{i=1}^m`` that represents `g``
```math
gr(\phi(\mathcal{A})_{(\mathcal{X}, C_{\mathcal{X}})}) = \cup_{\theta_x \in \mathbf{\theta}} \phi(\mathcal{A}\phi_x)
```
- Given a list of possible substitutions defined as following: (that means `X` is replaced by `x` for all valid values given the constraint `C_x`)
```math
\mathbf{\theta} = \cup_{x \in C_{\mathcal{X}}} \{ \cup_{x \in x} \{X \to x\} \}
```
- Grounding of a parfactor model: `gr(G) = \cup_{g \in G} gr(g)`

# API Overview
## Parameterized Factor Graph
- grounding (not implemented for Counting RV, real constraints (this is backed by assertions in the function))

| Function | Short description | Return | MISC |
|:---------|:------------------|:-------|:-----|
|[`ParfactorGraph()`](@ref)| Create an empty ParfactorGraph |[`ParfactorGraph`](@ref)||
|[`numnodes(pfg)`](@ref numnodes(pfg::ParfactorGraph))| |`Int`||
|[`ground(pfg)`](@ref numnodes(pfg::ParfactorGraph))| |`Int`||
|**Edges**||||
|[`edges(pfg, prv)`](@ref edges(pfg::ParfactorGraph, prv::PRV))| Connected Parfactors for PRV `prv` |`Set{`+[Parfactor](@ref hACP.Parfactor)+`}`||
|[`edges(pfg, pf)`](@ref edges(pfg::ParfactorGraph, f::Parfactor))| Connected PRVs for Parfactor `pf` |`Set{`+[PRV](@ref)+`}`||
|[`add_edge!(pfg, prv, pf)`](@ref add_edge!(pfg::ParfactorGraph, prv::PRV, f::Parfactor)), [`add_edge!(pfg, pf, prv)`](@ref add_edge!(pfg::ParfactorGraph, f::Parfactor, prv::PRV))| Add an Edge between [`Parfacor`](@ref hACP.Parfactor) `pf` and [`PRV`](@ref) `prv`|`Bool`||
|[`has_edge(pfg, pf, prv)`](@ref has_edge(pfg::ParfactorGraph, f::Parfactor, prv::PRV)), [`has_edge(pfg, prv, pf)`](@ref has_edge(pfg::ParfactorGraph, prv::PRV, f::Parfactor))| Edge between [`Parfactor`](@ref) `pf` and [`PRV`](@ref) `prv`|`Bool`||
|[`rem_edge!(pfg, prv, pf)`](@ref rem_edge!(pfg::ParfactorGraph, prv::PRV, f::Parfactor)), [`rem_edge!(pfg, pf, prv)`](@ref rem_edge!(pfg::ParfactorGraph, f::Parfactor, prv::PRV))| Remove an Edge between [`Factor`](@ref) `f` and [`RandVar`](@ref) `rv`|`Bool`||
|**Parameterized Random Variables**||||
|[`prvs(pfg)`](@ref prvs(pfg::ParfactorGraph))| |`Base.ValueIterator`||
|[`numprvs(pfg)`](@ref numprvs(pfg::ParfactorGraph))| |`Int`||
|[`add_prv!(pfg, prv)`](@ref add_prv!(pfg::ParfactorGraph, prv::PRV))| |`Bool`||
|[`has_prv(pfg, prv)`](@ref has_prv(pfg::ParfactorGraph, prv::PRV))| |`Bool`||
|[`get_prv(pfg, name)`](@ref get_prv(pfg::ParfactorGraph, name::AbstractString))| |[`PRV`](@ref)||
|[`rem_prv!(pfg, name)`](@ref rem_prv!(pfg::ParfactorGraph, name::AbstractString))| |`Bool`||
|**Parameterized Factors**||||
|[`parfactors(pfg)`](@ref parfactors(pfg::ParfactorGraph))| |`Base.ValueIterator`||
|[`numparfactors(pfg)`](@ref numparfactors(pfg::ParfactorGraph))| |`Int`||
|[`add_parfactor!(pfg, f)`](@ref add_parfactor!(pfg::ParfactorGraph, f::Parfactor))| |`Bool`||
|[`has_parfactor(pfg, f)`](@ref has_parfactor(pfg::ParfactorGraph, f::Parfactor))| |`Bool`||
|[`get_parfactor(pfg, name)`](@ref get_parfactor(pfg::ParfactorGraph, name::AbstractString))| |[`Parfactor`](@ref hACP.Parfactor)||
|[`rem_parfactor!(pfg, name)`](@ref rem_parfactor!(pfg::ParfactorGraph, name::AbstractString))| |`Bool`||

## Constraint
| Function | Short description | Return | MISC |
|:---------|:------------------|:-------|:-----|
|[`RConstraint(name)`](@ref RConstraint(name))| Create a Constraint with a set of valid assignments to the logvar |`RConstraint`||
|[`TopConstraint`](@ref TopConstraint())| Create a Constraint with no further restrictions  |`TopConstraint`||
|[`logvars(c)`](@ref logvars(c))| LogVars for Constraint `c` |`Vector{LogVar}`||
|[`add_lvs!(c, lvs)`](@ref add_lvs!(c::Constraint, lvs::Vector{LogVar}))| Add a Vector of LogVars `lvs` to a constraint `c`   |`Nothing`||
|[`add_assignment!(c, assignment::Tuple)`](@ref add_assignment!(c::Constraint, assignment::Tuple))| Add a valid assignment as a Tuple of values of the LogVars to a constraint `c`   |`Nothing`||

## Parfactor
| Function | Short description | Return | MISC |
|:---------|:------------------|:-------|:-----|
|[`Parfactor(name, prvs::Vector{PRV}, ps::Array)`](@ref Parfactor(name::AbstractString, prvs::Vector{PRV}, ps::Array))| Create a Parameterized Factor with potentials (`AbstractFloat`) for configurations given the parameterized random variables |`Parfactor`||
|[`name(pf)`](@ref name(f::Parfactor))| |`AbstractString`||
|[`prvs(pf)`](@ref prvs(f::Parfactor))| |`Vector{PRV}`||
|[`logvars(pf)`](@ref logvars(f::Parfactor))| |`Set{`[`LogVar`](@ref LogVar)`}`||
|[`potentials(pf)`](@ref potentials(f::Parfactor))| |`Vector{Tuple{Vector, AbstractFloat}}`||
|[`potentials_ordered(pf)`](@ref potentials_ordered(f::Parfactor))| potentials of `pf` in order of descending variable assignments |`Vector{Tuple{Vector, AbstractFloat}}`||
|[`potential(pf, conf)`](@ref potentials_ordered(f::Parfactor))| potential of the parfactor `pf` for the variable assignment `conf` |`AbstractFloat`||
|[`potential(pf, conf)`](@ref potentials_ordered(f::Parfactor))| potential of the parfactor `pf` for the variable assignment `conf` |`AbstractFloat`||
|[`set_potentials!(pf, ps)`](@ref hACP.set_potentials!(f::Parfactor, ps::Array))| set the potentials of `f` to `ps` (`Vector{Tuple{Vector, AbstractFloat}}`) |`Nothing`||
|[`constraint(pf)`](@ref constraint(f::Parfactor))| |[`Constraint`](@ref Constraint)||
|[`set_constraint!(pf, c)`](@ref hACP.set_constraint!(f::Parfactor, c::Constraint))| |`Nothing`||

## Parameterized Random Variables
| Function | Short description | Return | MISC |
|:---------|:------------------|:-------|:-----|
|[`PRV(name)`](@ref PRV(name::AbstractString))| Create a PRV with range `[true, false]` and no logvars |[`PRV`](@ref PRV)||
|[`PRV(name, range)`](@ref PRV(name::AbstractString, range::Vector))| Create a PRV with a custom range `range` |[`PRV`](@ref PRV)||
|[`PRV(name, range, lvs)`](@ref PRV(name::AbstractString, range::Vector, lvs::Vector))| Create a PRV with a custom range and logical variables |[`PRV`](@ref PRV)||
|[`PRV(name, range, lvs, counted_over, counted_in)`](@ref )| Create a PRV with range `range` and set `counted_over` (`Union{LogVar, Nothing}`) and `counted_in` (`Vector`) |[`PRV`](@ref PRV)||
|[`name(prv)`](@ref name(prv::PRV))| |`AbstractString`||
|[`range(prv)`](@ref hACP.range(prv::PRV))| |`Vector`||
|[`logvars(prv)`](@ref logvars(prv::PRV))| |`Vector{LogVar}`||
|[`counted_over(prv)`](@ref counted_over(prv::PRV))| |`Union{LogVar, Nothing}`||
|[`counted_in(prv)`](@ref counted_in(prv::PRV))| |`Vector`||
|[`is_crv(prv)`](@ref is_crv(prv::PRV))| Check if `PRV` is a counting random variable |`Bool`||

## LogVar
| Function | Short description | Return | MISC |
|:---------|:------------------|:-------|:-----|
|[`LogVar(name::AbstractString, dom::Vector)`](@ref LogVar(name::AbstractString, dom::Vector))| Create a LogVar with a `name` and a domain `dom` given by a vector of values |`LogVar`||
|[`LogVar(name::AbstractString, d::Int)`](@ref LogVar(name::AbstractString, d::Int))| Create a LogVar with a `name` and a categorical domain of length `d` where the naming schema is given by `lower(name)_i` |`LogVar`||
|[`name(lv)`](@ref name(lv::LogVar))| |`AbstractString`||
|[`domain(lv)`](@ref domain(lv::LogVar))| |`Vector`||
|[`domain_size(lv)`](@ref domain_size(lv::LogVar))| Length of the domain |`Int`||

```@example myexample
using hACP

pfg = ParfactorGraph()
prv = PRV("Salery", ["low", "medium", "high"])
prv2 = PRV("Income", ["low", "medium", "high"])
pf = Parfactor("\\phi_1", [prv, prv2], [(["low", "low"],0.3), (["medium", "medium"],1.4), (["high", "high"],5.3)])
add_prv!(pfg, prv)
add_prv!(pfg, prv2)
add_parfactor!(pfg, pf)
pfg
```