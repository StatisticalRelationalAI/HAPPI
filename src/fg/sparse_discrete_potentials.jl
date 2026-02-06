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
	dims::NTuple{N, Int},
    dict::Dict{CartesianIndex{N}, Float32}
	SparseDiscretePotentials(dims::NTuple{N, Int}) = new(dims, Dict())
	SparseDiscretePotentials(dims::NTuple{N, Int}) = new(dims, Dict())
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