if isdefined(@__MODULE__, :LanguageServer)
  @info "Using VS Code workaround..."
  include("../../src/hACP.jl")
  using .hACP
else
  using hACP
end

using TestItemRunner

@testitem "construct discrete factor" begin
  vec_rvs = [DiscreteRV("A")]
  potentials1 = [((false,), 0.3), ((true,), 0.7)]
  f = DiscreteFactor("f", vec_rvs, potentials1)

  @test f.name == "f"
  @test f.rvs == vec_rvs
  # dont do something like SparseDiscretePotentials(Dict((true,) => 0.7, (false,) => 0.3)) !!!! The Dict stores the CONFIGURATION INDICES !!! (Not the real configurations)
  @test f.potentials == SparseDiscretePotentials(potentials1, [FiniteRange([true, false])])
end

@testitem "name" begin
  vec_rvs = [DiscreteRV("A")]
  potentials1 = [((false,), 0.3), ((true,), 0.7)]
  f = DiscreteFactor("asdasdasd", vec_rvs, potentials1)
  @test name(f) == "asdasdasd"
end

@testitem "rvs, has_rv and rvpos" begin
  rvs2 = [DiscreteRV("A"), DiscreteRV("B", FiniteRange(["hello", "whats", "up"]))]
  potentials2 = [((false, "hello"), 0.12), ((false, "whats"), 0.23), ((false, "up"), 0.07), ((true, "hello"), 0.21), ((true, "whats"), 3.23), ((true, "up"), 5.0)]
  f2 = DiscreteFactor("f2", rvs2, potentials2)

  @test collect(rvs(f2)) == rvs2
  @test get_rv(f2, "A") == DiscreteRV("A") && get_rv(f2, "B") == DiscreteRV("B", FiniteRange(["hello", "whats", "up"])) && isnothing(get_rv(f2, "C"))
  @test has_rv(f2, "A") == true && has_rv(f2, "B") == true && has_rv(f2, "C") == false
  @test rvpos(f2, "A") == 1 && rvpos(f2, "B") == 2 && isnothing(rvpos(f2, "C"))
end

@testitem "potentials" begin
  # simple factor
  vec_rvs = [DiscreteRV("A")]
  potentials1 = [((false,), 0.3), ((true,), 0.7)]
  f = DiscreteFactor("f", vec_rvs, potentials1)
  @test potentials(f) == SparseDiscretePotentials(potentials1, range.(vec_rvs))

  # factor with two rv´s
  rvs2 = [DiscreteRV("A"), DiscreteRV("B", FiniteRange(["hello", "whats", "up"]))]
  potentials2 = [((false, "hello"), 0.12), ((false, "whats"), 0.23), ((false, "up"), 0.07), ((true, "hello"), 0.21), ((true, "whats"), 3.23), ((true, "up"), 5.0)]
  f2 = DiscreteFactor("f2", rvs2, potentials2)
  @test potentials(f2) == SparseDiscretePotentials(potentials2, range.(rvs2))
end

@testitem "set_potentials!" begin
  vec_rvs = [DiscreteRV("A")]
  potentials1 = [((false,), 0.3), ((true,), 0.7)]
  f = DiscreteFactor("f", vec_rvs, potentials1)
  rvs2 = [DiscreteRV("A"), DiscreteRV("B", FiniteRange(["hello", "whats", "up"]))]
  potentials2 = [((false, "hello"), 0.12), ((false, "whats"), 0.23), ((false, "up"), 0.07), ((true, "hello"), 0.21), ((true, "whats"), 3.23), ((true, "up"), 5.0)]
  f2 = DiscreteFactor("f2", rvs2, potentials2)

  potentials3 = [((false, "hello"), 0.4), ((false, "whats"), 4.23), ((false, "up"), 3.3), ((true, "hello"), 4.4), ((true, "whats"), 0.5), ((true, "up"), 7.8)]
  new_potentials = SparseDiscretePotentials(potentials3, range.(rvs2))
  @test set_potentials!(f2, new_potentials) == true
  @test set_potentials!(f, new_potentials) == false # invalid potentials
  @test potentials(f2) == new_potentials
end

