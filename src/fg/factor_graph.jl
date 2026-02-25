export FactorGraph, rvs, numrvs, add_rv!, has_rv, get_rv, rem_rv!, factors, numfactors, add_factor!, has_factor, get_factor, rem_factor!, numnodes, connected_factors, connected_rvs, add_edge!, has_edge, rem_edge!

"""
A Factor Graph.

# Fields
- rvs: Random variables
- factors: Factors in the Graph
- rv_edges: edges
- factor_edge: edges (saved double for faster access)
"""
struct FactorGraph
	rvs::Dict{AbstractString, RandVar}
	factors::Dict{AbstractString, Factor}
	factor_edges::Dict{String, Set{String}} # mutable struct -> not as key or element because hash may change
	rv_edges::Dict{String, Set{String}}
	FactorGraph() = new(Dict(), Dict(), Dict(), Dict())
end

function index_rv(fg::FactorGraph, name::String)::Union{Nothing, Int}
	return findfirst(x -> x.name == name, collect(rvs(fg)))
end

function index_factor(fg::FactorGraph, name::String)::Union{Nothing, Int}
	return findfirst(x -> x.name == name, collect(factors(fg)))
end

"""
	rvs(fg::FactorGraph)::Base.ValueIterator

Return all random variables in the given factor graph `fg`.
"""
function rvs(fg::FactorGraph)::Base.ValueIterator
	return values(fg.rvs)
end

"""
	numrvs(fg::FactorGraph)::Int

Return the number of random variables in the factor graph `fg`.
"""
function numrvs(fg::FactorGraph)::Int
	return length(keys(fg.rvs))
end

"""
	add_rv!(fg::FactorGraph, rv::RandVar)::Bool

Add the random variable `rv` to the factor graph `fg`.
Return `true` on success, else `false`.
"""
function add_rv!(fg::FactorGraph, rv::RandVar)::Bool
	has_rv(fg, name(rv)) && return false
	fg.rvs[name(rv)] = rv
	fg.rv_edges[name(rv)] = Set()
	return true
end

"""
	has_rv(fg::FactorGraph, name::AbstractString)::Bool

Check whether the factor graph `fg` contains a random variable with name
`name`.
"""
function has_rv(fg::FactorGraph, name::AbstractString)::Bool
	return haskey(fg.rvs, name)
end

"""
	get_rv(fg::FactorGraph, name::AbstractString)::RandVar

Return the random variable with name `name` in `fg`.
"""
function get_rv(fg::FactorGraph, name::AbstractString)::Union{RandVar, Nothing}
	return get(fg.rvs, name, nothing)
end

"""
	rem_rv!(fg::FactorGraph, name::AbstractString)::Bool

Remove the random variable with name `name` from the factor graph `fg`.
Return `true` on success, else `false`.
"""
function rem_rv!(fg::FactorGraph, name::AbstractString)::Bool
	!has_rv(fg, name) && return false # name(rv) -> name
	delete!(fg.rvs, name)

	# remove from rvs_edges
	delete!(fg.rv_edges, name)
	return true
end

"""
	factors(fg::FactorGraph)::Base.ValueIterator

Return all factors in the given factor graph `fg`.
"""
function factors(fg::FactorGraph)::Base.ValueIterator
	return values(fg.factors)
end

"""
	numfactors(fg::FactorGraph)::Int

Return the number of factors in the factor graph `fg`.
"""
function numfactors(fg::FactorGraph)::Int
	return length(keys(fg.factors))
end

"""
	add_factor!(fg::FactorGraph, f::Factor)::Bool

Add the factor `f` to the factor graph `fg`.
Return `true` on success, else `false`.
"""
function add_factor!(fg::FactorGraph, f::Factor)::Bool
	has_factor(fg, name(f)) && return false
	fg.factors[name(f)] = f
	fg.factor_edges[name(f)] = Set(name.(rvs(f)))
	return true
end

"""
	has_factor(fg::FactorGraph, name::AbstractString)::Bool

Check whether the factor graph `fg` contains the factor with name `name`.
"""
function has_factor(fg::FactorGraph, name::AbstractString)::Bool
	return haskey(fg.factors, name)
end

"""
	get_factor(fg::FactorGraph, name::AbstractString)::Factor

Return the factor with name `name` in `fg`.
"""
function get_factor(fg::FactorGraph, name::AbstractString)::Union{Nothing, Factor}
	return get(fg.factors, name, nothing)
end

"""
	rem_factor!(fg::FactorGraph, name::AbstractString)::Bool

Remove the factor with name `name` from the factor graph `fg`.
Return `true` on success, else `false`.
"""
function rem_factor!(fg::FactorGraph, name::AbstractString)::Bool
	!has_factor(fg, name(f)) && return false
	delete!(fg.factors, name)

	# remove from factor_edges
	delete!(fg.factor_edges, name)
	return true
end

"""
	numnodes(fg::FactorGraph)::Int

Return the number of nodes (random variables and factors)
in the factor graph `fg`.
"""
function numnodes(fg::FactorGraph)::Int
	return numrvs(fg) + numfactors(fg)
end

"""
	connected_factors(fg::FactorGraph, rv::RandVar)::Set{Factor}

Return all factors in the given factor graph `fg` that are connected
to the random variable `rv` via an edge.
"""
function connected_factors(fg::FactorGraph, rv::RandVar)::Set{Factor}
	factor_names = get(fg.rv_edges, name(rv), Set())
	factors = [get_factor(fg, factor_name) for factor_name in factor_names]
	return Set(factors)
end

