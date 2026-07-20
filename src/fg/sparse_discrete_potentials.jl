export Potentials, DiscretePotentials, SparseDiscretePotentials, summed_squared_difference, mean_potential, absorb_evidence, sum_out, is_valid, get_potential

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

	"""
	SparseDiscretePotentials()::SparseDiscretePotentials

	Construct empty sparse discrete potentials
	"""
	SparseDiscretePotentials() = new(Dict{ConfigurationIndex, Float64}())

	"""
	SparseDiscretePotentials(potentials::Vector{<:Tuple{<:Tuple, Float64}}, ranges::AbstractVector{<:FiniteRange})::SparseDiscretePotentials

	Construct Potentials from vector of tuples configurations and their potential like [((false,), 0.5), ((true), 0.5)]
	"""
	function SparseDiscretePotentials(potentials::Vector{<:Tuple{<:Tuple, Float64}}, ranges::AbstractVector{<:FiniteRange})::SparseDiscretePotentials
		# create dict with configurations -> potential
		dict = Dict()
		for configuration_potential_tuple in values(potentials)
			# check that values in the potential tuple match the given ranges
			for (idx, val) in enumerate(configuration_potential_tuple[1])
				# if the index of the value in the coresponding range is not existing (=is nothing)
				if isnothing(index(ranges[idx], val))
					throw("the value $val at index $idx of the configuration_potential_tuple $configuration_potential_tuple is not valid for the range given at index $idx")
				end
			end
			
			conf_index = configuration_index(ranges, configuration_potential_tuple[1])
			# check that key does not exists already
			@assert !haskey(dict, conf_index) "Double Configuration: The configuration $(configuration_potential_tuple[1]) is already present."
			dict[conf_index] = configuration_potential_tuple[2] # float value
		end
			
		return new(dict)
	end
end

"""
	get_potential(sdp::SparseDiscretePotentials, conf_index::ConfigurationIndex)::Union{Nothing, Float64}

Get the potential for a configuration index. Returns nothing if index is not available.
"""
function get_potential(sdp::SparseDiscretePotentials, conf_index::ConfigurationIndex)::Union{Nothing, Float64}
	!haskey(sdp.dict, conf_index) && return nothing
	return sdp.dict[conf_index]
end

"""
	is_valid(sdp::SparseDiscretePotentials, ranges::AbstractVector{<:FiniteRange})

Check if the indices of a potentials `sdp` are valid given a vector of ranges.
Does not check if ranges are fully covered by the indices.
"""
function is_valid(sdp::SparseDiscretePotentials, ranges::AbstractVector{<:FiniteRange})
	# configurations given return true
	if length(keys(sdp.dict)) == 0
		return true
	end 
	
	# length of configuration (key in the dict) should be the same
	range_lengths = length.(ranges)
	if length(ranges) != length(first(keys(sdp.dict))) 
		return false
	end

	# check if all keys are a valid configuration
	for config_index_tuple in keys(sdp.dict)
		# check for each range that the config index is in its indexrange
		for (idx, range) in enumerate(ranges)
			config_tuple_index = config_index_tuple[idx]

			# because these are the indices regarding the ranges
			if config_tuple_index < 1 || config_tuple_index > length(range)
				return false
			end
		end
	end

	return true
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
	# TODO not implemented yet

	# assert that potentials have the same dimensions
end

"""
	absorb_evidence(sdp::SparseDiscretePotentials, evidence::Tuple, original_ranges::AbstractVector{<:FiniteRange})::SparseDiscretePotentials

The evidence contains a configuration for a factor. Nothing indicates that the random variable at this position is ignored! eg. (nothing, 3, false, nothing). The original ranges of the factor should be passed.
"""
function absorb_evidence(sdp::SparseDiscretePotentials, evidence::Tuple, original_ranges::AbstractVector{<:FiniteRange})::SparseDiscretePotentials
	# convert to configuration_index
	evidence_configuration_index_mask = configuration_index_mask(original_ranges, evidence)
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
	normalize!(sdp::SparseDiscretePotentials)

Normalize the potentials to obtain a probability
"""
function normalize!(sdp::SparseDiscretePotentials)
	total_sum = sum(values(sdp.dict))
	@assert total_sum > 0
	for (k, v) in sdp.dict
		sdp.dict[k] = v / total_sum
	end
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

# Base functions
function Base.:(==)(a::SparseDiscretePotentials, b::SparseDiscretePotentials)::Bool
	return a.dict == b.dict
end
function Base.hash(sdp::SparseDiscretePotentials, h::UInt)::UInt
    return hash(sdp.dict, h)
end
function Base.deepcopy(sdp::SparseDiscretePotentials)::SparseDiscretePotentials
	copy_sdp = SparseDiscretePotentials()
	merge!(copy_sdp.dict, deepcopy(sdp.dict))
	return copy_sdp
end
function Base.show(io::IO, sdp::SparseDiscretePotentials)
	for config_index_tuple in keys(sdp.dict)
		println(io, config_index_tuple, " => ", sdp.dict[config_index_tuple])
	end
end
