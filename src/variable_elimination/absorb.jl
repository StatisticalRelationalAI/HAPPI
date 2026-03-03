export absorb_evidence!

# nothing = no evidence
# rvs evidence maps the name of the random variable to a value (nothing / no key for no evidence)
function absorb_evidence!(fg::FactorGraph, rvs_evidence::Dict{String, <:Any})
    # for each factor containing rv in the evidence
    
    rv_names_with_evidence = filter(x -> !isnothing(x), collect(keys(rvs_evidence)))
    for rv_name in rv_names_with_evidence
        rv = get_rv(fg, rv_name)

        # iterate affected factors
        for factor in connected_factors(fg, rv)
            # change potentials: remove potential-entries where RV has different realisation than evidence
            evidence = Tuple(get(rvs_evidence, name(factor_rv), nothing) for factor_rv in rvs(factor))
            set_potentials!(factor, absorb_evidence(potentials(factor), evidence, range.(rvs(factor))))

            # remove edge (before modifying the rv, else its hash changes)
            rem_edge!(fg, rv, factor)
        end

        # remove random variable from graph
        rem_rv!(fg, rv_name)
    end
end