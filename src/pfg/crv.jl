struct CRV
	prv::PRV
	counted_over::Vector{LogVar}
    counted_in::Vector{}

    # überlegen
    CRV()
	PRV(name::String) = 
		new(DiscreteRV(name), [])
	PRV(name::String, range::FiniteRange) =
		new(DiscreteRV(name, range), [])
	PRV(name::String, range::FiniteRange, lvs::Vector{LogVar}) =
		new(DiscreteRV(name, range), lvs)
end

"""
    counted_over(prv::PRV)::Union{LogVar, Nothing}

Return the logvar that `prv` is counted over, or `nothing` if it is not
counted over any logvar.
"""
function counted_over(prv::PRV)::Union{LogVar, Nothing}
    return prv.counted_over
end

"""
    counted_in(prv::PRV)::Vector

Return the parfactors in which `prv` appears count converted.
"""
function counted_in(prv::PRV)::Vector
    return prv.counted_in
end
