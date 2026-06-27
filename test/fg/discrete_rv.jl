if isdefined(@__MODULE__, :LanguageServer)
  @info "Using VS Code workaround..."
  include("../../src/hACP.jl")
  using .hACP
else
  using hACP
end

using TestItemRunner

@testitem "create discrete rv" begin
  rv = DiscreteRV("A")
  @test rv.name == "A"
  @test rv.range == FiniteRange([true, false])
end

@testitem "create non boolean discrete_rv" begin
  fr = FiniteRange([1, 2, 3])
  rv = DiscreteRV("B", fr)
  @test rv.name == "B"
  @test rv.range == fr
  rv = DiscreteRV("C", fr)
  @test rv.name == "C"
  @test rv.range == fr
end

@testitem "name and range" begin
  fr = FiniteRange([1, 2, 3])
  rv = DiscreteRV("B", fr)
  @test name(rv) == "B"
  @test range(rv) == fr
end

@testitem "hash and equality" begin
  rv = DiscreteRV("E", FiniteRange([1, 2, 3]))
  @test rv == DiscreteRV("E", FiniteRange([1, 2, 3]))
  @test rv != DiscreteRV("F", FiniteRange([1, 2, 3]))
  @test rv != DiscreteRV("E", FiniteRange([1, 2, 4]))
  @test hash(rv) == hash(DiscreteRV("E", FiniteRange([1, 2, 3])))
  @test hash(rv) != hash(DiscreteRV("F", FiniteRange([1, 2, 3])))
  @test hash(rv) != hash(DiscreteRV("E", FiniteRange([1, 2, 4])))
end

@testitem "deepcopy discrete rv" begin
  rv = DiscreteRV("A", FiniteRange([[1], [2]]))
  rv_copy = deepcopy(rv)

  @test rv_copy == rv
  @test rv_copy !== rv
  @test range(rv_copy) !== range(rv)
end
