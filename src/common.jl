import Base: range

export SampleSpaceType, Continuous, CountableFinite, CountableInfinite, name, range

"""
    SampleSpaceType

    Abstract type that specifies the type of the sample space of Random Variable.

    It is either [`Continuous`](@ref), [`CountableFinite`](@ref) or [`CountableInfinite`](@ref).
"""
abstract type SampleSpaceType end

"""
    Continuous <: SampleSpaceType

    This type represents a continuous sample space like the real numbers.
"""
struct Continuous <: SampleSpaceType end

"""
    CountableFinite <: SampleSpaceType

    This type represents a countable-finite sample space like a finite set.
"""
struct CountableFinite <: SampleSpaceType end

"""
    CountableInfinite <: SampleSpaceType

    This type represents a countable-infinite sample space like the natural numbers.
"""
struct CountableInfinite <: SampleSpaceType end

# RandomVariables

"""
    RandomVariable{T<:SampleSpaceType}

    Abstract type that specifies a random variable. All random variables 
    have a field 'name' that identifies them.
"""
abstract type RandomVariable{T<:SampleSpaceType} end

"""
	name(rv::RandomVariable{<:SampleSpaceType})::String

Return the name of the random variable `rv`.
"""
name(rv::RandomVariable{<:SampleSpaceType})::String = rv.name

sample_space_type(::Type{<:RandomVariable{SST}}) where {SST} = SST

# CountableFinite RandomVariables have a FiniteRange

"""
	range(rv::T)::FiniteRange where {T<:RandomVariable{CountableFinite}}

Return the range of the random variable `rv`.
"""
function range(rv::T)::FiniteRange where {T<:RandomVariable{CountableFinite}}
    return rv.range
end