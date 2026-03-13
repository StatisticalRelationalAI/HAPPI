export multiply!

function create_new_factor_with_multiplied_potentials(factors::Vector{DiscreteFactor}, name_new_factor::String)::DiscreteFactor
    rvs_of_factors = [collect(rvs(f)) for f in factors]
    rvs_new_factor = unique(Iterators.flatten(rvs_of_factors))
    new_dict = Dict()

    # get index masks for the original factor indices; nothing if index is not present
    index_masks = [indexin(rvs_new_factor, factor) for factor in factors]

    # fill the new dict 
	for configuration in RangeCartesianProduct(range.(rvs_new_factor))
        """
        configurations_for_factors = [Tuple(configuration[i] for i in index_masks[idx] if !isnothing(i)) for idx in 1:length(factors)]
        values = [potential(f, configurations_for_factors[idx]) for (idx, f) in enumerate(factors)]
		new_dict[configuration] = reduce(*, values)
        """

        # multiply all potentials. First the configuration is projected to match the factors rvs (order)
        new_dict[configuration] = prod(
            potential(f, Tuple(configuration[i] for i in mask if !isnothing(i)))
            for (f, mask) in zip(factors, index_masks)
        )
	end

    # create new factor
	return DiscreteFactor(name_new_factor, rvs_new_factor, SparseDiscretePotentials(new_dict))
end

"""
    multiply!(fg::FactorGraph, factor_names::Vector{String}, name_new_factor::String)

multiply the potantials of the factors given by their names and create a new factor
"""
function multiply!(fg::FactorGraph, factor_names::Vector{String}, name_new_factor::String)
    @assert length(factors) > 1 "there has to be more than one factor"
    @assert !has_factor(fg, name_new_factor) "The name $name_new_factor for the new factor exists already"
    factors = [get_factor(fg, fac_name) for fac_name in factor_names]
    @assert !any(x -> isnothing(x), factors) 

    new_factor = create_new_factor_with_multiplied_potentials(factors, name_new_factor)

    # remove old factors
    for fac in factors
        rem_factor!(fg, fac)
    end

    add_factor!(fg, new_factor)
end