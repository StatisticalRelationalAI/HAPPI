import Base: range

export RandVar, DiscreteRV, name, range

"""
	RandVar

Abstract type for random variables.
"""
abstract type RandVar end

# mutable struct because evidence can change
"""
	DiscreteRV

Struct that represents a discrete random variable
"""
mutable struct DiscreteRV <: RandVar
	name::String
	range::FiniteRange # needs to be changed if encoding change is necessary 

	"""
		DiscreteRV(n::String, r::FiniteRange, ev::Any)

	If evidence is invalid no evidence will be set

	# Example
	```@example
	rv3 = DiscreteRV("C", FiniteRange(["low", "medium", "high"]), "high")
	```
	"""
	function DiscreteRV(n::String, r::FiniteRange)
		return new(n, r)
	end
end

"""
	DiscreteRV(n::AbstractString, r::FiniteRange)::DiscreteRV

Create a Discrete RV with the given range

# Examples
```@example
rv = DiscreteRV("B", FiniteRange(["low", "medium", "high"]))
```
"""
function DiscreteRV(n::AbstractString, r::FiniteRange)::DiscreteRV
	return DiscreteRV(n, r)
end

"""
	DiscreteRV(n::AbstractString)::DiscreteRV

Create a Discrete RV with boolean range

# Examples
```@example
rv = DiscreteRV("C")
```
"""
function DiscreteRV(n::AbstractString)::DiscreteRV
	return DiscreteRV(n, FiniteRange([true, false]))
end


"""
	name(rv::RandVar)::String

Return the name of the random variable `rv`.
"""
function name(rv::RandVar)::String
	return rv.name
end

"""
	range(rv::RandVar)::FiniteRange

Return the range of the random variable `rv`.
"""
function range(rv::DiscreteRV)::FiniteRange
	return rv.range
end

# Base functions
function Base.deepcopy(rv::DiscreteRV)::DiscreteRV
	return DiscreteRV(name(rv), deepcopy(range(rv)))
end
function Base.:(==)(rv1::RandVar, rv2::RandVar)::Bool
	return rv1.name == rv2.name && rv1.range == rv2.range
end
function Base.hash(rv::RandVar, h::UInt)::UInt
    return hash(rv.name, hash(rv.range, h))
end
function Base.show(io::IO, rv::RandVar)
	print(io, name(rv))
end