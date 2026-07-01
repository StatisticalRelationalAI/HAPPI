function _copy_pfg(pfg::ParfactorGraph)::ParfactorGraph
    copy_pfg = ParfactorGraph()
    for prv in prvs(pfg)
        add_prv!(copy_pfg, deepcopy(prv))
    end
    for pf in parfactors(pfg)
        add_parfactor!(copy_pfg, deepcopy(pf))
    end
    for pf in parfactors(copy_pfg)
        for prv in prvs(pf)
            existing_prv = get_prv(copy_pfg, name(prv))
            !isnothing(existing_prv) && add_edge!(copy_pfg, existing_prv, pf)
        end
    end
    return copy_pfg
end

function _is_top_constraint(c::Constraint)::Bool
    return isempty(logvars(c))
end

function _supports_lifted_subset(pfg::ParfactorGraph)::Bool
    for pf in parfactors(pfg)
        !_is_top_constraint(constraint(pf)) && return false
        any(prv -> prv isa CRV, prvs(pf)) && return false
    end
    return true
end

function _same_prv(a::Union{PRV, CRV}, b::Union{PRV, CRV})::Bool
    return a == b
end

function _prv_position(pf::Parfactor, prv_name::AbstractString)::Union{Int, Nothing}
    return findfirst(prv -> name(prv) == prv_name, prvs(pf))
end

function _connected_parfactors(pfg::ParfactorGraph, prv_name::AbstractString)::Vector{Parfactor}
    return [pf for pf in parfactors(pfg) if !isnothing(_prv_position(pf, prv_name))]
end

function _parfactor_name(parts::AbstractVector{<:AbstractString}, prefix::AbstractString)::String
    return string(prefix, join(sort(collect(parts)), "_"))
end

function _add_parfactor_with_edges!(pfg::ParfactorGraph, pf::Parfactor)
    add_parfactor!(pfg, pf)
    for prv in prvs(pf)
        graph_prv = get_prv(pfg, name(prv))
        if isnothing(graph_prv)
            add_prv!(pfg, deepcopy(prv))
            graph_prv = get_prv(pfg, name(prv))
        end
        add_edge!(pfg, graph_prv, pf)
    end
    return pf
end

function _remove_isolated_prvs!(pfg::ParfactorGraph)
    for prv in collect(prvs(pfg))
        isempty(edges(pfg, prv)) && rem_prv!(pfg, name(prv))
    end
end

function _sum_out_count(pf::Parfactor, prv_index::Int)::Int
    eliminated = prvs(pf)[prv_index]
    remaining_lvs = reduce(union, [Set(logvars(prv)) for (idx, prv) in enumerate(prvs(pf)) if idx != prv_index], init=Set{LogVar}())
    exclusive_lvs = setdiff(Set(logvars(eliminated)), remaining_lvs)
    return prod(domain_size(lv) for lv in exclusive_lvs; init=1)
end

function _can_lifted_sum_out(pfg::ParfactorGraph, prv_name::AbstractString)::Bool
    connected = _connected_parfactors(pfg, prv_name)
    length(connected) == 1 || return false

    pf = only(connected)
    prv_index = _prv_position(pf, prv_name)
    isnothing(prv_index) && return false

    eliminated_lvs = Set(logvars(prvs(pf)[prv_index]))
    return all(lv -> domain_size(lv) <= 1 || lv in eliminated_lvs, logvars(pf))
end

function _can_trivial_lifted_multiply(pfs::Vector{Parfactor})::Bool
    isempty(pfs) && return false
    first_logvars = logvars(first(pfs))
    return all(pf -> logvars(pf) == first_logvars, pfs)
end

function _query_prv_names(query)::Set{String}
    if query isa Query
        return Set([String(query.query_var)])
    end
    return Set(String.(query))
end

function _evidence_dict(query)::Dict{AbstractString, Any}
    return query isa Query ? query.evidence : Dict{AbstractString, Any}()
end

function _normalise_parfactor!(pf::Parfactor)::Parfactor
    normalize!(potentials(pf))
    return pf
end
