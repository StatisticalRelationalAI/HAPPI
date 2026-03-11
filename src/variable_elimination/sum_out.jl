export sum_out!

function sum_out!(fg::FactorGraph, rv_name::String)
    # for each factor containing rv given by the name
    rv = get_rv(fg, rv_name)
    @assert !isnothing(idx_rv) "the name $rv_name for a random variable is not valid"

    # iterate affected factors
    for factor in connected_factors(fg, rv)
        idx_rv = rvpos(factor, rv_name)
        set_potentials!(factor, sum_out(potentials(factor), idx_rv))

        # remove edge (before modifying the rv, else its hash changes)
        rem_edge!(fg, rv, factor)

        # remove rv
        rem_rv!(factor, rv)
    end

    # remove random variable from graph
    rem_rv!(fg, rv_name)
end