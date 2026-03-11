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
  potentials1 = [((false,), 0.3), ((true,), 0.7)]
  f = DiscreteFactor("f", vec_rvs, potentials1)

  # dont do something like SparseDiscretePotentials(Dict((true,) => 0.7, (false,) => 0.3)) !!!! The Dict stores the CONFIGURATION INDICES !!! (Not the real configurations)
  expected_potentials = SparseDiscretePotentials(potentials1, [FiniteRange(Set([false, true]))])
  @test f.name == "f" && f.rvs == vec_rvs && f.potentials == expected_potentials

  # name
  @test name(f) == "f"

  # rvs, has_rv rvpos
  rvs2 = [DiscreteRV("A"), DiscreteRV("B", FiniteRange(Set(["hello", "whats", "up"])), "whats")]
  potentials2 = [((false, "hello"), 0.12), ((false, "whats"), 0.23), ((false, "up"), 0.07), ((true, "hello"), 0.21), ((true, "whats"), 3.23), ((true, "up"), 5.0)]
  f2 = DiscreteFactor("f2", rvs2, potentials2)
  @test collect(rvs(f2)) == rvs2
  @test get_rv(f2, "A") == DiscreteRV("A") && get_rv(f2, "B") == DiscreteRV("B", FiniteRange(Set(["hello", "whats", "up"])), "whats") && isnothing(get_rv(f2, "C"))
  @test has_rv(f2, "A") == true && has_rv(f2, "B") == true && has_rv(f2, "C") == false
  @test rvpos(f2, "A") == 1 && rvpos(f2, "B") == 2 && isnothing(rvpos(f2, "C"))

  # potentials, set_potentials
  @test potentials(f2) == SparseDiscretePotentials(potentials2, range.(rvs2))
  potentials3 = [((false, "hello"), 0.4), ((false, "whats"), 4.23), ((false, "up"), 3.3), ((true, "hello"), 4.4), ((true, "whats"), 0.5), ((true, "up"), 7.8)]
  new_potentials = SparseDiscretePotentials(potentials3, range.(rvs2))
  @test set_potentials!(f2, new_potentials) == true
  @test set_potentials!(f, new_potentials) == false # invalid potentials
  @test potentials(f2) == new_potentials

  # equality and hash
  @test f == DiscreteFactor("f", [DiscreteRV("A")],[((false,), 0.3), ((true,), 0.7)])
  @test f != DiscreteFactor("f", [DiscreteRV("B")],[((true,), 0.7), ((false,), 0.3)])
  @test hash(f) == hash(DiscreteFactor("f", [DiscreteRV("A")],[((false,), 0.3), ((true,), 0.7)]))
  @test hash(f) != hash(DiscreteFactor("f", [DiscreteRV("B")],[((true,), 0.7), ((false,), 0.3)]))

  # rem_rv!

  # 
end