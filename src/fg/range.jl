import Base: length

export Range, FiniteRange, length, index, value, configuration, RangeCartesianProduct, cartesian_index_configuration

"""
	range of a function
"""
abstract type Range end

"""
	range of a function which is a finite set
"""
struct FiniteRange{BaseType} <: Range
    values::AbstractVector{BaseType} # values are unique
    length::Int
    FiniteRange(values::AbstractSet{BaseType}) where BaseType = new{BaseType}(collect(values), length(values))
end

"""
    length of the finite range
"""
function length(fr::FiniteRange)::Int
    return fr.length
end

"""
    index of value in the finite range. Returns nothing if values is not present.
"""
# for compatibility reasons value can be of any type.
function index(fr::FiniteRange{BaseType}, value::Any)::Union{Nothing, Int} where BaseType
    return findfirst(x -> x == value, fr.values)
end

"""
    value for an index in the finite range. Returns nothing if index is out of bounds.
"""
function value(fr::FiniteRange{BaseType}, index::Int)::Union{Nothing, BaseType} where BaseType
    if index < 1 || index > fr.length
        return nothing
    end

    return fr.values[index]
end

# region functions on sets of ranges
"""
    get a configuration of a set of ranges given the indices as a vector. Returns nothing if any index is out of bounds
"""
function configuration(vec_fr::AbstractVector{FiniteRange}, indices::Vector{Int})::Union{Nothing, Vector}
    range_length = length(vec_fr)
    @assert range_length == length(indices) "length of range-vector $(range_length) is not equal to the length of the indices-vector $(length(indices))"

    configuration = []
    for index in eachindex(vec_fr)
        val = value(vec_fr[index], indices[index])
        if isnothing(val)
            return nothing
        end
        push!(configuration, val)
    end
    return configuration
end

"""
    get cartesian index for a configuration and a Vector of FiniteRange. Returns nothing is configuration is not available.
"""
function cartesian_index_configuration(vec_fr::AbstractVector{FiniteRange}, values::AbstractVector{Any})::Union{Nothing, Vector{Int}}
    range_length = length(vec_fr)
    @assert range_length == length(values) "length of range-vector $(range_length) is not equal to the length of the values-vector $(length(values))"

    indices = []
    for (idx, value) in enumerate(values)
        found_index = index(vec_fr[idx], value)
        if isnothing(found_index)
            return nothing
        end

        push!(indices, found_index)
    end
    return indices
end

"""
    get a configuration of a set of ranges given a cartesian index
"""
function configuration(vec_fr::AbstractVector{FiniteRange}, indices::CartesianIndex)::Union{Nothing, Vector}
    return configuration(vec_fr, collect(indices.I))
end

"""
    cartesian product of ranges that can be iterated
"""
struct RangeCartesianProduct{Range}
    value_ranges::AbstractVector{Range}
    cartesian_indices::CartesianIndices
    limit::Int
    RangeCartesianProduct(ranges::AbstractVector{FiniteRange}) where FiniteRange = 
    new{FiniteRange}(ranges, CartesianIndices(Tuple(length(range) for range in ranges)),  prod(length(range) for range in ranges))
end
function Base.iterate(iter::RangeCartesianProduct{FiniteRange}, state=1)
    if state > iter.limit
        return nothing # Stop iteration
    end
    return (configuration(iter.value_ranges, iter.cartesian_indices[state]), state + 1) # value and next state
end
Base.eltype(::Type{RangeCartesianProduct}) = Vector
Base.length(iter::RangeCartesianProduct) = length(iter.cartesian_indices)