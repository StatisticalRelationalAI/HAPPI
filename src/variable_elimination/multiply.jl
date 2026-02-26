export multiply!

function multiply!(fg::FactorGraph,  factor_names::Vector{String}, new_factor_name::String)
    @assert length(factor_names) > 1 "there has to be more than one factor"
    # for each factor containing rv given by the name
    factors = [get_factor(fg, factor_name) for factor_name in factor_names]
    rvs_names = [Set(name.(rvs(fac))) for fac in factors]

    common_rvs_names = intersect(rvs_names...)
    # one factor with more than common rvs the other factors only common rvs
    sorted_factors = sort(factors, by=(x -> length(rvs(x))), rev=true)
    for fac in sorted_factors[2:end]
        @assert Set(name.(rvs(fac))) == common_rvs_names "the other factors (here $(name(fac))) can only have the common rvs be present"
    end

    # iterate main factors., multiply with the other common factors
    main_factor = sorted_factors[1]

    @assert length(rvs(f1)) <= length(common_rvs_names) + 1 "factor $(name(f1)) has $(length(rvs(f1))) random variables"
    @assert length(rvs(f2)) <= length(common_rvs_names) + 1 "factor $(name(f2)) has $(length(rvs(f2))) random variables"

    # continue here
    get_configuration_index

    for (k, v) in sdp.dict
        
		new_key = Tuple(k[i] for i in eachindex(k) if i != rv_index)
		if haskey(new_sdp.dict, new_key)
			new_sdp.dict[new_key] += v
		else
			new_sdp.dict[new_key] = v
		end
	end

end