"""
	connected_rvs(fg::FactorGraph, f::Factor)::Set{RandVar}

Return all random variables in the given factor graph `fg` that are
connected to the factor `f` via an edge.
"""
function connected_rvs(fg::FactorGraph, f::Factor)::Set{RandVar}
	rvs_strings = get(fg.factor_edges, name(f), Set())
	rvs = [get_rv(fg, rvs_name) for rvs_name in rvs_strings]
	return Set(rvs)
end

"""
	edges(fg::FactorGraph, node::Union{Factor, RandVar})::Set{Uniom{RandVar, Factor}}

Return all nodes connected to the node `node` in the given factor graph `fg` that are
connected via an edge.
"""
function edges(fg::FactorGraph, node::Union{Factor, RandVar})::Set{Union{RandVar, Factor}}
	if isa(node, RandVar)
		return connected_factors(fg, node)
	else
		return connected_rvs(fg, node)
	end
end

"""
	add_edge!(fg::FactorGraph, rv::RandVar, f::Factor)::Bool

Add an edge between the random variable `rv` and the factor `f` to the
factor graph `fg`.
Return `true` on success, else `false`.
"""
function add_edge!(fg::FactorGraph, rv::RandVar, f::Factor)::Bool
	@assert has_factor(fg, name(f)) "factor $(name(f)) is not known in the factor graph"
	@assert has_rv(fg, name(rv)) "rv $(name(rv)) is not known in the factor graph"

	has_edge(fg, rv, f) && return false
	push!(fg.rv_edges[name(rv)], name(f))
	push!(fg.factor_edges[name(f)], name(rv))
	return true
end

"""
	add_edge!(fg::FactorGraph, f::Factor, rv::RandVar)::Bool

Add an edge between the random variable `rv` and the factor `f` to the
factor graph `fg`.
Return `true` on success, else `false`.
"""
function add_edge!(fg::FactorGraph, f::Factor, rv::RandVar)::Bool
	return add_edge!(fg, rv, f)
end

"""
	has_edge(fg::FactorGraph, rv::RandVar, f::Factor)::Bool

Check whether the factor graph `fg` contains an edge between the random
variable `rv` and the factor `f`.
"""
function has_edge(fg::FactorGraph, rv::RandVar, f::Factor)::Bool
	b1 = f in edges(fg, rv)
	b2 = rv in edges(fg, f)
	return b1 && b2
end

"""
	has_edge(fg::FactorGraph, f::Factor, rv::RandVar)::Bool

Check whether the factor graph `fg` contains an edge between the random
variable `rv` and the factor `f`.
"""
function has_edge(fg::FactorGraph, f::Factor, rv::RandVar)::Bool
	return has_edge(fg, rv, f)
end

"""
	rem_edge!(fg::FactorGraph, rv::RandVar, f::Factor)::Bool

Remove the edge between the random variable `rv` and the factor `f` from
the factor graph `fg`.
Return `true` on success, else `false`.
IMPORTANT: remove edge before changing the factor isself!!!
"""
function rem_edge!(fg::FactorGraph, rv::RandVar, f::Factor)::Bool
	!has_edge(fg, rv, f) && return false

	# remove from fg
	delete!(fg.factor_edges[name(f)], name(rv))
	# if no values still the empty set should persist

	delete!(fg.rv_edges[name(rv)], name(f))
	return true
end

"""
	rem_edge!(fg::FactorGraph, f::Factor, rv::RandVar)::Bool

Remove the edge between the random variable `rv` and the factor `f` from
the factor graph `fg`.
Return `true` on success, else `false`.
"""
function rem_edge!(fg::FactorGraph, f::Factor, rv::RandVar)::Bool
	return rem_edge!(fg, rv, f)
end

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

"""
	Base.deepcopy(fg::FactorGraph)::FactorGraph

Create a deep copy of `fg`.
"""
function Base.deepcopy(fg::FactorGraph)::FactorGraph
	fg_cpy = FactorGraph()

	for f in factors(fg)
		f_cpy = deepcopy(f)
		add_factor!(fg_cpy, f_cpy)
		for rv_cpy in rvs(f_cpy)
			if !haskey(fg_cpy.rvs, name(rv_cpy))
				add_rv!(fg_cpy, rv_cpy)
				add_edge!(fg_cpy, rv_cpy, f_cpy)
			else
				f_cpy_rvs = rvs(f_cpy)
				new_rv = fg_cpy.rvs[name(rv_cpy)]
				f_cpy_rvs[findfirst(rv -> rv == rv_cpy, f_cpy_rvs)] = new_rv
				add_edge!(fg_cpy, new_rv, f_cpy)
			end
		end
	end

	# If there are random variables not connected to any factor,
	# they are added now (without edges, as they are unconnected)
	rv_names = map(rv -> name(rv), rvs(fg_cpy))
	for rv in rvs(fg)
		if !(name(rv) in rv_names)
			add_rv!(fg_cpy, deepcopy(rv))
		end
	end

	return fg_cpy
end

"""
	Base.:(==)(fg1::FactorGraph, fg2::FactorGraph)::Bool

Check whether two factor graphs `fg1` and `fg2` are identical.
"""
function Base.:(==)(fg1::FactorGraph, fg2::FactorGraph)::Bool
	fg1.rvs == fg2.rvs || return false
	fg1.factors == fg2.factors || return false

	# keys in dict are the same
	Set(keys(fg1.factor_edges)) == Set(keys(fg2.factor_edges)) || return false
	Set(keys(fg1.rv_edges)) == Set(keys(fg2.rv_edges)) || return false

	# values are the same in factor edges
	for key in keys(fg1.factor_edges)
		if fg1.factor_edges[key] != fg2.factor_edges[key]
			return false
		end
	end

	# values are the same in rvs_edges
	for key in keys(fg1.rv_edges)
		if fg1.rv_edges[key] != fg2.rv_edges[key]
			return false
		end
	end

	return true
end