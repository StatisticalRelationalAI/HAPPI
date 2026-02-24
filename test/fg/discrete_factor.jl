if isdefined(@__MODULE__, :LanguageServer)
  @info "Using VS Code workaround..."
  include("../../src/hACP.jl")
  using .hACP
else
  using hACP
end

using Test

@testset "discrete_factor" begin
  # construct Factors
  vec_rvs = [DiscreteRV("A")]
  potentials = [((false,), 0.3), ((true,), 0.7)]
  f = DiscreteFactor("f", vec_rvs, potentials)

  # dont do something like SparseDiscretePotentials(Dict((true,) => 0.7, (false,) => 0.3)) !!!! The Dict stores the CONFIGURATION INDICES !!! (Not the real configurations)
  expected_potentials = SparseDiscretePotentials(potentials, [FiniteRange(Set([false, true]))])
  @test f.name == "f" && f.rvs == vec_rvs && f.potentials == expected_potentials

  # name
  @test name(f) == "f"

  # rvs
  rvs2 = [DiscreteRV("A"), DiscreteRV("B", FiniteRange(Set(["hello", "whats", "up"])), "whats")]
  potentials2 = [((false, "hello"), 0.12), ((false, "whats"), 0.23), ((false, "up"), 0.07), ((true, "hello"), 0.21), ((true, "whats"), 3.23), ((true, "up"), 5.0)]
  f2 = DiscreteFactor("f2", rvs2, potentials2)

  # equality and hash
  @test f == DiscreteFactor("f", [DiscreteRV("A")],[((false,), 0.3), ((true,), 0.7)])
  @test f != DiscreteFactor("f", [DiscreteRV("B")],[((true,), 0.7), ((false,), 0.3)])
  @test hash(f) == hash(DiscreteFactor("f", [DiscreteRV("A")],[((false,), 0.3), ((true,), 0.7)]))
  @test hash(f) != hash(DiscreteFactor("f", [DiscreteRV("B")],[((true,), 0.7), ((false,), 0.3)]))
end