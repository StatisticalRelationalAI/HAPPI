export Query

"""
	Query

Struct to represent a simple query.
"""
struct Query
	query_var::AbstractString
	evidence::Dict{AbstractString, Any}
	Query(q::AbstractString) = new(q, Dict())
	Query(q::AbstractString, e::Dict) = new(q, e)
end

"""
	Base.show(io::IO, q::Query)

Show the query `q` on `io`.
"""
function Base.show(io::IO, q::Query)
	y = q.query_var
	x = join([string(k, "=", v) for (k, v) in q.evidence], ",")
	print(io, isempty(x) ? "P($y)" : "P($y | $x)")
end