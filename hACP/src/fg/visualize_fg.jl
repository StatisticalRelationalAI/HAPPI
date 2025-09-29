# remove me
using GraphRecipes
using Plots

function visualize_fg(
    factor_graph::FactorGraph
)
    nodes = []
    for factor in factors(factor_graph)
        push!(nodes, factor)
    end
    for randvar in rvs(factor_graph)
        push!(nodes, randvar)
    end

    node_shapes = vcat(fill(:rect, numfactors(factor_graph)), fill(:circle, numrvs(factor_graph)))
    node_colors = vcat(fill(colorant"#389826", numfactors(factor_graph)), fill(colorant"#CB3C33", numrvs(factor_graph)))
    node_names = [name(node) for node in nodes]

    n = length(nodes)
    A = zeros(Int8, n, n)
    for i = 1:numfactors(factor_graph)
        f = nodes[i]
        for j = 1:numrvs(factor_graph)
            rv = nodes[numfactors(factor_graph) + j]
            if has_edge(factor_graph, rv , f)
                A[i, numfactors(factor_graph) + j] = 1
                A[numfactors(factor_graph) + j, i] = 1
            end
        end
    end

    g = graphplot(A,
        curves=false,
        node_weights = 1:length(nodes),
        nodeshape = node_shapes,
        nodecolor=node_colors,
        names = node_names,
        linecolor = :darkgrey,
        fontsize=12,
    )
    display(g)
    sleep(15) 
end