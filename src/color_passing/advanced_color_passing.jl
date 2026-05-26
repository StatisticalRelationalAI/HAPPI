export ColorPassingResult, advanced_color_passing!

"""
This is the Result of Color Passing: A grouping for the random variabels and for the factors
# Fields
- rvs_colors: contains assignment of group id (color) to each random variable
- factor_colors: contains assignment of group id (color) to each factor
"""
struct ColorPassingResult
    rvs_colors::Dict{DiscreteRV,Int}
    factor_colors::Dict{Factor,Int}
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
    factor_colors::Union{Nothing, Dict{Factor,Int}}=nothing,
    evidence::Dict{String, Any}=Dict{String, Any}(),
    epsilon::Float64=0.0
)::Tuple{ColorPassingResult,FactorGraphCache}
    fgc = FactorGraphCache(epsilon)

    # l. 1 [Color Passing Revised: Lifted Model Construction with Commutative Factors, Luttermann et. al]
    # initalize node colors
    rvs_colors = Dict{DiscreteRV,Int}()
    assigncolors_ccp!(rvs_colors, Dict{DiscreteRV,Vector{Tuple{Int,Int}}}(), evidence, fg)

    # l. 2 initialize factor colors (REARRANGE arguments is not done here)
    if factor_colors === nothing
        # print("originally init factor_colors for ACP")
        factor_colors = initalize_factor_colors_eps_acp(fg, fgc, epsilon)
    end

    print("after init  ", factor_colors, " # ", rvs_colors, "\n")

    # l. 3 (as long as grouping does not change)
    while true
        changed = false

        # ll. 4-9 send colors from factors to rvs (f_signatures is the current color configuration of factor)
        f_signatures = Dict{Factor,Vector{Int}}()
        # factor signature is a vector e.g. [1,5,2,6, 7] where the first numbers are the colors of the rvs and the last one is the color of the factor
        for f in factors(fg)
            # append color of node to the signature in order of the appearance in the factor
            f_signatures[f] = []
            for node in rvs(f)
                push!(f_signatures[f], rvs_colors[node])
            end
            push!(f_signatures[f], factor_colors[f])
        end

        # ll. 10-12 group factors together with the same signature and set a unique color
        changed |= assigncolors_ccp!(factor_colors, f_signatures, fg)

        print("rvs to factor ", factor_colors, " # ", rvs_colors, "\n")

        # ll. 13-21 send colors back from rvs to factors
        rv_signatures = Dict{DiscreteRV,Vector{Tuple{Int,Int}}}()
        for node in rvs(fg)
            rv_signatures[node] = []
            for f in connected_factors(fg, node)
                # difference to [Counting Belief Proopagation, Kersting et. al  (Color Passing)]: also consider commutativity
                # l. 16
                if is_rv_commutative(fg, fgc, f, node)
                    push!(rv_signatures[node], (factor_colors[f], 0))
                else
                    push!(rv_signatures[node], (factor_colors[f], rvpos(f, name(node))))
                end
            end
            # l. 20 sort signatures according to the color
            sort!(rv_signatures[node]) # e.g. sort!([(4, 2), (5, 0)]) first the first element of the tuple is used for comparisson, if they are equal the second one is used
            push!(rv_signatures[node], (rvs_colors[node], 0))
        end
        print("# ", rv_signatures, "\n\n")

        # ll. 22-24 group rvs together with the same signature and set a unique color
        changed |= assigncolors_ccp!(rvs_colors, rv_signatures, evidence, fg)

        print("factor to rvs ", factor_colors, " # ", rvs_colors, "\n")

        !changed && break
    end

    return ColorPassingResult(rvs_colors, copy(factor_colors)), fgc
end

"""
    initalize_factor_colors!(fg::FactorGraph, fgc::FactorGraphCache, grouping::Dict{Factor,Int})
    
    Initalize Colors like in [Approximate Lifted Model Construction, Luttermann et. al]
"""
function initalize_factor_colors_eps_acp(fg::FactorGraph, fgc::FactorGraphCache, epsilon::Float64)::Dict{Factor, Int}
    groups = Set{Set{Factor}}()

    # l.1 [Approximate Lifted Model Construction, Luttermann et. al]
    initial_group = Set{Factor}([first(factors(fg))])
    push!(groups, initial_group)

    # ll. 2-11 find groups of eps-equivalent factors
    # iterate all factors that are not yet in the group and put them in the right group
    for f in setdiff(factors(fg), initial_group)
        # l. 3 potential candidate group where factor can be added to
        candidates = Set{Set{Factor}}()

        # ll. 4-6
        for g in groups
            # l. 5 check for all groups if the factor is eps-equivalent to all other factors (eps-equiv. not transitive !)
            for f2 in g
                # l. 6 add group to candidates
                if factors_are_eps_equivalent(fgc, f, f2, epsilon)
                    push!(candidates, g)
                end
            end
        end

        # l. 7 (candidate set not empty)
        if !isempty(candidates)
            # candidate group is group with minimized MSE (computed before already)
            push!(best_candidate(candidates, f), f)
            # l. 10 add new group with factor inside
        else
            push!(groups, Set{Factor}([f]))
        end
    end

    # ll. 12-14 assign colors to factors
    factor_colors = Dict{Factor, Int}()
    for (idx, g) in enumerate(groups)
        for f in g
            factor_colors[f] = idx
        end
    end

    # assert that all factors have a color
	@assert all(f ->(haskey(factor_colors, f)), factors(fg)) "not all factors have a color assigned"
    return factor_colors
