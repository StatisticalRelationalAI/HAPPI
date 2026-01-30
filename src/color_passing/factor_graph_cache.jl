"""
    FactorGraphCache

Struct to cache histograms and commutative factors. Used to improve the performance by reusing already computed values.
# IMPORTANT: commutative_args_cache values DEPEND on epsilon.
# Fields
    - commutative_args_cache: contains a vector of random variables that are commutative in a factor
    - histogram_cache: contains computed histograms (the inner dict) for several subset of arguments (the set) for each factor
"""
struct FactorGraphCache
    histogram_cache::Dict{Factor,Dict{Set,Dict}}
    commutative_args_cache::Dict{Factor,Vector{DiscreteRV}}
    epsilon::Float64
    """create empty FactorGraphCache"""
    FactorGraphCache(epsilon::Float64) = new(
        Dict{Factor,Dict{Set,Dict}}(),
        Dict{Factor,Vector{DiscreteRV}}(),
        epsilon
    )
end

#region public_api

"""
    is_rv_commutative(fg::FactorGraph, fgc::FactorGraphCache, f::Factor, rv::RandVar)::Bool

Check if a random variable is commutative based on its arguments
"""
function is_rv_commutative(fg::FactorGraph, fgc::FactorGraphCache, f::Factor, rv::RandVar)::Bool
    rvs = get_or_compute_commutative_args!(fgc, fg, f)

    if rv in rvs
        return true
    end
    return false
end

function factors_are_eps_equivalent(fgc::FactorGraphCache, f1::Factor, f2::Factor, epsilon::Float64)::Bool
    # first check if the ranges of the random varaibles of the factors are compatible
    if !has_same_arg_types(f1, f2)
        return false
    end

    # second: check if histograms are eps-equivalent (is computationally cheaper to check all permutations rigth-away)
    h1 = get_or_compute_histogram!(fgc, f1, rvs(f1))
    h2 = get_or_compute_histogram!(fgc, f2, rvs(f2))
    if !are_histograms_equal(h1, h2, epsilon)
        return false
    end

    # third: Only do the complex check if histogram check passed
    if !are_potentials_eps_equal(f1, f2, epsilon)
        return false
    end
    return true
end

"""
	has_same_arg_types(f1::Factor, f2::Factor)::Bool

Check whether the arguments of `f1` and `f2` have the same types, i.e.,
a bijection between the arguments of `f1` and `f2` exists that maps
each argument of `f1` to an argument of `f2` with the same range.
"""
function has_same_arg_types(f1::Factor, f2::Factor)::Bool
    length(rvs(f1)) == length(rvs(f2)) || return false
    rvsf2 = copy(rvs(f2))
    for rv1 in rvs(f1)
        for rv2 in rvsf2
            if range(rv1) == range(rv2)
                deleteat!(rvsf2, findfirst(x -> x == rv2, rvsf2))
                break
            end
        end
    end
    return isempty(rvsf2)
end
#endregion

"""
	are_potentials_eps_equal(f1::Factor, f2::Factor, epsilon::Float64 = 0.0)::Bool

Check whether there exists a permutation of arguments such that the potentials
of `f1` and `f2` are equal within a tolerance `epsilon`.
"""
function are_potentials_eps_equal(f1::Factor, f2::Factor, epsilon::Float64 = 0.0)::Bool
	@assert length(rvs(f1)) == length(rvs(f2))

	# Note: Currently only for Boolean RVs
	@assert all(x -> range(x) == [true, false] || range(x) == [false, true], rvs(f1))
	@assert all(x -> range(x) == [true, false] || range(x) == [false, true], rvs(f2))

	for perm in permutations(1:length(rvs(f1)))
		for c in Base.Iterators.product(map(x -> range(x), rvs(f1))...)
			conf = collect(c)
			conf_permutated = [conf[perm[i]] for i in eachindex(conf)]
			if !is_equal_epsilon(potential(f2, conf), potential(f1, conf_permutated), epsilon)
				return false
			end
		end
		return true
	end

	return true
end

function get_or_compute_histogram!(fgc::FactorGraphCache, f::DiscreteFactor, rvs::Vector{DiscreteRV})::Dict
    if !haskey(fgc.histogram_cache, f)
        fgc.histogram_cache[f] = Dict()
    end
    histogram_dict = fgc.histogram_cache[f]
    if !haskey(histogram_dict, Set(rvs))
        histogram_dict[Set(rvs)] = buildhistograms(f, rvs)
    end
    return fgc.histogram_cache[f][Set(rvs)]
end

function get_or_compute_commutative_args!(fgc::FactorGraphCache, fg::FactorGraph, f::DiscreteFactor)::Vector{DiscreteRV}
    if !haskey(fgc.commutative_args_cache, f)
        fgc.commutative_args_cache[f] = commutative_args(f, fg, fgc, fgc.epsilon)
    end

    return fgc.commutative_args_cache[f]
end

"""
	buildhistograms(f::Factor, args::Vector{DiscreteRV})::Dict

Build histograms for the factor `f` while considering only a subset `args`
of the arguments of `f`.
"""
function buildhistograms(f::Factor, args::Vector{DiscreteRV})::Dict
    # Note: Currently only for Boolean RVs
    @assert all(x -> range(x) == [true, false] || range(x) == [false, true], args)

    # non_counted = are not considered in the histogram
    non_counted = setdiff(rvs(f), args)
    non_counted_pos = [findfirst(x -> x == rv, rvs(f)) for rv in non_counted]
    histograms = Dict()

    # iterate all configurations (crossproduct on ranges of rv): c = configuration
    for c in sort([collect((Base.Iterators.product(map(x -> range(x), rvs(f))...)))...], rev=true)
        c = collect(c)
        p = potential(f, c)

        # counts = counted configuration (how often value in config occures)
        # for boolean RVs only two possible values
        counts = [0, 0]
        non_counted_vals = []
        for pos in eachindex(c)
            if pos in non_counted_pos
                push!(non_counted_vals, c[pos])
            else
                # Note: Only for Boolean RVs
                if c[pos] == true
                    counts[1] += 1
                else
                    counts[2] += 1
                end
            end
        end
        key = isempty(non_counted_vals) ? (counts,) : (counts, non_counted_vals...)
        if !haskey(histograms, key)
            histograms[key] = Multiset()
        end
        push!(histograms[key], p)
    end

    return histograms
end

"""
	are_histograms_equal(h1::Dict, h2::Dict, epsilon::Float64 = 0.0)::Bool

Check whether two histograms `h1` and `h2` are equal within a tolerance
`epsilon` (i.e., whether the multisets each configuration is mapped to is equal
within the given tolerance).
"""
function are_histograms_equal(h1::Dict, h2::Dict, epsilon::Float64=0.0)::Bool
    keys(h1) == keys(h2) || return false

    for key in keys(h1)
        vals_h1 = sort([v for v in h1[key]])
        vals_h2 = sort([v for v in h2[key]])
        length(vals_h1) == length(vals_h2) || return false
        for i in eachindex(vals_h1)
            is_equal_epsilon(vals_h1[i], vals_h2[i], epsilon) || return false
        end
    end

    return true
end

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
    # Note: Currently only for Boolean RVs
    # Note: When generalized to non-Boolean RVs, ranges should be checked for equality first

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