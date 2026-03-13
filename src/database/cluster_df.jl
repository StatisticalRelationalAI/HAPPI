export compute_clusters!

"""
	compute_clusters!(db::DataBase, epsilon::Float64)::Dict

Compute clusters for all entities in a given data base `db` and add them
to the corresponding tables in `db`.
For clustering, non-numeric columns are converted to numeric columns.
Return a dictionary containing for each table the mappings of numeric values
to their original values for each column in that table.
"""
function compute_clusters!(db::DataBase, epsilon::Float64)::Dict
	er = schema(db)
	mappings = Dict()
	for e in entities(er)
		df = get_table(db, name(e))
		@assert length(get_ids(db, name(e))) == 1
		id = get_ids(db, name(e))[1]
		# DBSCAN requires floating point values
		mappings[name(e)] = dataframe_to_num!(df, Float64, id)
		add_clusters!(df, id, epsilon)
	end
	return mappings
end

"""
	add_clusters!(df::DataFrame, id::Symbol = :id, epsilon::Float64 = 0.05)

Add clusters to a given data frame `df` using the DBSCAN algorithm with the
given radius `epsilon`.
Objects in the data frame are identified by the column `id`.
The clusters are added in a new column named `cluster`, so make sure that
there is no column named `cluster` in the data frame as it will be overwritten.
"""
function add_clusters!(df::DataFrame, id::Symbol = :id, epsilon::Float64 = 0.05)
	df_input = df[:, setdiff(names(df), [string(id)])]

	if isempty(df_input)
		df[!, :cluster] = [i for i in 1:nrow(df)]
		return
	end

	points = transpose(dataframe_to_array(df_input))
	result = dbscan(Matrix(points), epsilon)
	df[!, :cluster] = result.assignments
end

"""
	clusters(df::DataFrame)

Return the clusters of a given data frame `df` as a vector of integers.
"""
function clusters(df::DataFrame)::Vector{Int}
	if !(string(:cluster) in names(df))
		return Vector{Int}()
	end
	return unique(df[!, :cluster])
end

"""
	cluster_to_ids(df::DataFrame, id::Symbol)::Dict{Int, Vector{String}}

Return a dictionary which maps each cluster of a given data frame `df` to the
IDs of the objects in that cluster.
"""
function cluster_to_ids(df::DataFrame, id::Symbol)::Dict{Int, Vector{String}}
	d = Dict{Int, Vector{String}}()
	for row in eachrow(df)
		!haskey(d, row[:cluster]) && (d[row.cluster] = Vector{String}())
		push!(d[row[:cluster]], row[id])
	end
	return d
end

"""
	id_to_cluster(df::DataFrame, id::Symbol)::Dict{String, Int}

Return a dictionary which maps each ID of a given data frame `df` to the
cluster of that object.
"""
function id_to_cluster(df::DataFrame, id::Symbol)::Dict{String, Int}
	d = Dict{String, Int}()
	for row in eachrow(df)
		d[row[id]] = row[:cluster]
	end
	return d
end

"""
	num_clusters(df::DataFrame)::Int

Return the number of unique clusters of a given data frame `df`.
"""
function num_clusters(df::DataFrame)::Int
	return length(unique(clusters(df)))
end