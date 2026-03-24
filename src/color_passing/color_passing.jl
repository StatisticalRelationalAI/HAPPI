export color_passing

"""
	color_passing(fg::FactorGraph, node_colors = Dict{RandVar, Int}(), factor_colors = Dict{Factor, Int}())::Tuple{Dict{RandVar, Int}, Dict{Factor, Int}}

Apply the color passing algorithm introduced by Kersting et al. (2009) to a
given factor graph `fg`.
Return a tuple of two dictionaries, the first mapping each random variable
to a group of random variables and the second mapping each factor to a group
of factors.

## References
K. Kersting, B. Ahmadi, and S. Natarajan.
Counting belief propagation.
UAI, 2009.

## Examples
```jldoctest
julia> fg = FactorGraph();
julia> nc, fc = color_passing(fg)
```
"""

# Tuple{Dict{RandVar, Int}, Dict{Factor, Int}}
function color_passing(
	fg::FactorGraph,
	node_colors = Dict{RandVar, Int}(),
	factor_colors = Dict{Factor, Int}()
)::ColorPassingResult
	# line 1: compute initial clusters (Kersting et al. Algorithm 1)
	initcolors_cp!(node_colors, factor_colors, fg)

	while true
		changed = false
		# ll. 2-7: send colors step: f_signatures contains the colors a factor receives and its own color
		f_signatures = Dict{Factor, Vector{Int}}()
		for f in factors(fg) 
			f_signatures[f] = []
			for node in rvs(f) # iterates in order of the argument list
				push!(f_signatures[f], node_colors[node])
			end
			push!(f_signatures[f], factor_colors[f])
		end

		# line 8+9: assign color to each unique cluster
		changed |= assigncolors_cp!(factor_colors, f_signatures, fg)

		# ll. 11-15: rvs receive colors from factors and append its own color at position 0 (rvs argument list index starts at 1)
		# the received colors of the factors are stored with their position in the argument list of the randvar
		rv_signatures = Dict{RandVar, Vector{Tuple{Int,Int}}}()
		for node in rvs(fg)
			rv_signatures[node] = []
			for f in edges(fg, node)
				push!(rv_signatures[node], (factor_colors[f], rvpos(f, node)))
			end
			# first sorted after color, then after agument list position
			sort!(rv_signatures[node])
			push!(rv_signatures[node], (node_colors[node], 0))
		end

		# line 16+17: assign color to each unique cluster
		changed |= assigncolors_cp!(node_colors, rv_signatures, fg)

		!changed && break
	end

	# return node_colors, factor_colors
	return ColorPassingResult(node_colors, copy(factor_colors))
end

# following init see line 1
"""
	initcolors_cp!(node_colors::Dict{RandVar, Int}, factor_colors::Dict{Factor, Int}, fg::FactorGraph)

Initialize the color dictionaries `node_colors` and `factor_colors` for the
factor graph `fg`.
"""
function initcolors_cp!(
	node_colors::Dict{RandVar, Int},
	factor_colors::Dict{Factor, Int},
	fg::FactorGraph
)
	assigncolors_cp!(node_colors, Dict{RandVar, Vector{Tuple{Int, Int}}}(), fg)
	assigncolors_cp!(factor_colors, Dict{Factor, Vector{Int}}(), fg)
end

"""
	assigncolors_cp!(node_colors::Dict{RandVar, Int}, rv_signatures::Dict{RandVar, Vector{Tuple{Int, Int}}}, fg::FactorGraph)::Bool

Re-assign colors to the random variables in `fg` based on the signatures
`rv_signatures`.
"""
function assigncolors_cp!(
	node_colors::Dict{RandVar, Int},
	rv_signatures::Dict{RandVar, Vector{Tuple{Int, Int}}},
	evidence::Dict{String, Any},
	fg::FactorGraph
)::Bool
	colors = Dict()
	current_color = 0
	changed = false
	# random variables with the same signatures / (range and evidence at init) get assigned the same color, else the color is differing
	for rv in rvs(fg)
		# range(rv): the possible realisations of that random variable
		# when rv doesnt have a signature (eg. at init): cluster by (range, evidence) tuple
		# same range and evidence => same solor
		rv_evidence = evidence[name(rv)] ? haskey(evidence, name(rv)) : nothing
		key = isempty(rv_signatures) ? (range(rv), rv_evidence) : rv_signatures[rv]
		if !haskey(colors, key)
			colors[key] = current_color
			current_color += 1
		end
		# update the color in the node_colors dict if it is different now
		if haskey(node_colors, rv) && node_colors[rv] != colors[key]
			changed = true
		end
		node_colors[rv] = colors[key]
	end
	return changed
end

"""
	assigncolors_cp!(factor_colors::Dict{Factor, Int}, f_signatures::Dict{Factor, Vector{Int}}, fg::FactorGraph)::Bool

Re-assign colors to the factors in `fg` based on the signatures `f_signatures`.
"""
function assigncolors_cp!(
	factor_colors::Dict{Factor, Int},
	f_signatures::Dict{Factor, Vector{Int}},
	fg::FactorGraph
)::Bool
	colors = Dict()
	current_color = numrvs(fg) # use different color for factors (rv colors from 0 - numrvs)
	changed = false
	for f in factors(fg)
		# at init use potentials to cluster factors
		key = isempty(f_signatures) ? potentials(f) : f_signatures[f]
		if !haskey(colors, key)
			colors[key] = current_color
			current_color += 1
		end
		# update the color in the factor_colors dict if it is different now
		if haskey(factor_colors, f) && factor_colors[f] != colors[key]
			changed = true
		end
		factor_colors[f] = colors[key]
	end
	return changed
end