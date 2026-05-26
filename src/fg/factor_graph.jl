export FactorGraph, rvs, numrvs, has_rv, get_rv, 
factors, numfactors, has_factor, get_factor,  numnodes, connected_factors, connected_rvs, has_edge,
add_rv!, rem_rv!, add_factor!, rem_factor!, add_edge!, rem_edge!,
index_rv, index_factor # deprecated

"""
A Factor Graph.

# Fields
- rvs: Random variables
- factors: Factors in the Graph
- rv_edges: edges
- factor_edge: edges (saved double for faster access)
"""
struct FactorGraph
	rvs::Dict{String, DiscreteRV}
	factors::Dict{String, Factor}
	factor_edges::Dict{String, Set{String}} # mutable struct -> not as key or element because hash may change
	rv_edges::Dict{String, Set{String}}
	FactorGraph() = new(Dict(), Dict(), Dict(), Dict())
end

# internal function
function find_index(matching_func, iterator)::Union{Nothing, Int}
    for (index, value) in enumerate(iterator)
        if matching_func(value)
            return index
        end
    end
    return nothing # Return nothing if not found
end

# vvv Deprecated vvv
# if a rv / factor is added its index SHOULD be the index of the last rv / factor + 1
"""
	index_rv(fg::FactorGraph, rv_name::String)::Union{Nothing, Int}

return the index of the Random Variable given the `rv_name`.
"""
function index_rv(fg::FactorGraph, rv_name::String)::Union{Nothing, Int}
	return find_index(x -> name(x) == rv_name, rvs(fg))
end

"""
	index_factor(fg::FactorGraph, factor_name::String)::Union{Nothing, Int}

return the index of the Factor given the `factor_name`.
"""
function index_factor(fg::FactorGraph, factor_name::String)::Union{Nothing, Int}
	return find_index(x -> name(x) == factor_name, factors(fg))
end
# ^^^ Deprecated ^^^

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
	has_rv(fg::FactorGraph, name::AbstractString)::Bool

Check whether the factor graph `fg` contains a random variable with name
`name`.
"""
function has_rv(fg::FactorGraph, name::AbstractString)::Bool
	return haskey(fg.rvs, name)
end

"""
	get_rv(fg::FactorGraph, name::AbstractString)::DiscreteRV

Return the random variable with name `name` in `fg`.
"""
function get_rv(fg::FactorGraph, name::AbstractString)::Union{DiscreteRV, Nothing}
	return get(fg.rvs, name, nothing)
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
	numnodes(fg::FactorGraph)::Int

Return the number of nodes (random variables and factors)
in the factor graph `fg`.
"""
function numnodes(fg::FactorGraph)::Int
	return numrvs(fg) + numfactors(fg)
end

"""
	connected_factors(fg::FactorGraph, rv::DiscreteRV)::Set{Factor}

Return all factors in the given factor graph `fg` that are connected
to the random variable `rv` via an edge.
"""
function connected_factors(fg::FactorGraph, rv::DiscreteRV)::Set{Factor}
	factor_names = get(fg.rv_edges, name(rv), Set())
	factors = [get_factor(fg, factor_name) for factor_name in factor_names]
	return Set(factors)
end

"""
	connected_rvs(fg::FactorGraph, f::Factor)::Set{DiscreteRV}

Return all random variables in the given factor graph `fg` that are
connected to the factor `f` via an edge.
"""
function connected_rvs(fg::FactorGraph, f::Factor)::Set{DiscreteRV}
	rvs_strings = get(fg.factor_edges, name(f), Set())
	rvs = [get_rv(fg, rvs_name) for rvs_name in rvs_strings]
	return Set(rvs)
end

"""
	edges(fg::FactorGraph, node::Union{Factor, DiscreteRV})::Set{Uniom{DiscreteRV, Factor}}

Return all nodes connected to the node `node` in the given factor graph `fg` that are
connected via an edge.
"""
function edges(fg::FactorGraph, node::Union{Factor, DiscreteRV})::Set{Union{DiscreteRV, Factor}}
	if isa(node, DiscreteRV)
		return connected_factors(fg, node)
	else
		return connected_rvs(fg, node)
	end
