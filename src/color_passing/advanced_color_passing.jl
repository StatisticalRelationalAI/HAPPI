"""
	advanced_color_passing!(fg::FactorGraph, factor_colors = Dict{Factor, Int}(), epsilon::Float64 = 0.0)::Tuple{Dict{RandVar, Int}, Dict{Factor, Int}, Dict{Factor, Vector{DiscreteRV}}, Dict{Factor, Dict{Set, Dict}}}

Apply commutative color passing to a given factor graph `fg`.
Use `epsilon` as the maximum allowed difference between two potentials to be
considered identical.
Return a tuple of four dictionaries, the first mapping each random variable
to a group of random variables, the second mapping each factor to a group
of factors, the third mapping each factor to a cache of commutative arguments,
and the fourth mapping each factor to a cache of histograms.

## Examples
```jldoctest
julia> fg = FactorGraph();
julia> nc, fc, com_cache, h_cache = advanced_color_passing!(fg)
```
"""
function advanced_color_passing!(
	fg::FactorGraph,
	factor_colors = Dict{Factor, Int}(),
	epsilon::Float64 = 0.0
)::Tuple{Dict{RandVar, Int}, Dict{Factor, Int}, Dict{Factor, Vector{DiscreteRV}}, Dict{Factor, Dict{Set, Dict}}}
	node_colors = Dict{RandVar, Int}()
	hist_cache = Dict{Factor, Dict{Set, Dict}}() # Cache for histograms
	commutative_args_cache = Dict{Factor, Vector{DiscreteRV}}()

	# phase 1+2 (without run ACP)
	initcolors_ccp!(node_colors, factor_colors, fg, hist_cache, epsilon)

	# from here ACP
	# advances color passing (run ACP) 
	# f_signatures is the current color configuration of factor
	while true # until grouping does not change
		changed = false
		f_signatures = Dict{Factor, Vector{Int}}()
		for f in factors(fg)
			f_signatures[f] = []
			for node in rvs(f)
				push!(f_signatures[f], node_colors[node])
			end
			push!(f_signatures[f], factor_colors[f])
		end

		changed |= assigncolors_ccp!(factor_colors, f_signatures, fg, hist_cache)

		rv_signatures = Dict{RandVar, Vector{Tuple{Int,Int}}}()
		for node in rvs(fg)
			rv_signatures[node] = []
			for f in edges(fg, node)
				## vvv improvement of advanced color passing
				# check if arguments of factor are commutative
				if !haskey(commutative_args_cache, f)
					commutative_args_cache[f] = commutative_args(f, fg, hist_cache, epsilon)
				end
				if node in commutative_args_cache[f]
					push!(rv_signatures[node], (factor_colors[f], 0))
				else
					push!(rv_signatures[node], (factor_colors[f], rvpos(f, node)))
				end
				## ^^^ improvement of advanced color passing
			end
			sort!(rv_signatures[node])
			push!(rv_signatures[node], (node_colors[node], 0))
		end

		changed |= assigncolors_ccp!(node_colors, rv_signatures, fg)

		!changed && break
	end

	return node_colors, factor_colors, commutative_args_cache, hist_cache
end

"""
	initcolors_ccp!(node_colors::Dict{RandVar, Int}, factor_colors::Dict{Factor, Int}, fg::FactorGraph, hist_cache::Dict{Factor, Dict{Set, Dict}}, epsilon::Float64 = 0.0)

Initialize the color dictionaries `node_colors` and `factor_colors` for the
factor graph `fg`.
"""
# phase 1 + 2 (without run ACP)
function initcolors_ccp!(
	node_colors::Dict{RandVar, Int},
	factor_colors::Dict{Factor, Int},
	fg::FactorGraph,
	hist_cache::Dict{Factor, Dict{Set, Dict}},
	epsilon::Float64 = 0.0
)
	assigncolors_ccp!(node_colors, Dict{RandVar, Vector{Tuple{Int, Int}}}(), fg)
	assigncolors_ccp!(factor_colors, Dict{Factor, Vector{Int}}(), fg, hist_cache, epsilon)
end

