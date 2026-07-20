export dataframe_to_array, dataframe_to_num!, df_col_range

IntOrFloatType = Union{Type{Int}, Type{Float64}}

"""
	dataframe_to_array(df::DataFrame)::Matrix

Convert a data frame `df` to an array (matrix).
"""
function dataframe_to_array(df::DataFrame)::Matrix
	return Matrix(df)
end

"""
	dataframe_to_num!(df::DataFrame, type::IntOrFloatType, id::Symbol = :id)::Dict

Convert all columns of `df` except for the column `id` to the given type `type`
(one of `Int` or `Float64`).
Return a dictionary that maps each row to a dictionary mapping all numeric
values in that row to their original values.
"""
function dataframe_to_num!(df::DataFrame, type::IntOrFloatType, id::Symbol = :id)::Dict
	mappings = Dict()
	for col in setdiff(names(df), [string(id)])
		if typeof(col) != type
			col_to_num!(df, col, type, mappings)
		end
	end
	return mappings
end

"""
	col_to_num!(df::DataFrame, col::AbstractString, type::IntOrFloatType, m::Dict)

Convert a column `col` of a data frame `df` to the given type `type` (one of
`Int` or `Float64`).
The dictionary `m` is used to store the mappings of the new numeric values to
the original values.
"""
function col_to_num!(df::DataFrame, col::AbstractString, type::IntOrFloatType, m::Dict)
	unique_values = sort(unique(df[!, col]))
	mappings = Dict(unique_values .=> convert.(type, 1:length(unique_values)))
	m[col] = Dict(val => key for (key, val) in mappings)
	df[!, col] = map(x -> mappings[x], df[!, col])
end

"""
	df_col_range(df::DataFrame, col::AbstractString)::Vector{Any}

Return the range (i.e., the possible values) of a column `col` in a data frame
`df`.
"""
function df_col_range(df::DataFrame, col::AbstractString)::Vector{Any}
	return unique(df[!, col])
end