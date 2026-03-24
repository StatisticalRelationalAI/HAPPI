"""
	buildhistograms(f::Factor, args::Vector{DiscreteRV})::Dict

Build histograms for the factor `f` while considering only a subset `args`
of the arguments of `f`.
"""
function buildhistograms(f::Factor, args::Vector{DiscreteRV})::Dict
    # Note: Currently only for Boolean RVs
    @assert all(x -> range(x) == FiniteRange(Set([true, false])), args)

    # non_counted = are not considered in the histogram
    non_counted = setdiff(rvs(f), args)
    non_counted_pos = [findfirst(x -> x == rv, rvs(f)) for rv in non_counted]
    histograms = Dict()

    # iterate all configurations (crossproduct on ranges of rv): c = configuration
    # for c in sort([collect((Base.Iterators.product(map(x -> range(x), rvs(f))...)))...], rev=true)
    for c in RangeCartesianProduct(collect(rvs(f)))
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