end

"""
	has_edge(fg::FactorGraph, rv::DiscreteRV, f::Factor)::Bool

Check whether the factor graph `fg` contains an edge between the random
variable `rv` and the factor `f`.
"""
function has_edge(fg::FactorGraph, rv::DiscreteRV, f::Factor)::Bool
	b1 = haskey(fg.rv_edges, name(rv)) && name(f) in fg.rv_edges[name(rv)]
	b2 = haskey(fg.factor_edges, name(f)) && name(rv) in fg.factor_edges[name(f)]
	return b1 && b2
end

"""
	has_edge(fg::FactorGraph, f::Factor, rv::DiscreteRV)::Bool

Check whether the factor graph `fg` contains an edge between the random
variable `rv` and the factor `f`.
"""
function has_edge(fg::FactorGraph, f::Factor, rv::DiscreteRV)::Bool
	return has_edge(fg, rv, f)
end

### Functions that change the Graph ###

"""
	add_rv!(fg::FactorGraph, rv::DiscreteRV)::Bool

Add the random variable `rv` to the factor graph `fg`.
Return `true` on success, else `false`.
Can change the FiniteRange of rv
"""
function add_rv!(fg::FactorGraph, rv::DiscreteRV)::Bool
	has_rv(fg, name(rv)) && return false

	# ensure that the indices are encoded like equal ranges already in the factor graph
	for old_rv in rvs(fg)
		if old_rv.range == rv.range # checks set equality
			rv.range = old_rv.range # so that the indices are equal in the encoding
		end
	end

	fg.rvs[name(rv)] = rv
	fg.rv_edges[name(rv)] = Set()
	return true
end

# restriction on deletion because potentials in factor have to be updated if a rv is removed
"""
	rem_rv!(fg::FactorGraph, rv_name::String)::Bool

Remove the random variable with name `rv_name` from the factor graph `fg`.
Only possible if RV is not connected to any Factor.
Return `true` on success, else `false`.
"""
function rem_rv!(fg::FactorGraph, rv_name::String)::Bool
	rv = get_rv(fg, rv_name)
	isnothing(rv) && return false # when rv is not given dont return
	@assert haskey(fg.rv_edges, rv_name) # if it is given there should be an entry in the rv_edges dict
	!isempty(fg.rv_edges[rv_name]) && return false

	# check factors and factor_edges that are potentially connected to rvs
	for (k, v) in fg.factor_edges
		(v in fg.factor_edges[k]) && return false
	end

	# check that the factors itself have no "references" on the rv
	for fac in factors(fg)
		any(x -> name(x) == rv_name, rvs(fac)) && return false 
	end

	# remove from rvs dict, rvs_edges and from factor
	delete!(fg.rvs, rv_name)
	delete!(fg.rv_edges, rv_name)

	return true
end

"""
	add_factor!(fg::FactorGraph, f::Factor)::Bool

Add the factor `f` to the factor graph `fg`.
Return `true` on success, else `false` if factor name exists already
"""
function add_factor!(fg::FactorGraph, f::Factor)::Bool
	# factor with name should not exist
	has_factor(fg, name(f)) && return false

	# rv have to exist in the factor graph
	for rv in rvs(f)
		if !has_rv(fg, name(rv))
			# TODO: add RV to FactorGraph
			return false
		end
	end

	# add factor and its edges
	fg.factors[name(f)] = f
	fg.factor_edges[name(f)] = Set(name.(rvs(f)))
	for rv in rvs(f)
		push!(fg.rv_edges[name(rv)], name(f))
	end
	
	return true
end

