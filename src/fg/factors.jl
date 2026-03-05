export Factor, DiscreteFactor, name, rvs, rvpos, set_potentials!, potentials, potential, get_configuration_index

"""
	Factor

Abstract type for factors.
"""
abstract type Factor end

"""
	DiscreteFactor

Struct for discrete factors.

## Examples
```@example
factor = DiscreteFactor("f", [DiscreteRV("A")], [((false,), 0.5), ((true,), 0.5)])
```
"""
mutable struct DiscreteFactor <: Factor # mutable because of set_potentials!
	name::String
	rvs::Vector{DiscreteRV} # necessary to also determin rvspos
	potentials::SparseDiscretePotentials
	
	function DiscreteFactor(name::String, rvs::Vector{DiscreteRV}, potentials::Vector{<:Tuple{<:Tuple, Float64}})
		pots = SparseDiscretePotentials(potentials, range.(rvs))
		new(name, rvs, pots)
	end
end

"""
	name(f::Factor)::String

Return the name of the factor `f`.
"""
function name(f::Factor)::String
	return f.name
end

"""
	has_rv(f::Factor, rv_name::String)

Returns true if the Random Variable is connected to the factor
"""
function has_rv(f::Factor, rv_name::String)
	for rv in f.rvs
		if name(rv) == rv_name
			return true
		end
	end
	return false
end

"""
	rvs(f::DiscreteFactor)::Vector{DiscreteRV}

Return an iterator over the random variables participating in the given factor `f`.
"""
function rvs(f::DiscreteFactor)::Base.Generator{Vector{DiscreteRV}, typeof(identity)}
	return (rv for rv in f.rvs)
end

"""
	rvpos(f::DiscreteFactor, rv::DiscreteRV)::Int

Return the position of random variable `rv` in factor `f`.
"""
function rvpos(f::DiscreteFactor, rv_name::String)::Union{Int, Nothing}
	return findfirst(x -> name(x) == rv_name, rvs(f))
end

"""
	set_potentials!(f::DiscreteFactor, sdp::SparseDiscretePotentials)

Set the potentials of the factor `f` to `sdp`
"""
function set_potentials!(f::DiscreteFactor, sdp::SparseDiscretePotentials)
	# TODO: further checks that they are fitting (? maybe not)

	f.potentials = sdp
end


"""
	potentials(f::DiscreteFactor)::SparseDiscretePotentials

Return the potentials of the given factor `f`.
"""
function potentials(f::DiscreteFactor)::DiscretePotentials
	return f.potentials
end

"""
	potential(f::Factor, conf::Vector)::AbstractFloat

Return the potential of the factor `f` with the evidence (configuration)
`conf`.

## Examples
```@example
f = DiscreteFactor("f", [DiscreteRV("A")], [((false,), 0.2), ((true,), 0.8)])
pot = potential(f, (true,))
```
"""
function potential(f::Factor, conf::Tuple)::Union{Nothing, AbstractFloat}
	# get configuration in the order accoring to the potential
	return get(f.potentials, join(conf, ","), NaN)
end

"""
	get_configuration_index(f::Factor, dict::Dict{String,Any})::ConfigurationIndex

get the indices of configuration for a dict containing a mapping of a rv name to a value
"""
function get_configuration_index(f::Factor, dict::Dict{String, Any})::ConfigurationIndex
	@assert Set(name.(rvs(f))) == Set(keys(dict)) "the given dict is not compatible to the rvs connected to the factor"
	tuple_with_values = Tuple(dict[name(rv)] for rv in rvs(f))
	return configuration_index(range.(rvs(f)), tuple_with_values)
end

"""
	print_potentials(f::Factor, io::IO = stdout)

Print the potentials of a factor `f` on the given output stream `io`.
"""
function print_potentials(f::Factor, io::IO = stdout)
	if isempty(f.potentials)
		println(io, "Potentials for factor $(name(f)) are missing.")
		return
	end

	pad_size = 12
	h = string("| ", join(map(x -> lpad(name(x), pad_size), rvs(f)), " | "))
	h = string(h, " | ", lpad(name(f), pad_size), " |")
	println(io, h)
	println(io, string("|", repeat("-", length(h) - 2), "|"))
	for c in sort(collect(keys(f.potentials)), rev=true)
		p = f.potentials[c]
		print(io, string("| ", join(map(x -> lpad(x, pad_size), split(c, ",")), " | ")))
		print(io, string(" | ",lpad(p, pad_size), " |", "\n"))
	end
	print(io, "\n")
end

"""
	Base.deepcopy(f::Factor)::Factor

Create a deep copy of `f`.
"""
function Base.deepcopy(f::Factor)::Factor
	return DiscreteFactor(name(f), deepcopy(rvs(f)), deepcopy(potentials(f)))
end

"""
	Base.:(==)(f1::Factor, f2::Factor)::Bool

Check whether two factors `f1` and `f2` are identical.
"""
function Base.:(==)(f1::Factor, f2::Factor)::Bool
	return f1.name == f2.name && Set(f1.rvs) == Set(f2.rvs) &&
		f1.potentials == f2.potentials
end
function Base.hash(f::Factor, h::UInt)::UInt
    return hash(f.name, hash(Set(f.rvs), hash(f.potentials, h)))
end

"""
	Base.show(io::IO, f::Factor)

Show the factor `f` in the given output stream `io`.
"""
function Base.show(io::IO, f::Factor)
	print(io, name(f))
end