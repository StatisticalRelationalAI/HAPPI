using StatsPlots
using Plots

"Implementation of the One-dimensional eps-Equivalence Distance (Definition 4 in Speller et al.)"
function distance_1DEED(
    ϕ_1::Vector{<:Number},
    ϕ_2::Vector{<:Number}
)::Number
    ϕ_length = length(ϕ_1)
    @assert ϕ_length == length(ϕ_2) "distance_1DEED: vectors must have the same length, got $(ϕ_length) and $(length(ϕ_2))"
    @assert all(ϕ_1 .> 0) "All elements of `ϕ_1` must be > 0"
    @assert all(ϕ_2 .> 0) "All elements of `ϕ_2` must be > 0"

    element_wise_function = (ϕ_1_k::Number, ϕ_2_k::Number) -> (abs(ϕ_1_k - ϕ_2_k) / min(abs(ϕ_1_k), abs(ϕ_2_k)))
    return maximum(element_wise_function.(ϕ_1, ϕ_2)) # broadcast operation and return max 
end

function hierarchical_clustering(
    factor_graph::FactorGraph,
    linkage::Symbol=:complete,
    replace_zero_value=0.000001
)
    # create distance matrix (for potentials with dim 2)
    arr_factors = []
    for factor in factors(factor_graph)
        if length(rvs(factor)) == 2
            push!(arr_factors, factor)
        end
    end

    m = length(arr_factors)
    distance_matrix = zeros(m, m)

    for i in 1:m
        for j in 1:i-1
            vec_1 = [t[2] for t in potentials(arr_factors[i])]
            vec_2 = [t[2] for t in potentials(arr_factors[j])]

            # fill potentials with replace_zero_value (0.0001) if necesarry
            vec_1[vec_1.==0] .= replace_zero_value
            vec_2[vec_2.==0] .= replace_zero_value

            distance_matrix[j, i] = distance_1DEED(vec_1, vec_2)
        end
    end

    #heatmap(distance_matrix,
    #    title="Quadratic Matrix Heatmap",
    #    xlabel="X Axis",
    #    ylabel="Y Axis",
    #    cbar_title="Values")

    # Optionally, save the plot to a file
    # savefig("quadratic_matrix_heatmap.png")

    hclust_result = hclust(distance_matrix, linkage, :U)

    # apply clustering
    unique_epsilons = unique(hclust_result.heights)
    choosen_eps = unique_epsilons[3]
    groups = cutree(hclust_result, h=choosen_eps)
    factor_colors = Dict{Factor, Int}()
    for (i, group) in enumerate(groups)
        factor_colors[arr_factors[i]] = group
    end

    # show dendrogram
    p = plot(hclust_result)
    display(p)
    sleep(10)
end