"""
    commutative_args(
		f::Factor,
		fg::FactorGraph,
		hist_cache::Dict{Factor, Dict{Set, Dict}},
		epsilon::Float64 = 0.0
	)::Vector{DiscreteRV}

Compute the commutative arguments of `f` in the factor graph `fg`.
"""
function commutative_args(
    f::Factor,
    fg::FactorGraph,
    fgc::FactorGraphCache,
    epsilon::Float64=0.0
)::Vector{DiscreteRV}
    # Note: Currently only for Boolean RVs, # Note: When generalized to non-Boolean RVs, ranges should be checked for equality first

    subset_size = length(rvs(f))
    while subset_size > 1
        for subset in powerset(rvs(f), subset_size, subset_size) # Consider subsets of a specific size only
            # Verify that all RVs have the same number of neighbors
            length(unique([length(edges(fg, rv)) for rv in subset])) == 1 || continue

            is_commutative = true

            # get histogram
            histograms = get_or_compute_histogram!(fgc, f, subset)

            for h in values(histograms)
                if !all_in_epsilon_range(h, epsilon)
                    is_commutative = false
                    break
                end
            end
            is_commutative && return collect(subset)
        end
        subset_size -= 1
    end

    return [] # No commutative arguments found
end