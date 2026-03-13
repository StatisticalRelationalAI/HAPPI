export full_join

"""
	full_join(db::DataBase)::DataFrame

Compute the full join of all tables in a given data base `db`.
"""
function full_join(db::DataBase)::DataFrame
	df = DataFrame()
	for rel in relational_path(schema(db))
		@assert length(entities(rel)) == 2
		e1, e2 = entities(rel)
		cp = cross_product(db, name(e1), name(e2), name(rel))
		id1, id2 = get_ids(db, name(e1))[1], get_ids(db, name(e2))[1]
		t1, t2 = get_table(db, name(e1)), get_table(db, name(e2))
		if isempty(df)
			df = t1[!, filter(x -> x != string(:cluster), names(t1))]
		end
		t2 = t2[!, filter(x -> x != string(:cluster), names(t2))]
		df = innerjoin(df, cp, on = id1 => id1)
		df = innerjoin(df, t2, on = id2 => id2)
	end
	return df
end

"""
	relational_path(schema::Schema)::Vector{Relationship}

Return a relational path, i.e., relationships ordered such that they have
overlapping entities, through a given schema `schema`.
"""
function relational_path(schema::Schema)::Vector{Relationship}
	relations = [r for r in relationships(schema)]
	isempty(relations) && return []

	path = [pop!(relations)]
	while !isempty(relations)
		found = false
		for (index, r) in enumerate(relations)
			if !isempty(intersect(entities(r), entities(last(path))))
				if contains(entities(r), entities(last(path))[2])
					push!(path, popat!(relations, index))
				else
					insert!(path, length(path), popat!(relations, index))
				end
				found = true
				break
			end
		end
		!found && error("No connected relational path found.")
	end
	return path
end

"""
	cross_product(db::DataBase, t1::String, t2::String, rel::String)::DataFrame

Compute the cross product of two tables `t1` and `t2` in a given data base `db`
and add a column named `rel` to the resulting data frame which indicates
whether the corresponding rows are in the relationship `rel`.
"""
function cross_product(db::DataBase, t1::String, t2::String, rel::String)::DataFrame
	@assert length(get_ids(db, t1)) == 1 && length(get_ids(db, t2)) == 1
	id1 = get_ids(db, t1)[1]
	id2 = get_ids(db, t2)[1]
	@assert get_ids(db, rel) == [id1, id2] || get_ids(db, rel) == [id2, id1]
	cp = crossjoin(get_table(db, t1)[!, [id1]], get_table(db, t2)[!, [id2]])
	cp[!, Symbol(rel)] = falses(nrow(cp))
	for (index, row) in enumerate(eachrow(cp))
		tmp = filter(id1 => x -> x == row[id1], get_table(db, rel))
		tmp = filter(id2 => x -> x == row[id2], tmp)
		cp[index, Symbol(rel)] = !isempty(tmp)
	end
	return cp
end