@testitem "equality and hash" begin
  vec_rvs = [DiscreteRV("A")]
  potentials1 = [((false,), 0.3), ((true,), 0.7)]
  f = DiscreteFactor("f", vec_rvs, potentials1)
  
  @test f == DiscreteFactor("f", [DiscreteRV("A")],[((false,), 0.3), ((true,), 0.7)])
  @test f != DiscreteFactor("f", [DiscreteRV("B")],[((true,), 0.7), ((false,), 0.3)])
  @test hash(f) == hash(DiscreteFactor("f", [DiscreteRV("A")],[((false,), 0.3), ((true,), 0.7)]))
  @test hash(f) != hash(DiscreteFactor("f", [DiscreteRV("B")],[((true,), 0.7), ((false,), 0.3)]))
end

@testitem "update_rvs_and_potentials!" begin
  rvs2 = [DiscreteRV("A"), DiscreteRV("B", FiniteRange(["hello", "whats", "up"]))]
  potentials2 = [((false, "hello"), 0.12), ((false, "whats"), 0.23), ((false, "up"), 0.07), ((true, "hello"), 0.21), ((true, "whats"), 3.23), ((true, "up"), 5.0)]
  f2 = DiscreteFactor("f2", rvs2, potentials2)

  # new rvs
  vec_rvs = [DiscreteRV("A")]
  new_potentials = SparseDiscretePotentials([((false,), 0.3), ((true,), 0.7)], range.(vec_rvs))
  @test update_rvs_and_potentials!(f2, vec_rvs, new_potentials) == true
  @test f2.rvs == vec_rvs
  @test f2.potentials == new_potentials
  new_pontentials_wrong = SparseDiscretePotentials(potentials2, range.(rvs2))
  @test update_rvs_and_potentials!(f2, vec_rvs, new_pontentials_wrong) == false
  @test f2.rvs == vec_rvs
  @test f2.potentials == new_potentials
end

@testitem "potential" begin
  rvs2 = [DiscreteRV("A"), DiscreteRV("B", FiniteRange(["hello", "whats", "up"]))]
  potentials2 = [((false, "hello"), 0.12), ((false, "whats"), 0.23), ((false, "up"), 0.07), ((true, "hello"), 0.21), ((true, "whats"), 3.23), ((true, "up"), 5.0)]
  f2 = DiscreteFactor("f2", rvs2, potentials2)

  @test isnothing(potential(f2, (true,)))
  @test isnothing(potential(f2, (true, "hi")))
  @test isnothing(potential(f2, (3, "hello"))) == true
  @test potential(f2, (false, "hello")) == 0.12 && potential(f2, (false, "whats")) == 0.23 && potential(f2, (false, "up")) == 0.07 && potential(f2, (true, "hello")) == 0.21 && potential(f2, (true, "whats")) == 3.23 && potential(f2, (true, "up")) == 5.0
end

@testitem "get_configuration_index" begin
  rvs2 = [DiscreteRV("A"), DiscreteRV("B", FiniteRange(["hello", "whats", "up"]))]
  potentials2 = [((false, "hello"), 0.12), ((false, "whats"), 0.23), ((false, "up"), 0.07), ((true, "hello"), 0.21), ((true, "whats"), 3.23), ((true, "up"), 5.0)]
  f2 = DiscreteFactor("f2", rvs2, potentials2)

  @test get_configuration_index(f2, Dict("A" => false, "B" => "hello")) == (2,1)
  @test isnothing(get_configuration_index(f2, Dict("A" => false, "B" => "hi")))
  @test_throws "the given dict is not compatible to the rvs connected to the factor" get_configuration_index(f2, Dict("A" => false, "C" => "hi"))
end

@testitem "deepcopy discrete factor" begin
  rv = DiscreteRV("A", FiniteRange([[1], [2]]))
  factor = DiscreteFactor("f", [rv], [(([1],), 0.3), (([2],), 0.7)])
  factor_copy = deepcopy(factor)

  @test factor_copy == factor
  @test factor_copy !== factor
  @test factor_copy.rvs !== factor.rvs
  @test factor_copy.potentials !== factor.potentials
end
