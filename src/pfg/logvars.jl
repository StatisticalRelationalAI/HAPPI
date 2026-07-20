export LogVar, name, domain, domain_size

"""
	A Logical Variable.

# Fields
- name: Name of the logical variable
- domain: domain of the logical variable
"""
mutable struct LogVar
	name::String
	domain::Vector

	"""create a logvar with a domain given by dom"""
	LogVar(name::String, dom::Vector) = new(name, dom)
	"""create a logvar with a categorical domain of size d with names lower(name)_i"""
	LogVar(name::String, d::Int) = begin
		dom = [string(lowercase(name)[1], "_", i) for i in 1:d]
		return new(name, dom)
	end
end

"""
	name(lv::LogVar)::String

Return the name of `lv`.
"""
function name(lv::LogVar)::String
	return lv.name
end

"""
	domain(lv::LogVar)::Vector

Return the domain of `lv`.
"""
function domain(lv::LogVar)::Vector
	return lv.domain
end

"""
	domain_size(lv::LogVar)::Int

Return the size of the domain of `lv`.
"""
function domain_size(lv::LogVar)::Int
	return length(lv.domain)
end

function Base.deepcopy(lv::LogVar)::LogVar
	return LogVar(deepcopy(name(lv)), deepcopy(lv.domain))
end
function Base.:(==)(lv1::LogVar, lv2::LogVar)::Bool
	return lv1.name == lv2.name && lv1.domain == lv2.domain
end
function Base.hash(lv::LogVar, h::UInt)::UInt
    return hash(lv.name, hash(lv.domain, h))
end