end

# assign randomvar color
"""
	assigncolors_ccp!(node_colors::Dict{DiscreteRV, Int}, rv_signatures::Dict{DiscreteRV, Vector{Tuple{Int, Int}}}, fg::FactorGraph)::Bool

Re-assign colors to the random variables in `fg` based on the signatures `rv_signatures`.
Original like [Counting Belief Proopagation, Kersting et. al  (Color Passing)]
"""
function assigncolors_ccp!(
    node_colors::Dict{DiscreteRV,Int},
    rv_signatures::Dict{DiscreteRV,Vector{Tuple{Int,Int}}},
    evidence::Dict{String, Any},
    fg::FactorGraph
)::Bool
    colors = Dict()
    current_color = 0
    changed = false
    for rv in rvs(fg)
        rv_evidence = haskey(evidence, name(rv)) ? evidence[name(rv)] : nothing
        key = isempty(rv_signatures) ? (range(rv), rv_evidence) : rv_signatures[rv] # only during init the key should be (range, evidence) else e.g. [(4, 2), (5, 0), (0, 0)]
        # also the position of the arguemnt is used here in the key. To assign the same color, the arguments position thus also have to match
        if !haskey(colors, key)
            colors[key] = current_color
            current_color += 1
        end
        # check if color of rv has changed
        if haskey(node_colors, rv) && node_colors[rv] != colors[key]
            changed = true
        end
        node_colors[rv] = colors[key]
    end
    return changed
end

# assign factor color
"""
	assigncolors_ccp!(factor_colors::Dict{Factor, Int}, f_signatures::Dict{Factor, Vector{Int}}, fg::FactorGraph, hist_cache::Dict{Factor, Dict{Set, Dict}}, epsilon::Float64 = 0.0)::Bool

Re-assign colors to the factors in `fg` based on the signatures `f_signatures`.
Original like [Counting Belief Proopagation, Kersting et. al  (Color Passing)]
"""
function assigncolors_ccp!(
    factor_colors::Dict{Factor,Int},
    f_signatures::Dict{Factor,Vector{Int}},
    fg::FactorGraph,
)::Bool
    colors = Dict()
    current_color = numrvs(fg)
    changed = false
    key = nothing

    for f in factors(fg)
        key = f_signatures[f]
        if !haskey(colors, key)
            colors[key] = current_color
            current_color += 1
        end
        if haskey(factor_colors, f) && factor_colors[f] != colors[key]
            changed = true
        end
        factor_colors[f] = colors[key]
    end

    return changed
end

"""
	best_candidate(candidates::Set{Set{Factor}}, f::Factor)::Set{Factor}

Return the best candidate group from `candidates` for the factor `f`.
The best candidate group is the group with the minimal error between
its members and `f`.
"""
function best_candidate(candidates::Set{Set{Factor}}, f::Factor)::Set{Factor}
	if length(candidates) == 1
		return first(candidates)
	end

	errors = Dict{Set{Factor}, Float64}()
	for g in candidates
		errors[g] = 0.0
		for f2 in g
			errors[g] += f_error(f, f2)
		end
	end

	return argmin(errors)
end

"""
	f_error(f1::Factor, f2::Factor)::Float64

Compute the error between `f1` and `f2`, where the error
is defined as ``Err(f_1, f_2) = \\sum_{c} (f_1(c) - f_2(c))^2.``
"""
function f_error(f1::Factor, f2::Factor)::Float64
	@assert length(rvs(f1)) == length(rvs(f2))

	# Note: Currently only for Boolean RVs
	@assert all(x -> range(x) == [true, false] || range(x) == [false, true], rvs(f1))
	@assert all(x -> range(x) == [true, false] || range(x) == [false, true], rvs(f2))

	err = 0.0
	# c = configuration
	for (c, p) in potentials(f1)
		err += (p - potential(f2, c))^2
	end

	return err
end

"""
	all_in_epsilon_range(values::Multiset, epsilon::Float64)::Bool

Check whether all values of the multiset `values` are within an epsilon range
of the median value.
"""
function all_in_epsilon_range(values::Multiset, epsilon::Float64)::Bool
	median_value = median(values)
	return all(x -> is_equal_epsilon(median_value, x, epsilon), values)
end