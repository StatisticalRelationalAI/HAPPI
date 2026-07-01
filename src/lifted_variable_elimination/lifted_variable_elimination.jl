include("utilities.jl")
include("multiply.jl")
include("sum_out.jl")
include("absorb.jl")

export lifted_variable_elimination, lifted_variable_elimination!, ground_variable_elimination_from_pfg!

function _choose_lifted_sumout_prv(pfg::ParfactorGraph, query_names::Set{String})::Union{String, Nothing}
    candidates = String[]
    for prv in prvs(pfg)
        name(prv) in query_names && continue
        connected = _connected_parfactors(pfg, name(prv))
        length(connected) == 1 && _can_lifted_sum_out(pfg, name(prv)) || continue
        push!(candidates, name(prv))
    end
    isempty(candidates) && return nothing
    sort!(candidates)
    return first(candidates)
end

function _choose_multiply_for_lve(pfg::ParfactorGraph, query_names::Set{String})::Union{Tuple{String, Vector{String}}, Nothing}
    best = nothing
    for prv in prvs(pfg)
        name(prv) in query_names && continue
        connected = _connected_parfactors(pfg, name(prv))
        length(connected) > 1 || continue
        _can_trivial_lifted_multiply(connected) || continue
        pf_names = sort(name.(connected))
        candidate = (name(prv), pf_names)
        if isnothing(best) || length(pf_names) < length(best[2]) || (length(pf_names) == length(best[2]) && candidate[1] < best[1])
            best = candidate
        end
    end
    return best
end

function _ground_query_for(query::Query, pfg::ParfactorGraph)::Query
    query_prv = get_prv(pfg, query.query_var)
    if isnothing(query_prv) || isempty(logvars(query_prv))
        return query
    end
    suffix = join([first(domain(lv)) for lv in logvars(query_prv)], ".")
    return Query(string(query.query_var, ".", suffix), Dict{AbstractString, Any}())
end

function ground_variable_elimination_from_pfg!(pfg::ParfactorGraph, query::Query)::Factor
    fg = ground(pfg)
    grounded_query = _ground_query_for(query, pfg)
    return variable_elimination!(fg, grounded_query)
end

function lifted_variable_elimination!(pfg::ParfactorGraph, query)::Parfactor
    if !_supports_lifted_subset(pfg)
        throw(ArgumentError("lifted_variable_elimination! currently supports only top constraints and ordinary PRVs; count conversion, splitting, CRVs, and constrained grounding from StaRAI are not implemented yet"))
    end

    query_names = _query_prv_names(query)
    lifted_absorb!(pfg, _evidence_dict(query))

    while any(prv -> !(name(prv) in query_names), prvs(pfg))
        sumout_prv = _choose_lifted_sumout_prv(pfg, query_names)
        if !isnothing(sumout_prv)
            lifted_sum_out!(pfg, sumout_prv, string("sumout_", sumout_prv))
            continue
        end

        multiply_choice = _choose_multiply_for_lve(pfg, query_names)
        if isnothing(multiply_choice)
            grounded = ground_variable_elimination_from_pfg!(pfg, query isa Query ? query : Query(first(collect(query))))
            return Parfactor(name(grounded), [PRV(name(rv), range(rv)) for rv in rvs(grounded)], potentials(grounded), TopConstraint())
        end
        prv_name, pf_names = multiply_choice
        lifted_multiply!(pfg, pf_names, _parfactor_name(pf_names, string("mul_", prv_name, "_")))
    end

    remaining = name.(collect(parfactors(pfg)))
    if length(remaining) > 1
        if !_can_trivial_lifted_multiply([get_parfactor(pfg, pf_name) for pf_name in remaining])
            grounded = ground_variable_elimination_from_pfg!(pfg, query isa Query ? query : Query(first(collect(query))))
            return Parfactor(name(grounded), [PRV(name(rv), range(rv)) for rv in rvs(grounded)], potentials(grounded), TopConstraint())
        end
        lifted_multiply!(pfg, remaining, "query_factor")
    end

    result = first(parfactors(pfg))
    _normalise_parfactor!(result)
    return result
end

function lifted_variable_elimination(pfg::ParfactorGraph, query)::Parfactor
    return lifted_variable_elimination!(_copy_pfg(pfg), query)
end
