export Constraint, RConstraint, TopConstraint, logvars, add_lvs!, add_assignment!

abstract type Constraint end

"""
	RConstraint(name::String)

Symbolizes a restriction on a subset of LogVars and/or a restriction on a subset of the cartesian product of the LogVars domains.
When the vector lvs or the assignments are emtpty no restrictions apply.
"""
struct RConstraint <: Constraint
	name::String
	lvs::Vector{LogVar} # empty means no restrictions
	assignments::Set{Tuple} # empty means no restrictions
	RConstraint(name::String) = new(name, Vector{LogVar}(), Set{Tuple}())
	RConstraint(name::String, lvs::Vector{LogVar}, assignments::Set{Tuple}) = new(name, lvs, assignments)
end

"""
	TopConstraint

Symbolizes that no resstrictions apply on the LogVars and its domains
"""
struct TopConstraint <: Constraint
	TopConstraint() = RConstraint("T")
end

"""
	logvars(c::Constraint)

Return the logical variables in the constraint `c`.
"""
function logvars(c::Constraint)
	return c.lvs
end

"""
	add_lvs!(c::Constraint, lvs::Vector{LogVar})

Add the logical variables `lvs` to the constraint `c`.
"""
function add_lvs!(c::Constraint, lvs::Vector{LogVar})
	@assert length(c.assignments) == 0 "The LogVars can only be changed if there are no restrictions on the domain existing"

	for lv in  setdiff(lvs, c.lvs)
		push!(c.lvs, lv)
	end
end

"""
	add_assignment!(c::Constraint, assignment::Tuple)

Add the variable assignment `assignment` to the constraint `c`.
"""
function add_assignment!(c::Constraint, assignment::Tuple)
	@assert length(c.lvs) > 0 "can not add an assignment if there are no restrictions on logvars"
	@assert length(assignment) == length(c.lvs) "the assignment $assignment has to be compatible to the logvars"
	@assert all([assignment[i] in domain(c.lvs[i]) for i in eachindex(c.lvs)])

	if !(assignments in c.assignments)
		push!(c.assignments, assignment)
	end
end

function Base.deepcopy(constr::RConstraint)::RConstraint
	return RConstraint(deepcopy(constr.name), deepcopy(logvars(constr)), deepcopy(constr.assignments))
end
function Base.:(==)(c1::RConstraint, c2::RConstraint)::Bool
	return c1.name == c2.name && c1.lvs == c2.lvs && c1.assignments == c2.assignments
end
function Base.hash(c::RConstraint, h::UInt)::UInt
    return hash(c.name, hash(c.lvs, hash(c.assignments, h)))
end
