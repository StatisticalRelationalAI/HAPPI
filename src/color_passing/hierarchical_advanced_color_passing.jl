export initalize_factor_colors_h_acp!, hierarchical_advanced_color_passing!, distance_1DEED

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

function distance_matrix(group_factors::Vector{Factor}, replace_zero_value::Float64)::Matrix{Float64}
    m = length(group_factors)
    distance_matrix = zeros(m, m)

    for i in 1:m
        for j in 1:i-1
            vec_1 = [t[2] for t in potentials(group_factors[i])]
            vec_2 = [t[2] for t in potentials(group_factors[j])]

            # fill potentials with replace_zero_value (0.0001) if necesarry
            vec_1[vec_1.==0] .= replace_zero_value
            vec_2[vec_2.==0] .= replace_zero_value

            distance_matrix[j, i] = distance_1DEED(vec_1, vec_2)
        end
    end
    return distance_matrix
end

function group_factors_by_rvs_range(factors::Vector{Factor})::Vector{Vector{Factor}}
    compatible_factors = Vector{Vector{Factor}}()
    for factor in factors
        # check if factor is fitting to one group
        found_compatible_group = false
        for g in compatible_factors
            # because all factors in a group have the same rvs-product-domain it is sufficient to look at the first one
            if !isempty(g) && has_same_arg_types(factor, g[1])
                push!(g, factor)
                found_compatible_group = true
                break
            end
        end

        # else push new group
        if !found_compatible_group
            push!(compatible_factors, Vector{Factor}([factor]))
        end
    end
    return compatible_factors
end

function initalize_factor_colors_h_acp!(
    factor_graph::FactorGraph,
    choosen_eps::Float64,
    linkage::Symbol=:complete,
    replace_zero_value=0.000001
)
    factor_colors = Dict{Factor,Int}()

    # epsilon hierarchie only between compatible factors (range of rvs) possible
    factor_grouping = group_factors_by_rvs_range(collect(factors(factor_graph)))

    for group_factors in factor_grouping
        # calculate distance Matrix
        current_distance_matrix = distance_matrix(group_factors, replace_zero_value)

        # cluster hierarchical
        hclust_result = hclust(current_distance_matrix, linkage, :U)

        # apply clustering
        groups = cutree(hclust_result, h=choosen_eps)
        for (i, group) in enumerate(groups)
            factor_colors[group_factors[i]] = group
        end
    end

    return factor_colors

    #heatmap(distance_matrix,
    #    title="Quadratic Matrix Heatmap",
    #    xlabel="X Axis",
    #    ylabel="Y Axis",
    #    cbar_title="Values")

    # Optionally, save the plot to a file
    # savefig("quadratic_matrix_heatmap.png")
   
    # unique_epsilons = unique(hclust_result.heights)
    # choosen_eps = unique_epsilons[3]

    # show dendrogram
    # p = plot(hclust_result)
    # display(p)
    # sleep(10)
end

function hierarchical_advanced_color_passing!(
    fg::FactorGraph,
    evidence::Dict{String, Any}=Dict(),
    epsilon::Float64=0.0,
)::Tuple{ColorPassingResult,FactorGraphCache}
    init_factor_colors = initalize_factor_colors_h_acp!(fg, epsilon)
    return advanced_color_passing!(fg, init_factor_colors, evidence, epsilon)
end