"""
	assigncolors_ccp!(node_colors::Dict{RandVar, Int}, rv_signatures::Dict{RandVar, Vector{Tuple{Int, Int}}}, fg::FactorGraph)::Bool

Re-assign colors to the random variables in `fg` based on the signatures
`rv_signatures`.
"""
function assigncolors_ccp!(
	node_colors::Dict{RandVar, Int},
	rv_signatures::Dict{RandVar, Vector{Tuple{Int, Int}}},
	fg::FactorGraph
)::Bool
	colors = Dict()
	current_color = 0
	changed = false
	for rv in rvs(fg)
		key = isempty(rv_signatures) ? (range(rv), evidence(rv)) : rv_signatures[rv]
		if !haskey(colors, key)
			colors[key] = current_color
			current_color += 1
		end
		if haskey(node_colors, rv) && node_colors[rv] != colors[key]
			changed = true
		end
		node_colors[rv] = colors[key]
	end
	return changed
end

"""
	assigncolors_ccp!(factor_colors::Dict{Factor, Int}, f_signatures::Dict{Factor, Vector{Int}}, fg::FactorGraph, hist_cache::Dict{Factor, Dict{Set, Dict}}, epsilon::Float64 = 0.0)::Bool

Re-assign colors to the factors in `fg` based on the signatures `f_signatures`.
"""
# belongs to phase 1 + 2 (without acp): ll. 1-14
function assigncolors_ccp!(
	factor_colors::Dict{Factor, Int},
	f_signatures::Dict{Factor, Vector{Int}},
	fg::FactorGraph,
	hist_cache::Dict{Factor, Dict{Set, Dict}},
	epsilon::Float64 = 0.0
)::Bool
	colors = Dict()
	current_color = numrvs(fg)
	changed = false
	key = nothing

	if isempty(f_signatures) # Signatures only empty during init
		groups = Set{Set{Factor}}()
		# line 1
		initial_group = Set{Factor}([first(factors(fg))]) 
		push!(groups, initial_group)
		# line 2
		for f in setdiff(factors(fg), initial_group)
			# line 3
			candidates = Set{Set{Factor}}()
			# line 4
			for g in groups
				# line 5
				# check for epsilon-equality of factors
				# for performance reasons it is first checked if histograms are equal (incorporating epsilon tolerance)
				# then potentials (with permutations) are checked for eps-equivalence
				success = true
				for f2 in g
					if !has_same_arg_types(f, f2)
						success = false
						break
					end
					if !haskey(hist_cache, f)
						hist_cache[f] = Dict()
						hist_cache[f][Set(rvs(f))] = buildhistograms(f, rvs(f))
					end
					h1 = hist_cache[f][Set(rvs(f))]
					if !haskey(hist_cache, f2)
						hist_cache[f2] = Dict()
						hist_cache[f2][Set(rvs(f2))] = buildhistograms(f2, rvs(f2))
					end
					h2 = hist_cache[f2][Set(rvs(f2))]
					if !are_histograms_equal(h1, h2, epsilon)
						success = false
						break
					else # Only do the complex check if histogram check passed
						if !are_potentials_eps_equal(f, f2, epsilon)
							success = false
							break
						end
					end
				end
				# line 6
				success && push!(candidates, g)
			end
			# line 10
			if isempty(candidates)
				# line 11
				push!(groups, Set{Factor}([f]))
			# line 7
			else
				# line 9 (best_candidates() = line 8)
				push!(best_candidate(candidates, f), f)
			end
		end

		# phase 2 (without run ACP): ll. 12-14
		for (idx, g) in enumerate(groups)
			for f in g
				factor_colors[f] = idx
			end
		end
	else
	## vvv assigncolors_cp original implementation from color_passing
	# some init code for signatures ?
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
	end

	return changed
	## ^^^original implementation from color_passing
end

"""
	best_candidate(candidates::Set{Set{Factor}}, f::Factor)::Set{Factor}

Return the best candidate group from `candidates` for the factor `f`.
The best candidate group is the group with the minimal error between
its members and `f`.
"""
# line 8, returns G_j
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
# used in line 8 (equation 4)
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