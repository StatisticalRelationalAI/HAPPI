include("absorb.jl")
include("sum_out.jl")
include("multiply.jl")

export variable_elimination!

"""
    variable_elimination!(fg::FactorGraph, query::Query)

perform variable elimination on a factor graph given a Query `query`
"""
function variable_elimination!(fg::FactorGraph, query::Query)
    # 1) absorb evidence
    absorb_evidence!(fg, query.evidence)

    # 2) eliminate non-query variables
    while !isempty(setdiff(name.(collect(rvs(fg))), [query.query_var]))
        u = online_greedy_heuristic(fg, query.query_var)
        factors_connected_to_u = connected_factors(fg, u)
        
        # multiply factors that are connected to the rv
        multiply!(fg, connected_factors(fg, u))

        # TODO: continue here
    end

    # 3) normalise
end

"""
    online_greedy_heuristic(fg::FactorGraph, query_var::String)::RandVar

Choose variable R with smallest intermediate result
"""
function online_greedy_heuristic(fg::FactorGraph, query_var::String)::RandVar
    dict = Dict()

    for rv in rvs(fg)
        if name(rv) != query_var # query variable should not be removed
            rvs_of_factors = Set(name(r) for f in factors(rv) for r in rvs(f))
            setdiff!(rvs_of_factors, [query_var]) # ignore query variable
            push!(name(rv), length(rvs_of_factors))
        end
    end

    return get_rv(fg, argmin(dict))
end