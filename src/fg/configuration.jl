export ConfigurationIndex, ConfigurationIndexMask, configuration, RangeCartesianProduct, configuration_index_mask, configuration_index

const ConfigurationIndex = Tuple{Int, Vararg{Int}}
const ConfigurationIndexMask = Tuple{Union{Nothing, Int}, Vararg{Union{Nothing, Int}}}

"""
    get a configuration (tuple) of a set of ranges given the indices as a vector. Returns nothing if any index is out of bounds
"""
function configuration(vec_fr::AbstractVector{<:FiniteRange}, indices::ConfigurationIndex)::Union{Nothing, <:Tuple}
    range_length = length(vec_fr)
    @assert range_length == length(indices) "length of range-vector $(range_length) is not equal to the length of the indices-vector $(length(indices))"

    # check that all indices are valid
    for index_rv in 1:length(vec_fr)
        if indices[index_rv] < 1 || indices[index_rv] > length(vec_fr[index_rv])
            return nothing
        end
    end

    # create configuration tuple
    return Tuple(value(vec_fr[index_rv], indices[index_rv]) for index_rv in 1:length(vec_fr))
end

"""
    configuration_index(vec_fr::AbstractVector{<:FiniteRange}, values::Tuple)::Union{Nothing, ConfigurationIndex}
    
Get the indices for a configuration and a Vector of FiniteRange.
Returns nothing if any value has not a valid index.
"""
function configuration_index(vec_fr::AbstractVector{<:FiniteRange}, values::Tuple)::Union{Nothing, ConfigurationIndex}
    range_length = length(vec_fr)
    range_length != length(values) && return nothing
    # @assert range_length == length(values) "length of range-vector $(range_length) is not equal to the length of the values-vector $(length(values))"

    indices = []
    for (idx, value) in enumerate(values)
        # use index in FiniteRange as index mapping
        found_index = index(vec_fr[idx], value)
        if isnothing(found_index)
            return nothing
        end
        push!(indices, found_index)
    end
    return Tuple(indices)
end

"""
    configuration_index_mask(vec_fr::AbstractVector{<:FiniteRange}, values::Tuple)::Union{Nothing, ConfigurationIndexMask}
    
Get the indices for a configuration and a Vector of FiniteRange. !!NOTHING values are simply transferred to the results index as such.!!
Returns nothing if any non-nothing value has not a valid index.
"""
function configuration_index_mask(vec_fr::AbstractVector{<:FiniteRange}, values::Tuple)::Union{Nothing, ConfigurationIndexMask}
    range_length = length(vec_fr)
    @assert range_length == length(values) "length of range-vector $(range_length) is not equal to the length of the values-vector $(length(values))"

    indices = []
    for (idx, value) in enumerate(values)
        if isnothing(value)
            push!(indices, nothing)
        else
            found_index = index(vec_fr[idx], value)
            if isnothing(found_index)
                return nothing
            end
            push!(indices, found_index)
        end
    end
    return Tuple(indices)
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
function Base.iterate(iter::RangeCartesianProduct{<:FiniteRange}, state=1)
    if state > iter.limit
        return nothing # Stop iteration
    end
    return (configuration(iter.value_ranges, Tuple(iter.cartesian_indices[state])), state + 1) # value and next state
end
Base.eltype(::Type{RangeCartesianProduct}) = Tuple
Base.length(iter::RangeCartesianProduct) = length(iter.cartesian_indices)