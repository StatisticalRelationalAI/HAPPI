"""
	buildhistograms(f::Factor, counted_rvs::Vector{DiscreteRV})::Dict{Tuple, Multiset}

Build histograms for the factor `f` while considering only a subset `counted_rvs`
of the arguments of `f`. A Histogram is
"""
function buildhistograms(f::Factor, counted_rvs::Vector{DiscreteRV})::Dict{Union{Tuple{Vector, Vector}, Tuple{Vector}}, Multiset}
    @assert length(counted_rvs) > 0 "at least one RV has to be selected"
    # assert that all counted rvs have the same range
    @assert all(x -> range(x) == range(first(counted_rvs)), counted_rvs) "all counted rvs have to have the same range"
    num_categories = length(range(first(counted_rvs))) # number of elements in the finite range

    # TODO: continue here with non_counted_pos

    all_rvs = collect(rvs(f))
    non_counted = setdiff(all_rvs, counted_rvs)
    non_counted_pos = [findfirst(x -> x == rv, all_rvs) for rv in non_counted]
    histograms = Dict()

    # iterate all configurations that have a potential
    for (k, v) in potentials(f).dict

        # compute key (histogram)
        new_key = zeros(num_categories)
        for k_val in k
            new_key[k_val] += 1
        end

        # add value to the multiset of the new key
        key = isempty(non_counted_vals) ? (counts,) : (counts, non_counted_vals...)
        if !haskey(histograms, key)
            histograms[key] = Multiset()
        end
        push!(histograms[key], p)
    end

    return histograms
end

"""
	buildhistograms(f::Factor, args::Vector{DiscreteRV})::Dict

Build histograms for the factor `f` while considering only a subset `args`
of the arguments of `f`.
"""
# Histogram: X = Day 1 , ..., Day 4 RV: (cloudy, sunny, rainy)
# (0,0,0) -> 20.1, ..., (0, 0, 4) -> 20.2 
# vorher 3^4 = 81 entries for potentials, mit Histogramm: binomial(N+k-1, k-1)
function buildhistograms(f::Factor, args::Vector{DiscreteRV})::Dict
    @assert length(args) > 0 "at least one RV has to be selected"
    # assert that all counted rvs have the same range
    @assert all(x -> range(x) == range(first(args)), args) "all counted rvs have to have the same range"
    num_categories = length(range(first(args)))

    all_rvs = collect(rvs(f))
    non_counted = setdiff(all_rvs, args)
    non_counted_pos = [findfirst(x -> x == rv, all_rvs) for rv in non_counted]
    histograms = Dict()

    # iterate all configurations (crossproduct on ranges of rv): c = configuration tuple
    for c in RangeCartesianProduct(collect(range.(rvs(f))))
        p = potential(f, c)

        counts = zeros(Int, num_categories) # counted configuration (how often value in config occures)
        non_counted_vals = []
        
        # create the histogram for the configuration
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


        # if there is no potential for the given configuration
        if !isnothing(p)
            
        end

        # the key for histogram: if all 
        key = isempty(non_counted_vals) ? (counts,) : (counts, non_counted_vals...)
        if !haskey(histograms, key)
            histograms[key] = Multiset()
        end
        push!(histograms[key], p)
    end

    return histograms
end