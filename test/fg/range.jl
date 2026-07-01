if isdefined(@__MODULE__, :LanguageServer)
  @info "Using VS Code workaround..."
  include("../../src/hACP.jl")
  using .hACP
else
  using hACP
end

using TestItemRunner

@testitem "construct FiniteRange" begin
  @test_throws "the values set has to contain at least one element" FiniteRange(Vector{Bool}())
  finite_range1 = FiniteRange([false])
  finite_range2 = FiniteRange([false, 5])
  finite_range3 = FiniteRange([true, false])
  finite_range4 = FiniteRange(["einfach", "mittel", "schwer"])

  @test Set(finite_range1.values) == Set([false]) && finite_range1.length == 1
  @test Set(finite_range2.values) == Set([false, 5]) && finite_range2.length == 2
  @test Set(finite_range3.values) == Set([true, false]) && finite_range3.length == 2
  @test Set(finite_range4.values) == Set(["einfach", "mittel", "schwer"]) && finite_range4.length == 3
end

@testitem "length of FiniteRange" begin
  finite_range1 = FiniteRange([false])
  finite_range2 = FiniteRange([false, 5])

  @test length(finite_range1) == 1
  @test length(finite_range2) == 2
end

@testitem "index of value of finite range" begin
  finite_range3 = FiniteRange([true, false])
  finite_range4 = FiniteRange(["einfach", "mittel", "schwer"])
  @test isnothing(index(finite_range3, "true"))
  @test index(finite_range3, true) == 1
  @test index(finite_range3, false) == 2
  @test index(finite_range4, "einfach") == 1
  @test index(finite_range4, "mittel") == 2
  @test index(finite_range4, "schwer") == 3
end

@testitem "value given an index" begin
  finite_range3 = FiniteRange([true, false])
  @test value(finite_range3, 2) == false
  @test value(finite_range3, 1) == true
  @test isnothing(value(finite_range3, 3))
  @test isnothing(value(finite_range3, 0))
end

@testitem "configuration" begin
  finite_range3 = FiniteRange([true, false])
  finite_range4 = FiniteRange(["einfach", "mittel", "schwer"])
  @test configuration([finite_range4, finite_range3], (3, 1)) == ("schwer", true)
  @test isnothing(configuration([finite_range4, finite_range3], (4, 1)))
  @test isnothing(configuration([finite_range4, finite_range3], (3, 3)))
  @test isnothing(configuration([finite_range4, finite_range3], (0, 1)))
  @test isnothing(configuration([finite_range4, finite_range3], (1, 0)))
end

@testitem "iterator of the RangeCartesianProduct" begin
  finite_range3 = FiniteRange([true, false])
  finite_range4 = FiniteRange(["einfach", "mittel", "schwer"])
  cartesian_set = Set([("einfach", false), ("mittel", false), ("schwer", false), ("einfach", true), ("mittel", true), ("schwer", true)])
  proposed_set = Set(collect(RangeCartesianProduct([finite_range4, finite_range3])))
  @test cartesian_set == proposed_set
end

@testitem "new finite range from cross product" begin
  finite_range3 = FiniteRange([true, false])
  finite_range4 = FiniteRange(["einfach", "mittel", "schwer"])
  cartesian_range = cross_product([finite_range4, finite_range3])
  cartesian_set = Set([("einfach", false), ("mittel", false), ("schwer", false), ("einfach", true), ("mittel", true), ("schwer", true)])
  @test cartesian_set == Set(cartesian_range.values)
end

@testitem "get configuration index" begin
  finite_range3 = FiniteRange([true, false])
  finite_range4 = FiniteRange(["einfach", "mittel", "schwer"])
  @test configuration_index([finite_range4, finite_range3], ("schwer", false)) == (3, 2)
  @test isnothing(configuration_index([finite_range4, finite_range3], ("lol", false)))
  @test isnothing(configuration_index([finite_range4, finite_range3], ("schwer", 2)))
  @test isnothing(configuration_index([finite_range4, finite_range3], (2,)))
end

@testitem "get configuration index mask" begin
  finite_range3 = FiniteRange([true, false])
  finite_range4 = FiniteRange(["einfach", "mittel", "schwer"])
  @test configuration_index_mask([finite_range4, finite_range3], ("schwer", false)) == (3, 2)
  @test isnothing(configuration_index_mask([finite_range4, finite_range3], ("lol", false)))
  @test isnothing(configuration_index_mask([finite_range4, finite_range3], ("schwer", 2)))
  @test configuration_index_mask([finite_range4, finite_range3], ("schwer", nothing)) == (3, nothing)
  @test isnothing(configuration_index_mask([finite_range4, finite_range3], ("lol", nothing)))
  @test isnothing(configuration_index_mask([finite_range4, finite_range3], (nothing, 2)))
end

@testitem "potentials_to_ranges" begin
  array_potentials = [((false,), 0.4), ((true,), 0.5)]
  vec_finite_ranges = potentials_to_ranges(array_potentials) # Vector{FiniteRange}
  @test length(vec_finite_ranges) == 1
  @test Set(collect(RangeCartesianProduct(vec_finite_ranges))) == Set([(false,), (true,)])
  array_potentials2 = [((false, 1), 0.4), ((true, 2), 0.5)]
  vec_finite_ranges2 = potentials_to_ranges(array_potentials2)
  @test length(vec_finite_ranges2) == 2
  @test Set(collect(RangeCartesianProduct(vec_finite_ranges2))) == Set([(false, 1), (false, 2), (true, 1), (true, 2)])

  # test that ranges are created correctly when values occur multiple times
  array_potentials3 = [((false, false), 0.4), ((false, true), 0.5), ((true, false), 0.6), ((true, true), 0.7)]
  vec_finite_ranges3 = potentials_to_ranges(array_potentials3)
  @test length(vec_finite_ranges3) == 2
  print(vec_finite_ranges3)
  @test Set(collect(RangeCartesianProduct(vec_finite_ranges3))) == Set([(false, false), (false, true), (true, false), (true, true)])
end

@testitem "equality and hash" begin
  @test FiniteRange([true, false]) == FiniteRange([false, true])
  @test FiniteRange([true]) != FiniteRange([false, true])
  @test hash(FiniteRange([true, false])) == hash(FiniteRange([false, true]))
end

@testitem "deepcopy finite range" begin
  finite_range = FiniteRange([[1], [2]])
  finite_range_copy = deepcopy(finite_range)

  @test finite_range_copy == finite_range
  @test finite_range_copy !== finite_range
  @test finite_range_copy.values !== finite_range.values
end
