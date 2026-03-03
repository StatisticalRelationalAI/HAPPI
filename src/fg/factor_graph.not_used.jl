"""
	unknown_factors(fg::FactorGraph)::Vector{Factor}

Return all unknown (missing) factors in `fg`. (no potentials given)
"""
function unknown_factors(fg::FactorGraph)::Vector{Factor}
	return [f for f in factors(fg) if is_unknown(f)]
end

"""
	is_valid(fg::FactorGraph)::Bool

Check whether the factor graph `fg` is valid.
"""
function is_valid(fg::FactorGraph)::Bool
	for f in factors(fg)
		is_valid(f) || return false
		length(edges(fg, f)) == length(rvs(f)) || return false
		all(x -> has_edge(fg, f, x), rvs(f)) || return false
	end
	return true
end

"""
	reachable(fg::FactorGraph, from::RandVar, to::RandVar)::Bool

Check whether a random variable `to` is reachable from a random variable
`from` in a factor graph `fg`.
"""
function reachable(fg::FactorGraph, from::RandVar, to::RandVar)::Bool
	from == to && return true

	visited = Set{Union{RandVar, Factor}}()
	queue::Vector{Union{RandVar, Factor}} = [from]
	while !isempty(queue)
		node = pop!(queue)
		push!(visited, node)

		for nbr in edges(fg, node)
			isa(nbr, RandVar) && nbr == to && return true
			!(nbr in visited) && push!(queue, nbr)
		end
	end
	return false
end

"""
	is_connected(fg::FactorGraph)::Bool

Check whether the factor graph `fg` is connected (i.e., every random
variable is connected via a path to any other random variable).
"""
function is_connected(fg::FactorGraph)::Bool
	# TODO: Use a cache for efficiency
	for a in rvs(fg), b in rvs(fg)
		reachable(fg, a, b) || return false
	end
	return true
end

######### FACTOR.jl

"""
	is_unknown(f::Factor)::Bool

Check whether the factor `f` is unknown.

## Examples
```jldoctest
julia> f = DiscreteFactor("f", [DiscreteRV("A")], [([false], 0.2), ([true], 0.8)])
f
julia> is_unknown(f)
false
julia> f2 = DiscreteFactor("f2", [DiscreteRV("A")], [])
f2
julia> is_unknown(f2)
true
```
"""
function is_unknown(f::Factor)::Bool
	return isempty(potentials(f))
end

"""
	is_valid(f::Factor)::Bool

Check whether the factor `f` is valid (i.e., all potentials are specified).

## Examples
```jldoctest
julia> f = DiscreteFactor("f", [DiscreteRV("A")], [([false], 0.2), ([true], 0.8)])
f
julia> is_valid(f)
true
julia> f2 = DiscreteFactor("f2", [DiscreteRV("A")], [])
f2
julia> is_valid(f2)
false
```
"""
function is_valid(f::Factor)::Bool
	for c in collect(Base.Iterators.product(map(x -> range(x), f.rvs)...))
		isnan(potential(f, [i for i in c])) && return false
	end
	return true
end