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
  @test rv.evidence_index == -1 && rv.name == "A" && rv.range == FiniteRange(Set([true, false]))

  # create non boolean discrete_rv
  fr = FiniteRange(Set([1, 2, 3]))
  rv = DiscreteRV("B", fr, 2)
  idx = index(fr, 2)
  @test rv.evidence_index == idx && rv.name == "B" && rv.range == fr
  rv = DiscreteRV("C", fr)
  @test rv.evidence_index == -1 && rv.name == "C" && rv.range == fr

  # other methods
  @test name(rv) == "C"
  @test range(rv) == fr

  # evidence
  @test isnothing(evidence(rv))
  rv_new = DiscreteRV("D", FiniteRange(Set(["hello", "how", "are", "you", "doing"])), "you")
  @test evidence(rv_new) == "you"

  # set_evidence
  @test set_evidence!(rv_new, "hello") == true && evidence(rv_new) == "hello"
  @test set_evidence!(rv_new, "lol") == false && evidence(rv_new) == "hello"
  @test set_evidence!(rv, 3) == true
  @test evidence(rv) == 3

  # hash and equality
  rv = DiscreteRV("E", FiniteRange(Set([1, 2, 3])), 2)
  @test rv == DiscreteRV("E", FiniteRange(Set([1, 2, 3])), 2)
  @test rv != DiscreteRV("F", FiniteRange(Set([1, 2, 3])), 2) && rv != DiscreteRV("E", FiniteRange(Set([1, 2, 4])), 2) && rv != DiscreteRV("E", FiniteRange(Set([1, 2, 3])), 1)
  @test hash(rv) == hash(DiscreteRV("E", FiniteRange(Set([1, 2, 3])), 2))
  @test hash(rv) != hash(DiscreteRV("F", FiniteRange(Set([1, 2, 3])), 2)) && hash(rv) != hash(DiscreteRV("E", FiniteRange(Set([1, 2, 4])), 2)) && hash(rv) != hash(DiscreteRV("E", FiniteRange(Set([1, 2, 3])), 1))
end