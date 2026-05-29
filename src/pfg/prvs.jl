export PRV, name, range, logvars

import Base: range

"""
	Parameterized Random Variable (PRV)

# Fields
- name: name
- range: range of random variable
- logvars: logical variables
"""
mutable struct PRV
	rv::DiscreteRV
	logvars::Vector{LogVar}
	PRV(name::String) = 
		new(DiscreteRV(name), [])
	PRV(name::String, range::FiniteRange) =
		new(DiscreteRV(name, range), [])
	PRV(name::String, range::FiniteRange, lvs::Vector{LogVar}) =
		new(DiscreteRV(name, range), lvs)
end

"""
	name(prv::PRV)::String

Return the name of `prv`.
"""
function name(prv::PRV)::String
	return name(prv.rv)
end

"""
	range(prv::PRV)::FiniteRange

Return the range of `prv`.
"""
function range(prv::PRV)::FiniteRange
	return range(prv.rv)
end

"""
	logvars(prv::PRV)::Vector{LogVar}

Return all logvars of `prv`.
"""
function logvars(prv::PRV)::Vector{LogVar}
	return prv.logvars
end

function Base.deepcopy(prv::PRV)::PRV
	return PRV(
		name(prv),
		deepcopy(range(prv)),
		deepcopy(logvars(prv)),
	)
end

function Base.:(==)(prv1::PRV, prv2::PRV)::Bool
	return prv1.rv == prv2.rv &&
		prv1.logvars == prv2.logvars
end

function Base.hash(prv::PRV, h::UInt)::UInt
    return hash(prv.rv, hash(prv.logvars, h))
end

function Base.show(io::IO, prv::PRV)
	if isempty(logvars(prv)) # Propositional random variable
		print(io, name(prv))
	else
		print(io, string(name(prv), "(", join(logvars(prv), ","), ")"))
	end
end