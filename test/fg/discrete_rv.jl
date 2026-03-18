if isdefined(@__MODULE__, :LanguageServer)
  @info "Using VS Code workaround..."
  include("../../src/hACP.jl")
  using .hACP
else
  using hACP
end

using Test

@testset "discrete_rv" begin
  # create discrete rv
  rv = DiscreteRV("A")
  @test rv.name == "A" && rv.range == FiniteRange(Set([true, false]))

  # create non boolean discrete_rv
  fr = FiniteRange(Set([1, 2, 3]))
  rv = DiscreteRV("B", fr)
  @test rv.name == "B" && rv.range == fr
  rv = DiscreteRV("C", fr)
  @test rv.name == "C" && rv.range == fr

  # other methods
  @test name(rv) == "C"
  @test range(rv) == fr

  # hash and equality
  rv = DiscreteRV("E", FiniteRange(Set([1, 2, 3])))
  @test rv == DiscreteRV("E", FiniteRange(Set([1, 2, 3])))
  @test rv != DiscreteRV("F", FiniteRange(Set([1, 2, 3]))) 
  @test rv != DiscreteRV("E", FiniteRange(Set([1, 2, 4]))) 
  @test hash(rv) == hash(DiscreteRV("E", FiniteRange(Set([1, 2, 3]))))
  @test hash(rv) != hash(DiscreteRV("F", FiniteRange(Set([1, 2, 3]))))
  @test hash(rv) != hash(DiscreteRV("E", FiniteRange(Set([1, 2, 4]))))
end