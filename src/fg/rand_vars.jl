import Base: range

export RandVar, DiscreteRV, name, range, evidence, set_evidence!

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
	name::AbstractString
	range::FiniteRange
	evidence_index::Int # is the index of the evidence in the range representation. -1 means no evidence given

	"""
		DiscreteRV(n::AbstractString, r::FiniteRange, ev::Any)

	If evidence is invalid no evidence will be set

	# Example
	```@example
	rv3 = DiscreteRV("C", FiniteRange(Set(["low", "medium", "high"])), "high")
	```
	"""
	function DiscreteRV(n::AbstractString, r::FiniteRange, evidence::Any)
		rv = new(n, r, -1) # first initialize with no evidence
		set_evidence!(rv, evidence)
		return rv
	end
end

"""
	DiscreteRV(n::AbstractString, r::FiniteRange)::DiscreteRV

Create a Discrete RV with the given range and no evidence

# Examples
```@example
rv = DiscreteRV("B", FiniteRange(Set(["low", "medium", "high"])))
```
"""
function DiscreteRV(n::AbstractString, r::FiniteRange)::DiscreteRV
	return DiscreteRV(n, r, -1)
end

"""
	DiscreteRV(n::AbstractString)::DiscreteRV

Create a Discrete RV with boolean range and no evidence

# Examples
```@example
rv = DiscreteRV("C")
```
"""
function DiscreteRV(n::AbstractString)::DiscreteRV
	return DiscreteRV(n, FiniteRange(Set([true, false])), -1)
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

"""
	evidence(rv::RandVar)::Any

Return the evidence of the random variable `rv`. 
If no evidence is set, nothing is returned.
"""
function evidence(rv::RandVar)::Union{Any, Nothing}
	return value(rv.range, rv.evidence_index)
end

"""
	set_evidence!(rv::RandVar, val::Any)::Bool

Set the evidence of the random variable `rv` to `val`.
Return `true` on success, else `false`.
"""
function set_evidence!(rv::RandVar, val::Any)::Bool
	idx = index(rv.range, val)
	if !isnothing(idx)
		rv.evidence_index = idx
		return true
	end
	return false
end

# Base functions
function Base.deepcopy(rv::DiscreteRV)::DiscreteRV
	return DiscreteRV(name(rv), deepcopy(range(rv)), evidence(rv))
end
function Base.:(==)(rv1::RandVar, rv2::RandVar)::Bool
	return rv1.name == rv2.name && rv1.range == rv2.range &&
		rv1.evidence_index == rv2.evidence_index
end
function Base.hash(rv::RandVar, h::UInt)::UInt where {BaseType}
    return hash(rv.name, hash(rv.range, hash(rv.evidence_index, h)))
end
function Base.show(io::IO, rv::RandVar)
	print(io, name(rv))
end