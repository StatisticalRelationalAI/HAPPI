import Base: length

export Range, FiniteRange, ConfigurationIndex, length, index, value, configuration, RangeCartesianProduct, configuration_index_mask, configuration_index, potentials_to_ranges

const ConfigurationIndex = Tuple{Int, Vararg{Int}}
const ConfigurationIndexMask = Tuple{Union{Nothing, Int}, Vararg{Union{Nothing, Int}}}

"""
	range of a function (random variable)
"""
abstract type Range end

"""
	range of a function (random variable) which is a finite set (with at least one item !)
"""
struct FiniteRange{BaseType} <: Range
    values::AbstractVector{BaseType} # values are unique (vector needed because every element has to have an index)
    length::Int

    """
        FiniteRange constructor
    """
    function FiniteRange(values::AbstractSet{BaseType}) where BaseType
        # check at least one element is in vector
        if length(values) == 0
            throw("the values set has to contain at least one element")
        end

        return new{BaseType}(collect(values), length(values))
    end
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
    @assert range_length == length(values) "length of range-vector $(range_length) is not equal to the length of the values-vector $(length(values))"

    indices = []
    for (idx, value) in enumerate(values)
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

"""
    potentials to ranges
"""
function potentials_to_ranges(potentials::Vector{<:Tuple{<:Tuple, Float64}})::Vector{FiniteRange}
	number_configurations = length(potentials)
	@assert number_configurations > 0 "Potentials are empty. Ranges can not be determined."
	n = length(potentials[1][1]) # configurations should always have the same amount of arguments
	ranges = Vector{FiniteRange}()

	# get set of values
	values_per_index = [Set{typeof(potentials[1][1][index])}() for index in 1:n]
	for configuration in potentials
		@assert length(configuration[1]) == n "One configuration does not have the length of $n"
		for (index, val) in enumerate(values(configuration[1]))
			push!(values_per_index[index], val)
		end
	end

	# get ranges based on set
	for i in 1:n
		new_range = FiniteRange(values_per_index[i])
		push!(ranges, new_range)
	end

	return ranges
end

# Base Functions
function Base.deepcopy(fr::FiniteRange)::FiniteRange
	return FiniteRange(Set(deepcopy(fr.values)))
end
# compare two ranges relatively expensive !!! (only the set of unique values is considered for equality)
function Base.:(==)(a::FiniteRange{BaseType}, b::FiniteRange{BaseType})::Bool where {BaseType}
    return Set(a.values) == Set(b.values)
end
function Base.hash(p::FiniteRange{BaseType}, h::UInt)::UInt where {BaseType}
    return hash(Set(p.values), h)
end