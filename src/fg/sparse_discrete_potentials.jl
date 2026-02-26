export Potentials, DiscretePotentials, SparseDiscretePotentials, summed_squared_difference, mean_potential, absorb_evidence, sum_out, multiply!

"""
    Potentials is a function that maps the cartesian product of ranges of random variables to a potential
"""
abstract type Potentials end

"""
	Potentials where the ranges of random variables is discrete and finite
"""
abstract type DiscretePotentials <: Potentials end

"""
	SparseDiscretePotentials

IMPORTANT: Dict stores the configuration index NOT the configuration ITSELF!!
Potentials stored sparsely in a Dict. If a configuration is not present in the Dict it is interpreted as a zero potential.
"""
struct SparseDiscretePotentials <: DiscretePotentials
    dict::Dict{ConfigurationIndex, Float64}
end

"""
	SparseDiscretePotentials()::SparseDiscretePotentials

Construct empty sparse discrete potentials
"""
function SparseDiscretePotentials()::SparseDiscretePotentials
	return SparseDiscretePotentials(Dict{ConfigurationIndex, Float64}())
end

"""
	SparseDiscretePotentials(potentials::Vector{<:Tuple{<:Tuple, Float64}}, ranges::AbstractVector{<:FiniteRange})::SparseDiscretePotentials

Construct Potentials from vector of tuples configurations and their potential like [((false,), 0.5), ((true), 0.5)]
"""
function SparseDiscretePotentials(potentials::Vector{<:Tuple{<:Tuple, Float64}}, ranges::AbstractVector{<:FiniteRange})::SparseDiscretePotentials
		# create dict with configurations -> potential
		dict = Dict()
		for configuration_potential_tuple in values(potentials)
			conf_index = configuration_index(ranges, configuration_potential_tuple[1])
			# check that key does not exists already
			@assert !haskey(dict, conf_index) "Double Configuration: The configuration $(configuration_potential_tuple[1]) is already present."
			dict[conf_index] = configuration_potential_tuple[2] # float value
		end
	return SparseDiscretePotentials(dict)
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
	absorb_evidence(sdp::SparseDiscretePotentials, evidence::Tuple, ranges::AbstractVector{<:FiniteRange})::SparseDiscretePotentials

The evidence contains a configuration for a factor. Nothing indicates that the random variable at this position is ignored! eg. (nothing, 3, false, nothing)
"""
function absorb_evidence(sdp::SparseDiscretePotentials, evidence::Tuple, ranges::AbstractVector{<:FiniteRange})::SparseDiscretePotentials
	# convert to configuration_index
	evidence_configuration_index_mask = configuration_index_mask(ranges, evidence)
	new_sdp = SparseDiscretePotentials()
	projection_mask = map(isnothing, evidence_configuration_index_mask) # which indices in the tuple should be kept

	for (k, v) in sdp.dict
		@assert length(k) == length(evidence_configuration_index_mask) "The length of the mask $(length(evidence_configuration_index_mask)) and the length of one of the keys $(k) do not match"
		# choose only entries in the potentials where the realization of one rv is equal to the evidence
		if all(((dict_key_item, mask_key_item),) -> (isnothing(mask_key_item) || dict_key_item == mask_key_item), zip(k, evidence_configuration_index_mask))
			# insert project tuple
			new_key = Tuple(k[i] for i in eachindex(k) if projection_mask[i])
			new_sdp.dict[new_key] = v
		end
	end

	return new_sdp
end

"""
	sum_out(sdp::SparseDiscretePotentials, rv_index::Int)::SparseDiscretePotentials

Sum out a random variable
"""
function sum_out(sdp::SparseDiscretePotentials, rv_index::Int)::SparseDiscretePotentials
	new_sdp = SparseDiscretePotentials()

	for (k, v) in sdp.dict
		new_key = Tuple(k[i] for i in eachindex(k) if i != rv_index)
		if haskey(new_sdp.dict, new_key)
			new_sdp.dict[new_key] += v
		else
			new_sdp.dict[new_key] = v
		end
	end

	return new_sdp
end

"""
	multiply!(sdp::SparseDiscretePotentials, rv_index::Int)

Multiply a list of potentials with common indices. The vector common_indices_main indicates where the common rvs are. The tuples others_common_index indicate how to reorder the common rvs indices so they match for the other potentials. Eg. given factors (Travel, Epid, Sick) and (Sick, Epid) the indices are (3, 2)
"""
function multiply!(main_sdp::SparseDiscretePotentials, other_sdps::Vector{SparseDiscretePotentials}, others_common_index::Vector{<:Tuple{Int, Vararg{Int}}})
	for (k, v) in main_sdp.dict
		for (index, other_sdp) in enumerate(other_sdps)
			# get correct order of keys for the current potentials
			key_subset_common_rvs = map(i -> k[i], others_common_index[index])
			println("before", k, "  ", main_sdp.dict[k])
			println("other value ", other_sdp.dict[key_subset_common_rvs])
			main_sdp.dict[k] = v * other_sdp.dict[key_subset_common_rvs]
			println(k, "  ", main_sdp.dict[k])
		end
	end
end

# Base functions
function Base.:(==)(a::SparseDiscretePotentials, b::SparseDiscretePotentials)::Bool
	return a.dict == b.dict
end
function Base.hash(sdp::SparseDiscretePotentials, h::UInt)::UInt
    return hash(sdp.dict, h)
end