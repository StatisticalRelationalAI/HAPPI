# run in tests folder: julia --project=. runtests.jl
using Test, TestItemRunner

@run_package_tests

"""
@testset "hACP Tests" begin
    include("hierarchical_ordering.jl")
end

@testset "factor_graph tests" begin
    include("fg/range.jl")
    include("fg/sparse_discrete_potentials.jl")
    include("fg/discrete_rv.jl")
    include("fg/discrete_factor.jl")
    include("variable_elimination.jl")
    include("fg/factor_graph.jl")
end
"""