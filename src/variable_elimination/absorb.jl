export absorb_evidence!

# nothing = no evidence
# rvs evidence maps the name of the random variable to a value (nothing / no key for no evidence)
function absorb_evidence!(fg::FactorGraph, rvs_evidence::Dict{<:AbstractString, <:Any})
    # for each factor containing rv in the evidence
    rv_names_with_evidence = filter(x -> !isnothing(x), collect(keys(rvs_evidence)))

    # iterate affected factors
    for factor in factors(fg)
        # change potentials: remove potential-entries where RV has different realisation than evidence
        new_rvs_for_factor = [rv for rv in rvs(factor) if !(name(rv) in rv_names_with_evidence)]
        evidence = Tuple(get(rvs_evidence, name(rv_factor), nothing) for rv_factor in rvs(factor))
        new_potentials = absorb_evidence(potentials(factor), evidence, range.(rvs(factor)))

        @assert update_rvs_and_potentials!(factor, new_rvs_for_factor, new_potentials)

        # update edges in FactorGraph, remove obsolete edges and add new ones
        for rv in connected_rvs(fg, factor)
            if !(name(rv) in name.(new_rvs_for_factor))
                @assert rem_edge!(fg, rv, factor)
            end
        end
        for rv in new_rvs_for_factor
            if !(name(rv) in name.(collect(connected_rvs(fg, factor))))
                @assert add_edge!(fg, rv, factor)
            end
        end
    end
    # remove random variable from graph that are now disconnected (had evidence)
    remove_disconnected_nodes!(fg)
end