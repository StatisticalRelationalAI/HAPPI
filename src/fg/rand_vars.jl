import Base: range

export DiscreteRV, name, range

# mutable struct because evidence can change
"""
	DiscreteRV

Struct that represents a discrete random variable
"""
mutable struct DiscreteRV <: RandomVariable{CountableFinite}
	name::String
	range::FiniteRange # needs to be changed if encoding change is necessary 

	"""
		DiscreteRV(n::String, r::FiniteRange)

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


# Base functions
function Base.deepcopy(rv::DiscreteRV)::DiscreteRV
	return DiscreteRV(name(rv), deepcopy(range(rv)))
end
function Base.:(==)(rv1::DiscreteRV, rv2::DiscreteRV)::Bool
	return rv1.name == rv2.name && rv1.range == rv2.range
end
function Base.hash(rv::DiscreteRV, h::UInt)::UInt
    return hash(rv.name, hash(rv.range, h))
end