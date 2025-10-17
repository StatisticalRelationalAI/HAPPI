"""
	construct_fg(db::DataBase, epsilon::Float64)::Tuple{ParfactorGraph, Vector{Query}}

Construct a factor graph from a Database and learn potentials by calculating empirical frequency of configurations
"""
function construct_fg(db::DataBase, epsilon::Float64)::Tuple{ParfactorGraph, Vector{Query}}
	# Step 1: Compute clusters for all entities and add them to the data base
	mappings = compute_clusters!(db, epsilon)
	fj = full_join(db)
	# Step 2: Create graph structure
	pfg = empty_pfg(db, fj)
	# Step 3: Learn parameters
	fg = add_potentials(pfg, db, mappings, fj)
	return fg
end

"""
	learn_pfg!(db::DataBase, epsilon::Float64)::ParfactorGraph

Learn a parfactor graph from a given data base `db`. This includes constructing a FG and apply Color Passing
"""
function learn_pfg!(db::DataBase, epsilon::Float64)::ParfactorGraph
	# construct factor graph
	fg = construct_fg(db, epsilon)

	# apply color passing
	node_colors, factor_colors = advanced_color_passing!(fg, Dict{Factor, Int}(), epsilon)
	pfg, mapping = groups_to_pfg(fg, node_colors, factor_colors)
	return pfg
end

"""
	empty_pfg(db::DataBase, fj::DataFrame = full_join(db))::ParfactorGraph

Create the structure of a parfactor graph from a given data base `db`.
Note that the parfactor graph does not contain any potentials afterwards.
"""
function empty_pfg(db::DataBase, fj::DataFrame = full_join(db))::ParfactorGraph
	pfg = ParfactorGraph()
	# Add nodes
	er = schema(db)
	entity_to_lv = Dict{Entity, LogVar}()
	for entity in entities(er)
		d_size = num_clusters(get_table(db, name(entity)))
		lv = LogVar(
			name(entity),
			[string(lowercase(name(entity)), "_", i) for i in 1:d_size]
		)
		entity_to_lv[entity] = lv
		for attribute in attributes(entity)
			add_prv!(pfg, PRV(name(attribute), range(attribute), [lv]))
		end
	end
	for relationship in relationships(er)
		lvs = [entity_to_lv[e] for e in entities(relationship)]
		add_prv!(pfg, PRV(name(relationship), [true, false], lvs))
	end
	# Add edges
	index = 1
	for (node, parents) in learn_graph_structure(db, fj)
		prvs = [get_prv(pfg, string(parent)) for parent in parents]
		prvs = union(prvs, [get_prv(pfg, string(node))])
		f = Parfactor("f_$index", prvs, [])
		index += 1
		add_parfactor!(pfg, f)
		for prv in prvs
			add_edge!(pfg, prv, f)
		end
	end
	return pfg
end

"""
	learn_graph_structure(db::DataBase, fj::DataFrame = full_join(db))::Dict{Symbol, Vector{Symbol}}

Learn a Bayesian network structure from a given data base `db` and return
a dictionary which maps each node to its parents.
"""
function learn_graph_structure(
	db::DataBase,
	fj::DataFrame = full_join(db)
)::Dict{Symbol, Vector{Symbol}}
	df = fj[!, setdiff(
		names(fj),
		[string(x) for x in union(vcat([get_ids(db, t) for t in table_names(db)]...))]
	)]
	dataframe_to_num!(df, Int)

	params = BayesNets.GreedyHillClimbing(
		BayesNets.ScoreComponentCache(df),
		max_n_parents=6,
		prior=BayesNets.UniformPrior()
	)
	bn = BayesNets.fit(BayesNets.DiscreteBayesNet, df, params)

	# nodes are random variables. Edges are conditional dependecies between random variabeles
	# for each node there is a cpd given that "quantifies the effects of the parents on the node"
	# cpd = conditional probability distributions
	# a -> b: a.target = b
	# returns dict of dependencies e.g. [A => {B,C}]

	return Dict(cpd.target => cpd.parents for cpd in bn.cpds)
end

"""
	add_potentials(pfg::ParfactorGraph, db::DataBase, mappings::Dict, fj::DataFrame = full_join(db))::Dict

Return the ground factor graph with potentials for a given parfactor graph
`pfg` from a given data base `db`.
"""
function add_potentials(
	pfg::ParfactorGraph,
	db::DataBase,
	mappings::Dict,
	fj::DataFrame = full_join(db)
)::FactorGraph
	fg = ground(pfg)

	for pf in parfactors(pfg)
		# For each cluster combination a configuration with potential
		potentials = Dict()
		# All entities (logvars) appearing in the parfactor
		es = collect(logvars(pf))
		# Maps each entity (logvar) to its id (column name)
		ids = Dict(e => get_ids(db, name(e))[1] for e in es)
		# Maps each entity (logvar) to its cluster
		cls = Dict(e => id_to_cluster(get_table(db, name(e)), ids[e]) for e in es)
		# Column names (PRV names) occurring in the parfactor
		cols = [name(prv) for prv in prvs(pf)]

		for row in eachrow(fj)
			# Values in id columns
			# jh: e = Entity = LogVars !!
			# jh: get all id values for all entities from the fulljoin df
			vals = Dict(e => row[id] for (e, id) in ids)
			# Corresponding cluster to values in id columns
			# jh: correspondig clusters to all entities
			cluster = Dict(e => cls[e][val] for (e, val) in vals)
			!haskey(potentials, cluster) && (potentials[cluster] = Dict())

			# Configuration on attribute columns (PRVs in parfactor)
			conf = []
			for col in cols
				lvs = logvars(get_prv(pfg, col))
				if length(lvs) == 1
					push!(conf, mappings[name(lvs[1])][col][row[col]])
				else
					push!(conf, row[col])
				end
			end
			
			!haskey(potentials[cluster], conf) && (potentials[cluster][conf] = 0)
			potentials[cluster][conf] += 1
		end

		for i in 1:length(collect(Iterators.product([domain(lv) for lv in logvars(pf)]...)))
			f = get_factor(fg, string(name(pf), "_", i))
			str_to_lv = Dict(name(lv) => lv for lv in logvars(pf))
			lvs = reduce(union, [split(name(rv), ".")[2:end] for rv in rvs(f)], init=Set())
			key = Dict{LogVar, Int}()
			for lv in lvs
				lv_split = split(lv, "_")
				key[str_to_lv[lv_split[1]]] = parse(Int, lv_split[2])
			end
			f.potentials = Dict(join(k, ",") => Float64(v / nrow(fj)) for (k, v) in potentials[key])
			for c in Iterators.product(map(x -> range(x), rvs(f))...)
				c = join(collect(c), ",")
				!haskey(f.potentials, c) && (f.potentials[c] = 0)
			end
		end
	end
	return fg
end