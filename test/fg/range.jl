if isdefined(@__MODULE__, :LanguageServer)
  @info "Using VS Code workaround..."
  include("../../src/hACP.jl")
  using .hACP
else
  using hACP
end

using Test

@testset "range_functions" begin
    finite_range1 = FiniteRange(Set([false]))
    finite_range2 = FiniteRange(Set([false, 5]))
    finite_range3 = FiniteRange(Set([true, false]))
    finite_range4 = FiniteRange(Set(["einfach", "mittel", "schwer"]))

    @test length(finite_range1) == 1
    @test length(finite_range2) == 2

    @test isnothing(index(finite_range3, "true"))
    @test index(finite_range3, true) == 2
    @test index(finite_range3, false) == 1

    @test value(finite_range3, 1) == false
    @test value(finite_range3, 2) == true
    @test isnothing(value(finite_range3, 3))
    @test isnothing(value(finite_range3, 0))

    # configuration
    @test configuration([finite_range4, finite_range3], [3, 1]) == ["schwer", false]
    @test configuration([finite_range4, finite_range3], CartesianIndex((3,1))) == ["schwer", false]
    @test isnothing(configuration([finite_range4, finite_range3], [4, 1]))
    @test isnothing(configuration([finite_range4, finite_range3], [3, 3]))
    @test isnothing(configuration([finite_range4, finite_range3], [0, 1]))
    @test isnothing(configuration([finite_range4, finite_range3], [1, 0]))
    
    cartesian_set = Set([["einfach", false], ["mittel", false], ["schwer", false], ["einfach", true], ["mittel", true], ["schwer", true]])
    proposed_set = Set(collect(RangeCartesianProduct([finite_range4, finite_range3])))
    @test cartesian_set == proposed_set

    # get cartesian index
    @test cartesian_index_configuration([finite_range4, finite_range3], ["schwer", false]) == [3, 1]
    @test isnothing(cartesian_index_configuration([finite_range4, finite_range3], ["lol", false]))
    @test isnothing(cartesian_index_configuration([finite_range4, finite_range3], ["schwer", 2]))
end