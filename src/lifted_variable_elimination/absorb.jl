function _lifted_absorb_parfactor(pf::Parfactor, prv_name::AbstractString, observed_value, new_name::AbstractString)::Parfactor
    prv_index = _prv_position(pf, prv_name)
    @assert !isnothing(prv_index) "PRV $prv_name does not occur in parfactor $(name(pf))"
    observed_idx = index(range(prvs(pf)[prv_index]), observed_value)
    @assert !isnothing(observed_idx) "observed value $observed_value is not in the range of $prv_name"

    count = _sum_out_count(pf, prv_index)
    output_prvs = [deepcopy(prv) for (idx, prv) in enumerate(prvs(pf)) if idx != prv_index]
    new_potentials = SparseDiscretePotentials()
    for (key, val) in potentials(pf).dict
        key[prv_index] == observed_idx || continue
        new_key = Tuple(key[idx] for idx in eachindex(key) if idx != prv_index)
        new_potentials.dict[new_key] = val^count
    end
    return Parfactor(String(new_name), output_prvs, new_potentials, TopConstraint())
end

function lifted_absorb!(pfg::ParfactorGraph, evidence::AbstractDict{<:AbstractString})
    for (prv_name, observed_value) in evidence
        for pf in collect(_connected_parfactors(pfg, prv_name))
            result = _lifted_absorb_parfactor(pf, prv_name, observed_value, string(name(pf), "_abs_", prv_name))
            rem_parfactor!(pfg, name(pf))
            _add_parfactor_with_edges!(pfg, result)
        end
    end
    _remove_isolated_prvs!(pfg)
    return pfg
end