"""
	rem_factor!(fg::FactorGraph, factor_name::AbstractString)::Bool

Remove the factor with name `name` from the factor graph `fg` and the edges.
Return `true` on success, else `false`.
"""
function rem_factor!(fg::FactorGraph, factor_name::AbstractString)::Bool
	factor = get_factor(fg, factor_name)
	isnothing(factor) && return false
	delete!(fg.factors, factor_name)

	# remove from factor_edges
	delete!(fg.factor_edges, factor_name)

	# remove from rv_edges
	for key in keys(fg.rv_edges)
		delete!(fg.rv_edges[key], factor_name)
	end

	return true
end

# TODO: factor contains vector of rvs

"""
	remove_disconnected_nodes!(fg::FactorGraph)

Given the information in the FactorGraph, remove nodes that have no edge anymore
(The factors representation is not updated)
"""
function remove_disconnected_nodes!(fg::FactorGraph)
	# remove disconnected random variables
	for rv in rvs(fg)
		if haskey(fg.rv_edges, name(rv)) && isempty(fg.rv_edges[name(rv)])
			# the entries in the values of fg.factor_edges should be symetrical!
			@assert rem_rv!(fg, name(rv))
		end
	end

	# remove disconnected factors
	# not necesary because factors in the graph should always have a rv
	"""
	for fac in factors(fg)
		if !haskey(fg.factor_edges, name(fac))
			# the entries in the values of fg.rv_edges should be symetrical!
			@assert rem_factor!(fg, name(fac))
		end
	end
	"""
end

"""
	add_edge!(fg::FactorGraph, rv::DiscreteRV, factor_name::String)::Bool

Add an edge between the random variable given by `rv_name` and the factor given by `factor_name` to the
factor graph `fg`. 
DOES NOT UPDATE THE POTENTIALS AND RV-LIST OF THE FACTOR !
Return `true` on success, else `false`.
"""
function add_edge!(fg::FactorGraph, rv::DiscreteRV, factor::Factor)::Bool
	# check if factor exists in fg
	!has_factor(fg, name(factor)) && return false
	!has_rv(fg, name(rv)) && return false

	# check if edge exists already
	has_edge(fg, rv, factor) && return false

	push!(fg.rv_edges[name(rv)], name(factor))
	push!(fg.factor_edges[name(factor)], name(rv))
	return true

	# Potentials are not updated here!
end

"""
	add_edge!(fg::FactorGraph, factor::Factor, rv::DiscreteRV)::Bool

Add an edge between the random variable given by `rv_name` and the factor given by `factor_name` to the
factor graph `fg`. 
DOES NOT UPDATE THE POTENTIALS AND RV-LIST OF THE FACTOR !
Return `true` on success, else `false`.
"""
function add_edge!(fg::FactorGraph, f::Factor, rv::DiscreteRV)::Bool
	return add_edge!(fg, rv, f)
end

"""
	rem_edge!(fg::FactorGraph, rv::DiscreteRV, f::Factor)::Bool

Remove the edge between the random variable `rv` and the factor `f` from
the factor graph `fg`.
Return `true` on success, else `false`.
IMPORTANT: DOES NOT CHANGE THE REFERENCES IN FACTOR! USE `update_rvs_and_potentials!` for that
"""
function rem_edge!(fg::FactorGraph, rv::DiscreteRV, f::Factor)::Bool
	!has_edge(fg, rv, f) && return false

	# remove from fg
	delete!(fg.factor_edges[name(f)], name(rv))
	# if no values still the empty set should persist
	delete!(fg.rv_edges[name(rv)], name(f))
	return true
end

"""
	rem_edge!(fg::FactorGraph, f::Factor, rv::DiscreteRV)::Bool

Remove the edge between the random variable `rv` and the factor `f` from
the factor graph `fg`.
Return `true` on success, else `false`.
IMPORTANT: DOES NOT CHANGE THE REFERENCES IN FACTOR! USE `update_rvs_and_potentials!` for that
"""
function rem_edge!(fg::FactorGraph, f::Factor, rv::DiscreteRV)::Bool
	return rem_edge!(fg, rv, f)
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