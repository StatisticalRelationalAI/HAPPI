export sum_out!

function sum_out!(fg::FactorGraph, rv_name::String)
    # for each factor containing rv given by the name
    rv = get_rv(fg, rv_name)
    @assert !isnothing(rv) "the random variable $rv_name is not available"

    # iterate affected factors
    for factor in connected_factors(fg, rv)
        new_rvs = filter!(x -> name(x) != rv_name, collect(rvs(factor)))
        new_potentials =  sum_out(potentials(factor), rvpos(factor, rv_name))

        # remove edge
        @assert rem_edge!(fg, rv, factor)

        # update potentials and rvs
        @assert update_rvs_and_potentials!(factor, new_rvs, new_potentials)
    end

    # remove random variable from graph
    rem_rv!(fg, rv_name)
end