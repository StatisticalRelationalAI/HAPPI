function _multiply_parfactors(f1::Parfactor, f2::Parfactor, new_name::AbstractString)::Parfactor
    output_prvs = deepcopy(prvs(f1))
    for prv in prvs(f2)
        isnothing(findfirst(existing -> _same_prv(existing, prv), output_prvs)) && push!(output_prvs, deepcopy(prv))
    end

    new_potentials = SparseDiscretePotentials()
    for (key1, val1) in potentials(f1).dict
        for (key2, val2) in potentials(f2).dict
            consistent = true
            for (idx1, prv1) in enumerate(prvs(f1))
                idx2 = findfirst(prv2 -> _same_prv(prv1, prv2), prvs(f2))
                if !isnothing(idx2) && key1[idx1] != key2[idx2]
                    consistent = false
                    break
                end
            end
            !consistent && continue

            new_key_values = Int[]
            for prv in output_prvs
                idx1 = findfirst(prv1 -> _same_prv(prv1, prv), prvs(f1))
                if !isnothing(idx1)
                    push!(new_key_values, key1[idx1])
                else
                    idx2 = findfirst(prv2 -> _same_prv(prv2, prv), prvs(f2))
                    push!(new_key_values, key2[idx2])
                end
            end
            new_key = Tuple(new_key_values)
            new_potentials.dict[new_key] = get(new_potentials.dict, new_key, 0.0) + val1 * val2
        end
    end

    return Parfactor(String(new_name), output_prvs, new_potentials, TopConstraint())
end

function lifted_multiply!(pfg::ParfactorGraph, parfactor_names::Vector{<:AbstractString}, new_name::AbstractString=get_new_factor_name(String.(parfactor_names)))::Parfactor
    @assert length(parfactor_names) >= 2 "lifted_multiply! needs at least two parfactors"
    selected = [get_parfactor(pfg, name) for name in parfactor_names]
    @assert !any(isnothing, selected) "all parfactors must exist in the parfactor graph"
    @assert _can_trivial_lifted_multiply(selected) "lifted_multiply! currently supports only the StaRAI trivial 1-to-1 case; use count-normalised scaling or grounding for non-trivial cases"

    result = deepcopy(selected[1])
    result.name = String(new_name)
    for pf in selected[2:end]
        result = _multiply_parfactors(result, pf, new_name)
    end

    for pf_name in parfactor_names
        rem_parfactor!(pfg, pf_name)
    end
    _add_parfactor_with_edges!(pfg, result)
    _remove_isolated_prvs!(pfg)
    return result
end
