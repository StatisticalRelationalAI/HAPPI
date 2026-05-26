include("absorb.jl")
include("sum_out.jl")
include("multiply.jl")

export variable_elimination!

"""
    variable_elimination!(fg::FactorGraph, query::Query)

perform variable elimination on a factor graph given a Query `query`
"""
function variable_elimination!(fg::FactorGraph, query::Query)::Factor
    # 1) absorb evidence
    absorb_evidence!(fg, query.evidence)

    # 2) eliminate non-query variables
    while !isempty(setdiff(name.(collect(rvs(fg))), [query.query_var]))

        # choose next U to eliminate
        u = online_greedy_heuristic(fg, query.query_var)
        factors_connected_to_u = name.(connected_factors(fg, u))
        
        if length(factors_connected_to_u) > 1
            # multiply factors that are connected to the rv
            multiply!(fg, factors_connected_to_u, get_new_factor_name(factors_connected_to_u))
        end

        # sum out u
        sum_out!(fg, name(u))
    end

    # 3) multiply all remaining factors
    remaining_factors = name.(factors(fg))
    if length(remaining_factors) > 1
        multiply!(fg, remaining_factors, get_new_factor_name(remaining_factors))
    end

    # 4) normalise
    last_factor = first(factors(fg))
    normalize!(potentials(last_factor))
    return last_factor
end

function get_new_factor_name(factor_names::Vector{String})::String
    new_name = "f"
    for factor_name in factor_names
        new_name = new_name * replace(factor_name, r"^f_?" => "")
    end
    return new_name
end

"""
    online_greedy_heuristic(fg::FactorGraph, query_var::String)::DiscreteRV

Choose variable R with smallest intermediate result
"""
function online_greedy_heuristic(fg::FactorGraph, query_var::String)::DiscreteRV
    dict = Dict()

    for rv in rvs(fg)
        if name(rv) != query_var # query variable should not be removed
            rvs_of_factors = Set(name(r) for f in connected_factors(fg, rv) for r in rvs(f))
            setdiff!(rvs_of_factors, [query_var]) # ignore query variable
            dict[name(rv)] = length(rvs_of_factors)
        end
    end

    selected_rv_name = argmin(dict)
    return get_rv(fg, selected_rv_name)
end