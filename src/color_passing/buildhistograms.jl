"""
	buildhistograms(f::Factor, counted_rvs::Vector{DiscreteRV})::Dict{Tuple, Multiset}

Build histograms for the factor `f` while considering only a subset `counted_rvs`
of the arguments of `f`. For each histogram (gained from one configuration) the potentials are saved into a multiset.
"""
function buildhistograms(f::Factor, counted_rvs::Vector{DiscreteRV})::Dict{Union{Tuple{Vector, Vararg{Int64}}, Tuple{Vector}}, Multiset}
    @assert length(counted_rvs) > 0 "at least one RV has to be selected"
    # assert that all counted rvs have the same range
    @assert all(x -> range(x) == range(first(counted_rvs)), counted_rvs) "all counted rvs have to have the same range"
    num_categories = length(range(first(counted_rvs))) # number of elements in the finite range

    all_rvs = collect(rvs(f))
    non_counted = setdiff(all_rvs, counted_rvs)
    non_counted_pos = [findfirst(x -> x == rv, all_rvs) for rv in non_counted]
    non_counted_vals = []
    histograms = Dict()

    # iterate all configurations that have a potential
    for (k, pot) in potentials(f).dict

        # compute key (histogram)
        new_key = zeros(num_categories)
        for pos in eachindex(k)
            if pos in non_counted_pos
                push!(non_counted_vals, k[pos])
            else
                new_key[k[pos]] += 1
            end
        end

        # add value to the multiset of the new key
        key = isempty(non_counted_vals) ? (new_key,) : (new_key, non_counted_vals...)

        # println(typeof(key))

        if !haskey(histograms, key)
            histograms[key] = Multiset()
        end
        push!(histograms[key], pot)
    end

    return histograms
end