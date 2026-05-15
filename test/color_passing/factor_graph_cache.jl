if isdefined(@__MODULE__, :LanguageServer)
  @info "Using VS Code workaround..."
  include("../../src/hACP.jl")
  using .hACP
else
  using hACP
end

using TestItemRunner

@testsnippet TestSetupFactorGraphCache begin
  # simple expamle of non symetric factor with two binary rvs
  function get_factor_1()::Tuple{DiscreteFactor, Vector{DiscreteRV}}
    rv_a = DiscreteRV("A")
    rv_b = DiscreteRV("B")
    f_1 = DiscreteFactor("f1", [rv_a, rv_b], [((true, true), 0.5), ((true, false), 10.2), ((false, true), 9.2), ((false, false), 30.4)])

    return (f_1, [rv_a, rv_b])
  end

  # example of a symetric factor from the lecture
  function get_factor_2()::Tuple{DiscreteFactor, Vector{DiscreteRV}}
    rv_e1 = DiscreteRV("Epid1")
    rv_e2 = DiscreteRV("Epid2")
    rv_e3 = DiscreteRV("Epid3")
    rv_e4 = DiscreteRV("Epid4")
    f = DiscreteFactor("f", [rv_e1, rv_e2, rv_e3, rv_e4], [
      ((false, false, false, false), 8.0),
      ((false, false, false, true), 6.0),
      ((false, false, true, false), 6.0),
      ((false, false, true, true), 4.0),
      ((false, true, false, false), 6.0),
      ((false, true, false, true), 4.0),
      ((false, true, true, false), 4.0),
      ((false, true, true, true), 2.0),
      ((true, false, false, false), 6.0),
      ((true, false, false, true), 4.0),
      ((true, false, true, false), 4.0),
      ((true, false, true, true), 2.0),
      ((true, true, false, false), 4.0),
      ((true, true, false, true), 2.0),
      ((true, true, true, false), 2.0),
      ((true, true, true, true), 0.0),
    ])

    return (f, [rv_e1, rv_e2, rv_e3, rv_e4])
  end
end

@testitem "create empty fgc" begin
    fgc = FactorGraphCache(0.1)
    @test fgc.commutative_args_cache == Dict()
    @test fgc.histogram_cache == Dict()
    @test fgc.epsilon == 0.1
end

@testitem "buildhistograms non boolean" setup=[TestSetupFactorGraphCache] begin
  using Multisets
  
  rv_a = DiscreteRV("A", FiniteRange(["Val1", "Val2", "Val3"]))
  rv_b = DiscreteRV("B", FiniteRange(["Val1", "Val2", "Val3"]))
  f_1 = DiscreteFactor("f1", [rv_a, rv_b], [(("Val1", "Val1"), 1.5), (("Val1", "Val2"), 2.2), (("Val1", "Val3"), 3.2), (("Val2", "Val1"), 4.2), (("Val2", "Val2"), 5.2), (("Val2", "Val3"), 6.5), (("Val3", "Val1"), 7.5), (("Val3", "Val2"), 8.2), (("Val3", "Val3"), 9.2)])

  real_histogram = hACP.buildhistograms(f_1, [rv_a, rv_b])
  expected_histogram = Dict(
    ([2, 0, 0], ) => Multiset([1.5]),
    ([0, 2, 0], ) => Multiset([5.2]),
    ([0, 0, 2], ) => Multiset([9.2]),
    ([1, 1, 0], ) => Multiset([2.2, 4.2]),
    ([0, 1, 1], ) => Multiset([6.5, 8.2]),
    ([1, 0, 1], ) => Multiset([3.2, 7.5]),
  )
  @test real_histogram == expected_histogram
end

@testitem "buildhistograms simple" setup=[TestSetupFactorGraphCache] begin
  using Multisets

  tuple = get_factor_1()
  real_histogram = hACP.buildhistograms(tuple[1], tuple[2])
  expected_histogram = Dict(([2, 0], ) => Multiset([0.5]), ([1,1], ) => Multiset([10.2, 9.2]), ([0, 2], ) => Multiset([30.4]) )
  @test real_histogram == expected_histogram
end

@testitem "buildhistograms bigger commutative" setup=[TestSetupFactorGraphCache] begin
  using Multisets

  tuple = get_factor_2()
  real_histogram = hACP.buildhistograms(tuple[1], tuple[2])
  @test length(keys(real_histogram)) == 5
  print(real_histogram)
  @test real_histogram[([0, 4], )] == Multiset([8.0])
  @test real_histogram[([1, 3], )] == Multiset([6.0, 6.0, 6.0, 6.0])
  @test real_histogram[([2, 2], )] == Multiset([4.0, 4.0, 4.0, 4.0, 4.0, 4.0])
  @test real_histogram[([3, 1], )] == Multiset([2.0, 2.0, 2.0, 2.0])
  @test real_histogram[([4, 0], )] == Multiset([0.0])
end

