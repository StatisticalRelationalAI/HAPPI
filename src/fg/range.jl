import Base: length

export Range, FiniteRange, length, index, value, potentials_to_ranges, cross_product

"""
	range of a function (random variable)
"""
abstract type Range end

"""
	range of a function (random variable) which is a finite set (with at least one item !)
"""
struct FiniteRange{BaseType} <: Range
    values::Vector{BaseType} # values are unique (vector needed because every element has to have an index)
    length::Int

    """
        FiniteRange constructor
    """
    function FiniteRange(values::Vector{BaseType}) where BaseType
        # assert that only unique values are given in the values
        if !allunique(values)
            throw("the values contain double elements. They should be unique.")
        end

        # check at least one element is in vector
        if length(values) == 0
            throw("the values set has to contain at least one element")
        end

        return new{BaseType}(values, length(values))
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

"""
    potentials to ranges
"""
function potentials_to_ranges(potentials::Vector{<:Tuple{<:Tuple, Float64}})::Vector{FiniteRange}
	number_configurations = length(potentials)
	@assert number_configurations > 0 "Potentials are empty. Ranges can not be determined."
	n = length(potentials[1][1]) # configurations should always have the same amount of arguments
	ranges = Vector{FiniteRange}()

	# get set of values
	values_per_index = [Vector{typeof(potentials[1][1][index])}() for index in 1:n]
	for configuration in potentials
		@assert length(configuration[1]) == n "One configuration does not have the length of $n"
		for (index, val) in enumerate(values(configuration[1]))
			push!(values_per_index[index], val)
		end
	end

	# get ranges based on set
	for i in 1:n
		new_range = FiniteRange(unique(values_per_index[i]))
		push!(ranges, new_range)
	end

	return ranges
end

"""
    cross_product(ranges::Vector{FiniteRange})::FiniteRange

Returns a finite range with the cross product of the given ranges
"""
function cross_product(ranges::Vector{FiniteRange})::FiniteRange
    return FiniteRange(collect(RangeCartesianProduct(ranges)))
end


# Base Functions
function Base.deepcopy(fr::FiniteRange)::FiniteRange
	return FiniteRange(deepcopy(fr.values))
end
# compare two ranges relatively expensive !!! (only the set of unique values is considered for equality)
function Base.:(==)(a::FiniteRange{BaseType}, b::FiniteRange{BaseType})::Bool where {BaseType}
    return Set(a.values) == Set(b.values)
end
function Base.hash(p::FiniteRange{BaseType}, h::UInt)::UInt where {BaseType}
    return hash(Set(p.values), h)
end
