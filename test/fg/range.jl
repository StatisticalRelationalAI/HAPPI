if isdefined(@__MODULE__, :LanguageServer)
  @info "Using VS Code workaround..."
  include("../../src/hACP.jl")
  using .hACP
else
  using hACP
end

using Test

@testset "range_functions" begin
    # construct FiniteRange
    @test_throws "the values set has to contain at least one element" FiniteRange(Set{Bool}())
    finite_range1 = FiniteRange(Set([false]))
    finite_range2 = FiniteRange(Set([false, 5]))
    finite_range3 = FiniteRange(Set([true, false]))
    finite_range4 = FiniteRange(Set(["einfach", "mittel", "schwer"]))

    # length of FiniteRange
    @test length(finite_range1) == 1
    @test length(finite_range2) == 2

    # index of value of finite range
    @test isnothing(index(finite_range3, "true"))
    @test index(finite_range3, true) == 2
    @test index(finite_range3, false) == 1
    @test index(finite_range4, "einfach") == 2
    @test index(finite_range4, "mittel") == 1
    @test index(finite_range4, "schwer") == 3

    # value given an index
    @test value(finite_range3, 1) == false
    @test value(finite_range3, 2) == true
    @test isnothing(value(finite_range3, 3))
    @test isnothing(value(finite_range3, 0))

    # configuration
    @test configuration([finite_range4, finite_range3], (3, 1)) == ("schwer", false)
    @test isnothing(configuration([finite_range4, finite_range3], (4, 1)))
    @test isnothing(configuration([finite_range4, finite_range3], (3, 3)))
    @test isnothing(configuration([finite_range4, finite_range3], (0, 1)))
    @test isnothing(configuration([finite_range4, finite_range3], (1, 0)))
    
    # iterator of the RangeCartesianProduct
    cartesian_set = Set([("einfach", false), ("mittel", false), ("schwer", false), ("einfach", true), ("mittel", true), ("schwer", true)])
    proposed_set = Set(collect(RangeCartesianProduct([finite_range4, finite_range3])))
    @test cartesian_set == proposed_set

    # get configuration index
    @test configuration_index([finite_range4, finite_range3], ("schwer", false)) == (3, 1)
    @test isnothing(configuration_index([finite_range4, finite_range3], ("lol", false)))
    @test isnothing(configuration_index([finite_range4, finite_range3], ("schwer", 2)))
    # get configuration index mask
    @test configuration_index_mask([finite_range4, finite_range3], ("schwer", false)) == (3, 1)
    @test isnothing(configuration_index_mask([finite_range4, finite_range3], ("lol", false)))
    @test isnothing(configuration_index_mask([finite_range4, finite_range3], ("schwer", 2)))
    @test configuration_index_mask([finite_range4, finite_range3], ("schwer", nothing)) == (3, nothing)
    @test isnothing(configuration_index_mask([finite_range4, finite_range3], ("lol", nothing)))
    @test isnothing(configuration_index_mask([finite_range4, finite_range3], (nothing, 2)))

    # potentials_to_ranges
    array_potentials = [((false,), 0.4), ((true,), 0.5)]
    vec_finite_ranges = potentials_to_ranges(array_potentials) # Vector{FiniteRange}
    @test length(vec_finite_ranges) == 1
    @test Set(collect(RangeCartesianProduct(vec_finite_ranges))) == Set([(false,), (true,)])
    array_potentials2 = [((false, 1), 0.4), ((true,2), 0.5)]
    vec_finite_ranges2 = potentials_to_ranges(array_potentials2)
    @test length(vec_finite_ranges2) == 2
    @test Set(collect(RangeCartesianProduct(vec_finite_ranges2))) == Set([(false,1), (false,2), (true,1), (true,2)])

    # equality and hash
    @test FiniteRange(Set([true, false])) == FiniteRange(Set([false, true]))
    @test FiniteRange(Set([true])) != FiniteRange(Set([false, true]))
    @test hash(FiniteRange(Set([true, false]))) == hash(FiniteRange(Set([false, true])))
    @test hash(FiniteRange(Set([false]))) != hash(FiniteRange(Set([false, true])))
end