@testitem "commutative_args" setup=[TestSetupFactorGraphCache] begin
  using Multisets

  # non-symetric potentials
  tuple1 = get_factor_1()
  fg1 = FactorGraph()
  for rv in tuple1[2]
    add_rv!(fg1, rv)
  end
  add_factor!(fg1, tuple1[1])
  com_args = hACP.commutative_args(tuple1[1], fg1, FactorGraphCache(0.0), 0.0)
  @test Set(com_args) == Set()

  # symetric rv
  tuple2 = get_factor_2()
  fg2 = FactorGraph()
  for rv in tuple2[2]
    add_rv!(fg2, rv)
  end
  add_factor!(fg2, tuple2[1])
  com_args2 = hACP.commutative_args(tuple2[1], fg2, FactorGraphCache(0.0), 0.0)
  @test Set(com_args2) == Set(tuple2[2])
end

# that eps equivalence check it self works is consciously not checked here
@testitem "are_potentials_eps_equal_bool" setup=[TestSetupFactorGraphCache] begin
  using Multisets
  # Check whether there exists a permutation of arguments (rvs) such that the potentials are eps-equal

  fg1 = FactorGraph()
  rv_a = DiscreteRV("A")
  add_rv!(fg1, rv_a)
  rv_b = DiscreteRV("B")
  add_rv!(fg1, rv_b)
  f_1 = DiscreteFactor("f1", [rv_a, rv_b], [((true, true), 0.5), ((true, false), 10.2), ((false, true), 9.2), ((false, false), 30.4)])
  add_factor!(fg1, f_1)
  f_2 = DiscreteFactor("f2", [rv_a, rv_b], [((true, true), 0.5), ((true, false), 9.2), ((false, true), 10.2), ((false, false), 30.4)])
  add_factor!(fg1, f_2)

  @test hACP.are_potentials_eps_equal(f_1, f_1, 0.0) == true
  @test hACP.are_potentials_eps_equal(f_2, f_2, 0.0) == true
  @test hACP.are_potentials_eps_equal(f_1, f_2, 0.0) == true

  # there is no permutation so that the factors are eps equivalent
  f_3 = DiscreteFactor("f3", [rv_a, rv_b], [((true, true), 0.5), ((true, false), 9.2), ((false, true), 7.2), ((false, false), 30.4)])
  add_factor!(fg1, f_3)

  @test hACP.are_potentials_eps_equal(f_1, f_3, 0.0) == false
end

# that eps equivalence check it self works is consciously not checked here
@testitem "are_potentials_eps_equal_categorical" setup=[TestSetupFactorGraphCache] begin
  using Multisets
  # Check whether there exists a permutation of arguments (rvs) such that the potentials are eps-equal

  fg1 = FactorGraph()
  rv_a = DiscreteRV("A", FiniteRange([1, 2, 3]))
  add_rv!(fg1, rv_a)
  rv_b = DiscreteRV("B", FiniteRange([1, 2, 3]))
  add_rv!(fg1, rv_b)
  f_1 = DiscreteFactor("f1", [rv_a, rv_b], [((1, 1), 0.5), ((1, 2), 0.6), ((1, 3), 0.7), ((2, 1), 0.8), ((2, 2), 0.9), ((2, 3), 0.4), ((3, 1), 0.3), ((3, 2), 0.2), ((3, 3), 0.1)])
  add_factor!(fg1, f_1)
  f_2 = DiscreteFactor("f2", [rv_a, rv_b], [((1, 1), 0.5), ((1, 2), 0.6), ((1, 3), 0.7), ((2, 1), 0.8), ((2, 2), 0.9), ((2, 3), 0.4), ((3, 1), 0.3), ((3, 2), 0.2), ((3, 3), 0.1)])
  add_factor!(fg1, f_2)

  @test hACP.are_potentials_eps_equal(f_1, f_1, 0.0) == true
  @test hACP.are_potentials_eps_equal(f_2, f_2, 0.0) == true
  @test hACP.are_potentials_eps_equal(f_1, f_2, 0.0) == true

  # there is no permutation so that the factors are eps equivalent
  f_3 = DiscreteFactor("f3", [rv_a, rv_b], [((1, 1), 0.1), ((1, 2), 0.6), ((1, 3), 0.7), ((2, 1), 0.8), ((2, 2), 0.9), ((2, 3), 0.4), ((3, 1), 0.3), ((3, 2), 0.2), ((3, 3), 0.1)])
  add_factor!(fg1, f_3)

  @test hACP.are_potentials_eps_equal(f_1, f_3, 0.0) == false

  # with a permutation of the rv
  f_4 = DiscreteFactor("f4", [rv_a, rv_b], [((1, 1), 0.5), ((1, 2), 0.8), ((1, 3), 0.3), ((2, 1), 0.6), ((2, 2), 0.9), ((2, 3), 0.2), ((3, 1), 0.7), ((3, 2), 0.4), ((3, 3), 0.1)])
  add_factor!(fg1, f_4)

  @test hACP.are_potentials_eps_equal(f_1, f_4, 0.0) == true
end

@testitem "are_histograms_equal" setup=[TestSetupFactorGraphCache] tags=[:todo] begin
  fg1 = FactorGraph()
end