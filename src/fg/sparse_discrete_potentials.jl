export Potentials, DiscretePotentials, SparseDiscretePotentials, summed_squared_difference, mean_potential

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
struct SparseDiscretePotentials <: DiscretePotentials
    dict::Dict{CartesianIndex, Float64}
	SparseDiscretePotentials(ranges::AbstractVector{FiniteRange{T}}) where T = new(ranges, Dict())
	# [([false], 0.5), ([true], 0.5)] example of potentials that are constructed
	function SparseDiscretePotentials(potentials::Vector{Tuple{Vector{T}, Float64}}, ranges::AbstractVector{FiniteRange}) where T
		# get coresponding dicts
		dict = Dict()
		for configuration in values(potentials)
			cartesian_index = cartesian_index_configuration(ranges, configuration[1])
			dict[CartesianIndex{N}(cartesian_index)] = configuration[2] # float value
		end

		new(dict)
	end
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

Calculate a mean potential based on the potentials given in the potentials vector. Assume that the ranges for each RV in both of the factor are equal.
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