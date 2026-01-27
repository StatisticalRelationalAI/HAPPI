# Introduction Parameterized Factor Graphs
- **Logical Variable (LogVar)**: variable for an instance from a domain, e.g. "X can be Alice or Bob" domain(X) = {Alice, Bob}
    - domain is a vector of possible values
- **Constraint**: a constraint (set of valid assignments) on the logvars
    - a tuple ``(\mathcal{X},C_{\mathcal{X}})`` where ``\mathcal{X}`` is a sequence of logvars and ``C_{\mathcal{X}}`` are the values that ``\mathcal{X_i}`` is allowed to take
- **Parameterized Random Variable (PRV)**: liftet random variable: combines logvars with random variables (is a SET of RV!!), e.g. "Salery(E), E is a logvar with domain(E)={Alice, Bob}"
Parameterized Factor (ParFactor): lifted factor: , e.g. ``\phi(Salery(e), Gender(e))_{C}``
    - a **factor** maps the value of random variables (its arguments) to a potential
- the whole factor graph represent the joint probability of an assignment of the random variables
    - all factors (with a subset of the assignment regarding to their arguments) multiplied lead to the JOINT POTENTIALS
    - normalized joint potentials (with Z, the partition function) = joint probability distribution
- **Counting Random Variable (CRV)**: when the arguments order does not matter: represent the possible assignment to undistiguishable random variables by a set of histograms. (assignment = the value of occurence of each element in the union of domains)
    - maps histograms to potentials
- **ground(PFG)** corresponding factor graph (not implemented for Counted RV, real constraints (this is backed by assertions in the function))

# API Overview
## Parameterized Factor Graph

| Function | Short description | Return | MISC |
|:---------|:------------------|:-------|:-----|
|[`ParfactorGraph()`](@ref)| Empty ParfactorGraph Graph |[`ParfactorGraph`](@ref)||

## Constraint
| Function | Short description | Return | MISC |
|:---------|:------------------|:-------|:-----|
|[`RConstraint(name)`](@ref RConstraint(name))| Create a Constraint with a set of valid assignments to the logvar |`RConstraint`||
|[`TopConstraint`](@ref TopConstraint())| Create a Constraint with no further restrictions  |`TopConstraint`||
|[`logvars(c)`](@ref logvars(c))| LogVars for Constraint `c` |`Vector{LogVar}`||
|[`add_lvs!(c, lvs)`](@ref add_lvs!(c::Constraint, lvs::Vector{LogVar}))| Add a Vector of LogVars `lvs` to a constraint `c`   |`Nothing`||
|[`add_assignment!(c, assignment::Tuple)`](@ref add_assignment!(c::Constraint, assignment::Tuple))| Add a valid assignment as a Tuple of values of the LogVars to a constraint `c`   |`Nothing`||

## LogVar
| Function | Short description | Return | MISC |
|:---------|:------------------|:-------|:-----|
|[`LogVar(name::AbstractString, dom::Vector)`](@ref LogVar(name::AbstractString, dom::Vector))| Create a LogVar with a `name` and a domain `dom` given by a vector of values |`LogVar`||
|[`LogVar(name::AbstractString, d::Int)`](@ref LogVar(name::AbstractString, d::Int))| Create a LogVar with a `name` and a categorical domain of length `d` where the naming schema is given by `lower(name)_i` |`LogVar`||
|[`name(lv)`](@ref name(lv::LogVar))| |`AbstractString`||
|[`domain(lv)`](@ref domain(lv::LogVar))| |`Vector`||
|[`domain_size(lv)`](@ref domain_size(lv::LogVar))| Length of the domain |`Int`||