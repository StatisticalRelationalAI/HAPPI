export CRV, counted_logvars, prvs, name, constraint

"""
	Counting Random Variable (CRV)

	Parameterized Random Variable that can count over logicial variables
"""
struct CRV
	name::String
	prvs::Vector{PRV}
	counted_logvars::Set{LogVar} # the bound variables
	constraint::Constraint

	function CRV(name::String, prvs::Vector{PRV}, counted_logvars::Set{LogVar}, constraint::Constraint)
		# assert that all prvs have the same range
		@assert length(prvs) > 0 "A CRV needs at least one PRV"
		@assert length(counted_logvars) > 0 "A CRV needs at least one LogVar which is counted over"
		all_logvars =  Set(Iterators.flatten(logvars.(prvs)))
		@assert all(l -> (l in all_logvars), counted_logvars) "not all counted logvars exist in the prvs"
		@assert all(l -> (l in all_logvars), logvars(constraint)) "not all logvars given in the constraint exist in the prvs"
		for prv in prvs
			@assert range(prv) == range(prvs[1]) "all prvs have to have the same range"
		end

		new(name, prvs, counted_logvars, constraint)
	end
end

function range(crv::CRV)::FiniteRange
	# TODO: consider constraints ?
	lengths_multiplied = 1
	for counted_logvar in counted_logvars(crv)
		lengths_multiplied = lengths_multiplied * length(domain(counted_logvar))
	end
	num_categories = prod(length.(range.(prvs(crv))))
	counted_values = Vector{Vector{Int}}()
	current_counts = zeros(Int, num_categories)

	function collect_counts!(category::Int, remaining::Int)
		if category == num_categories
			current_counts[category] = remaining
			push!(counted_values, copy(current_counts))
			return
		end

		for count in 0:remaining
			current_counts[category] = count
			collect_counts!(category + 1, remaining - count)
		end
	end

	collect_counts!(1, lengths_multiplied)
	return FiniteRange(counted_values)
end

"""
    counted_logvars(crv::CRV)::Set{LogVar}

Return the logvars that `crv` is counting.
"""
function counted_logvars(crv::CRV)::Set{LogVar}
    return crv.counted_logvars
end

"""
    prvs(crv::CRV)::Vector{PRV}

PRVS of the CRV
"""
function prvs(crv::CRV)::Vector{PRV}
    return crv.prvs
end

"""
	name(crv::CRV)::String

name of the CRV
"""
function name(crv::CRV)::String
	return crv.name
end

"""
	constraint(crv::CRV)::Constraint

constraint of the CRV
"""
function constraint(crv::CRV)::Constraint
	return crv.constraint
end

function Base.deepcopy(crv::CRV)::CRV
	return CRV(deepcopy(name(crv)), deepcopy(crv.prvs), deepcopy(crv.counted_logvars), deepcopy(crv.constraint))
end
function Base.:(==)(crv1::CRV, crv2::CRV)::Bool
    return crv1.name == crv2.name && crv1.prvs == crv2.prvs && crv1.counted_logvars == crv2.counted_logvars && crv1.constraint == crv2.constraint
end
function Base.hash(crv::CRV, h::UInt)::UInt
    return hash(crv.name, hash(crv.prvs, hash(crv.counted_logvars, hash(crv.constraint, h))))
end
