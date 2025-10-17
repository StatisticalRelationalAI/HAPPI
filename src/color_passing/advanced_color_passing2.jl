"""
This is the Result of Color Passing: A grouping for the random variabels and for the factors
# Fields
- node_colors: contains assignment of group id (color) to each random variable
- factor_colors: contains assignment of group id (color) to each factor
"""
struct ColorPassingResult
    node_colors::Dict{RandVar,Int}
    factor_colors::Dict{Factor,Int}
end

"""
This is the Result of Advanced Color Passing with additionally cached values
# Fields
- color_passing_result: grouping for the random variabels and for the factors
- commutative_args_cache: contains a vector of random variables that are commutative in a factor
- hist_cache: contains computed histograms (the inner dict) for several subset of arguments (the set) for each factor
"""
struct AdvancedColorPassingResult
    color_passing_result::ColorPassingResult
    commutative_args_cache::Dict{Factor,Vector{DiscreteRV}}
    hist_cache::Dict{Factor,Dict{Set,Dict}}
end

"""
	advanced_color_passing!(fg::FactorGraph, factor_colors = Dict{Factor, Int}(), epsilon::Float64 = 0.0)::AdvancedColorPassingResult

Apply commutative color passing to a given factor graph `fg`.
Use `epsilon` as the maximum allowed difference between two potentials to be
considered identical.
Return an AdvancedColorPassingResult

## Examples
```jldoctest
julia> fg = FactorGraph();
julia> acp_result = advanced_color_passing!(fg)
```
"""
function advanced_color_passing!(
    fg::FactorGraph,
    init_factor_colors::Dict{Factor,Int},
    init_randvar_colors::Dict{RandVar, Int},
    epsilon::Float64=0.0
)::AdvancedColorPassingResult
    result = AdvancedColorPassingResult(
        ColorPassingResult(copy(init_randvar_colors), copy(init_factor_colors)),
        Dict{Factor, Vector{DiscreteRV}}(),
        Dict{Factor, Dict{Set, Dict}}()
    )

    return result
end

function init_factor_colors()
    print("lol")
end

function init_randvar_colors()
    print("lol")
end