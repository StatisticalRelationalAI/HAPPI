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
      fg = FactorGraph()
      rv_sal_a = DiscreteRV("SalA")
      rv_rev = DiscreteRV("Rev")
      rv_sal_b = DiscreteRV("SalB")
      add_rv!(fg, rv_sal_a)
      add_rv!(fg, rv_rev)
      add_rv!(fg, rv_sal_b)

      f_1 = DiscreteFactor("f1", [rv_sal_a, rv_rev], [((false, false), 12.0), ((false, true), 2.0), ((true, false), 3.0), ((true, true), 1.0)])
      f_2 = DiscreteFactor("f2", [rv_sal_b, rv_rev], [((false, false), 12.0), ((false, true), 2.0), ((true, false), 3.0), ((true, true), 1.0)])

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

@testitem "simple_advanced_color_passing" setup=[TestSetupSnippetACP] begin
  test_fg = get_acp_test_fg()

  color_passing_result, factor_graph_cache = advanced_color_passing!(test_fg, nothing, Dict{String, Any}(), 0.0)
  println(color_passing_result)
end