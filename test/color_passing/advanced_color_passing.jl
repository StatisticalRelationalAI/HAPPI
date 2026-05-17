if isdefined(@__MODULE__, :LanguageServer)
  @info "Using VS Code workaround..."
  include("../../src/hACP.jl")
  using .hACP
else
  using hACP
end

using TestItemRunner

@testsnippet TestSetupSnippetACP begin

  function get_acp_test_fg()::FactorGraph
    # example taken from Figure 15 Color Passing Revisited Luttermann et. al
    fg = FactorGraph()
    rv_a = DiscreteRV("A")
    rv_b = DiscreteRV("B")
    rv_c = DiscreteRV("C")
    rv_d = DiscreteRV("D")
    add_rv!(fg, rv_a)
    add_rv!(fg, rv_b)
    add_rv!(fg, rv_c)
    add_rv!(fg, rv_d)

    f_1 = DiscreteFactor("f1", [rv_a, rv_b], [((true, true), 0.4), ((true, false), 2.0), ((false, true), 1.4), ((false, false), 1.2)])
    f_2 = DiscreteFactor("f2", [rv_b, rv_c], [((false, false), 3.9), ((false, true), 2.1), ((true, false), 2.1), ((true, true), 9.8)])
    f_3 = DiscreteFactor("f3", [rv_c, rv_d], [((true, true), 0.4), ((true, false), 1.4), ((false, true), 2.0), ((false, false), 1.2)])

    add_factor!(fg, f_1)
    add_factor!(fg, f_2)
    add_factor!(fg, f_3)

    return fg
  end

  function get_counting_belief_test_fg()::FactorGraph
    # example taken from Figure 1 Kristian Kersting, Babak Ahmadi, and Sriraam Natarajan (2009). »Counting Belief Propagation«. 
    fg = FactorGraph()
    rv_a = DiscreteRV("A")
    rv_b = DiscreteRV("B")
    rv_c = DiscreteRV("C")
    add_rv!(fg, rv_a)
    add_rv!(fg, rv_b)
    add_rv!(fg, rv_c)

    f_1 = DiscreteFactor("f1", [rv_a, rv_b], [((false, false), 0.4), ((false, true), 2.0), ((true, false), 1.4), ((true, true), 1.2)])
    f_2 = DiscreteFactor("f2", [rv_c, rv_b], [((false, false), 0.4), ((false, true), 2.0), ((true, false), 1.4), ((true, true), 1.2)])

    add_factor!(fg, f_1)
    add_factor!(fg, f_2)

    return fg
  end

end

@testitem "all_in_epsilon_range" begin
  using Multisets

  # for eps = 0
  @test hACP.all_in_epsilon_range(Multiset([10.3, 10.3, -10.3]), 0.0) == false
  @test hACP.all_in_epsilon_range(Multiset([10.3, 10.3, 2]), 0.0) == false
  @test hACP.all_in_epsilon_range(Multiset([10.3, 10.3, 10.31]), 0.0) == false
  @test hACP.all_in_epsilon_range(Multiset([10.3, 10.3, 10.30]), 0.0) == true

  # for eps = 0.3
  @test hACP.all_in_epsilon_range(Multiset([10, 10, 10.6]), 0.3) == true
  @test hACP.all_in_epsilon_range(Multiset([10, 10, 13]), 0.3) == true
  @test hACP.all_in_epsilon_range(Multiset([10, 10, 7.7]), 0.3) == true
  @test hACP.all_in_epsilon_range(Multiset([10, 10, 7.69]), 0.3) == false
  @test hACP.all_in_epsilon_range(Multiset([10, 10, 13.001]), 0.3) == false

end

# just do the color passing (counting belief propagation)
@testitem "simple_color_passing" setup = [TestSetupSnippetACP] begin
  # example is based on Kersting Figure 1
  test_fg = get_counting_belief_test_fg()
  rv_a = get_rv(test_fg, "A")
  rv_b = get_rv(test_fg, "B")
  rv_c = get_rv(test_fg, "C")
  f1 = get_factor(test_fg, "f1")
  f2 = get_factor(test_fg, "f2")

  color_passing_result = color_passing(test_fg)
  # check that rv have the correct "color"
  @test color_passing_result.rvs_colors[rv_a] == color_passing_result.rvs_colors[rv_c]
  @test color_passing_result.rvs_colors[rv_b] != color_passing_result.rvs_colors[rv_c]

  # check that factors have the correct "color"
  @test color_passing_result.factor_colors[f1] == color_passing_result.factor_colors[f2]
end

# advanced color passing
@testitem "advanced_color_passing" setup = [TestSetupSnippetACP] begin
  # example is based on Figure 15 Color Passing Revisited Luttermann et. al
  test_fg = get_acp_test_fg()
  rv_a = get_rv(test_fg, "A")
  rv_b = get_rv(test_fg, "B")
  rv_c = get_rv(test_fg, "C")
  rv_d = get_rv(test_fg, "D")
  f1 = get_factor(test_fg, "f1")
  f2 = get_factor(test_fg, "f2")
  f3 = get_factor(test_fg, "f3")

  color_passing_result, factor_graph_cache = advanced_color_passing!(test_fg, nothing, Dict{String,Any}(), 0.0)

  print(color_passing_result, "\n\n")

  # check that rv have the correct "color"
  @test color_passing_result.rvs_colors[rv_a] == color_passing_result.rvs_colors[rv_d]
  @test color_passing_result.rvs_colors[rv_b] == color_passing_result.rvs_colors[rv_c]
  @test color_passing_result.rvs_colors[rv_c] != color_passing_result.rvs_colors[rv_d]

  # check that factors have the correct "color"
  @test color_passing_result.factor_colors[f1] == color_passing_result.factor_colors[f3]
  @test color_passing_result.factor_colors[f1] != color_passing_result.factor_colors[f2]
end

@testitem "initalize_factor_colors_eps_acp" setup = [TestSetupSnippetACP] begin
  @test false
end