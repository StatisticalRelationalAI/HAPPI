function _lifted_sum_out_parfactor(pf::Parfactor, prv_name::AbstractString, new_name::AbstractString)::Parfactor
    prv_index = _prv_position(pf, prv_name)
    @assert !isnothing(prv_index) "PRV $prv_name does not occur in parfactor $(name(pf))"
    count = _sum_out_count(pf, prv_index)
    output_prvs = [deepcopy(prv) for (idx, prv) in enumerate(prvs(pf)) if idx != prv_index]
    new_potentials = SparseDiscretePotentials()

    for (key, val) in potentials(pf).dict
        new_key = Tuple(key[idx] for idx in eachindex(key) if idx != prv_index)
        new_potentials.dict[new_key] = get(new_potentials.dict, new_key, 0.0) + val
    end
    if count != 1
        for (key, val) in new_potentials.dict
            new_potentials.dict[key] = val^count
        end
    end

    return Parfactor(String(new_name), output_prvs, new_potentials, TopConstraint())
end

function lifted_sum_out!(pfg::ParfactorGraph, prv_name::AbstractString, new_name::AbstractString=string("sumout_", prv_name))::Parfactor
    connected = _connected_parfactors(pfg, prv_name)
    @assert length(connected) == 1 "lifted_sum_out! requires $prv_name to occur in exactly one parfactor"
    pf = only(connected)
    @assert _can_lifted_sum_out(pfg, prv_name) "lifted_sum_out! requires $prv_name to contain all logical variables of parfactor $(name(pf))"
    result = _lifted_sum_out_parfactor(pf, prv_name, new_name)
    rem_parfactor!(pfg, name(pf))
    _add_parfactor_with_edges!(pfg, result)
    _remove_isolated_prvs!(pfg)
    return result
end
