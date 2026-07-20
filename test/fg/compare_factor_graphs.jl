using DeepDiffs
if isdefined(@__MODULE__, :LanguageServer)
  @info "Using VS Code workaround..."
  include("../../src/hACP.jl")
  using .hACP
else
  using hACP
end

(==ₜ)(fg1, fg2) = (compare_for_test(fg1, fg2) && (typeof(fg1) == typeof(fg2) == FactorGraph))

function compare_for_test(fg1::FactorGraph, fg2::FactorGraph)::Bool
	are_equal = true

	if fg1.rvs != fg2.rvs
        println("Difference in Random Variables:")
		println(deepdiff(fg1.rvs, fg2.rvs))
		are_equal = false
	end

    if fg1.factors != fg2.factors
        println("Difference in Factors:")
		println(deepdiff(fg1.factors, fg2.factors))
		are_equal = false
	end

	# keys in dict are the same
    if Set(keys(fg1.factor_edges)) != Set(keys(fg2.factor_edges))
        println("Difference in factor_edges:")
		println(deepdiff(Set(keys(fg1.factor_edges)), Set(keys(fg2.factor_edges)) ))
		are_equal = false
    end
    if Set(keys(fg1.rv_edges)) != Set(keys(fg2.rv_edges))
        println("Difference in rv_edges:")
		println(deepdiff(Set(keys(fg1.rv_edges)), Set(keys(fg2.rv_edges)) ))
		are_equal = false
    end

	# values are the same in factor edges
	for key in keys(fg1.factor_edges)
        if !haskey(fg2.factor_edges, key)
            println("factor_edge key $(key) not present in fg2")
            are_equal = false
        elseif fg1.factor_edges[key] != fg2.factor_edges[key]
            println("factor_edge value for key $(key) are not similar (fg1,fg2): $(fg1.factor_edges[key]), $(fg2.factor_edges[key])")
            are_equal = false
		end
	end
    for key in keys(fg1.rv_edges)
        if !haskey(fg2.rv_edges, key)
            println("rv_edges key $(key) not present in fg2")
            are_equal = false
        elseif fg1.rv_edges[key] != fg2.rv_edges[key]
            println("rv_edge value for key $(key) are not similar (fg1,fg2): $(fg1.rv_edges[key]), $(fg2.rv_edges[key])")
            are_equal = false
		end
	end

	return are_equal
end