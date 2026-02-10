"""
    Potentials is a function that maps the cartesian product of ranges of random variables to a potential
"""
abstract type Potentials end

"""
	Potentials where the ranges of random variables is discrete and finite
"""
abstract type DiscretePotentials <: Potentials end

"""
	Potentials stored sparse in a Dict. If a configuration is not present in the Dict it is interpreted as a zero potential.
"""
struct SparseDiscretePotentials{N} <: DiscretePotentials
	ranges::AbstractVector{FiniteRange}
    dict::Dict{CartesianIndex{N}, Float32}
	SparseDiscretePotentials(ranges::AbstractVector{FiniteRange}) = new{N}(ranges, Dict())
	# [([false], 0.5), ([true], 0.5)] example of potentials that are constructed
	function SparseDiscretePotentials(potentials::Vector{Tuple{Vector{Any}, AbstractFloat}})
		# create ranges
		ranges = potentials_to_ranges(potentials)

		# get coresponding dicts
		dict = Dict()
		for configuration in values(potentials)
			cartesian_index = cartesian_index_configuration(ranges, configuration[1])
			dict[CartesianIndex{N}(cartesian_index)] = configuration[2] # float value
		end

		new{N}(ranges, dict)
	end
end

function potentials_to_ranges(potentials::Vector{Tuple{Vector{Any}, AbstractFloat}})
	number_configurations = length(potentials)
	@assert number_configurations > 0 "Potentials are empty. Ranges can not be determined."
	n = length(potentials[1][1]) # configurations should always have the same amount of arguments
	ranges = Vector{FiniteRange}

	# get set of values
	values_per_index = [Set{Any}() for _ in 1:n]
	for configuration in values(potentials)
		@assert length(configuration[1]) == n "One configuration does not have the length of $n"
		for (index, val) in enumerate(values(configuration[1]))
			push!(values_per_index, val)
		end
	end

	# get ranges based on set
	for i in 1:n
		new_range = FiniteRange(values_per_index[i])
		push!(ranges, new_range)
	end

	return ranges
end


"""
	summed_squared_difference(p1::SparseDiscretePotentials, p2::SparseDiscretePotentials)::AbstractFloat

Calculate the summed squared difference between two potentials.
Assume that the ranges for each RV in both of the factor are equal
"""
function summed_squared_difference(p1::SparseDiscretePotentials, p2::SparseDiscretePotentials)::AbstractFloat
	# could be optimized by avoiding construction of union
	keys_union = union(keys(p1.dict), keys(p2.dict))

	err = 0.0
	for key in keys_union
		val1 = get(p1.dict, key, 0)
		val2 = get(p2.dict, key, 0)

		err += (val1 - val2)^2
	end

	return err
end

"""
	mean_potential(potentials::AbstractVector{SparseDiscretePotentials})::SparseDiscretePotentials

Calculate a mean potential based on the potentials given in the potentials vector.
"""
function mean_potential(potentials::AbstractVector{SparseDiscretePotentials})::SparseDiscretePotentials
	# assert that potentials have the same dimensions


	SparseDiscretePotentials()

	# could be optimized by avoiding construction of union
	keys_union = union(keys(p1.dict), keys(p2.dict))

	err = 0.0
	for key in keys_union
		val1 = get(p1.dict, key, 0)
		val2 = get(p2.dict, key, 0)

		err += (val1 - val2)^2
	end

	return err
end