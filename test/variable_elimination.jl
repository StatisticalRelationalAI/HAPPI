if isdefined(@__MODULE__, :LanguageServer)
  @info "Using VS Code workaround..."
  include("../src/hACP.jl")
  using .hACP
else
  using hACP
end

using TestItemRunner

include("fg/compare_factor_graphs.jl")

@testsnippet TestSetupSnippet begin

  function get_test_fg()::FactorGraph
      fg = FactorGraph()
      rv_nat = DiscreteRV("NatDis")
      rv_artif = DiscreteRV("Artif")
      rv_epid = DiscreteRV("Epid")
      rv_sick = DiscreteRV("Sick")
      rv_treat = DiscreteRV("Treat")
      rv_travel = DiscreteRV("Travel")
      add_rv!(fg, rv_nat)
      add_rv!(fg, rv_artif)
      add_rv!(fg, rv_epid)
      add_rv!(fg, rv_sick)
      add_rv!(fg, rv_treat)
      add_rv!(fg, rv_travel)
      f_0 = DiscreteFactor("f0", [rv_epid], [((false,), 50.0), ((true, ), 1.0)])
      f_1 = DiscreteFactor("f1", [rv_epid, rv_nat, rv_artif], [((false, false, false), 12.0), ((false, false, true), 2.0), ((false, true, false), 3.0), ((false, true, true), 1.0), ((true, false, false), 7.0), ((true, false, true), 4.0), ((true, true, false), 5.0), ((true, true, true), 1.0)])
      f_2 = DiscreteFactor("f2", [rv_travel, rv_epid, rv_sick], [((false, false, false), 20.0), ((false, false, true), 24.0), ((false, true, false), 5.0), ((false, true, true), 6.0), ((true, false, false), 28.0), ((true, false, true), 8.0), ((true, true, false), 7.0), ((true, true, true), 2.0)])
      f_3 = DiscreteFactor("f3", [rv_epid, rv_sick, rv_treat], [((false, false, false), 5.0), ((false, false, true), 1.0), ((false, true, false), 3.0), ((false, true, true), 2.0), ((true, false, false), 5.0), ((true, false, true), 4.0), ((true, true, false), 1.0), ((true, true, true), 7.0)])
      add_factor!(fg, f_0)
      add_factor!(fg, f_1)
      add_factor!(fg, f_2)
      add_factor!(fg, f_3)
      
      # maybe API change
      add_edge!(fg, rv_nat, f_1)
      add_edge!(fg, rv_artif, f_1)
      add_edge!(fg, rv_epid, f_1)
      add_edge!(fg, rv_epid, f_0)
      add_edge!(fg, rv_epid, f_2)
      add_edge!(fg, rv_epid, f_3)
      add_edge!(fg, rv_travel, f_2)
      add_edge!(fg, rv_sick, f_2)
      add_edge!(fg, rv_sick, f_3)
      add_edge!(fg, rv_treat, f_3)
      return fg
  end

  function get_fg_absorb_sick_true()::FactorGraph
      fg = FactorGraph()
      rv_nat = DiscreteRV("NatDis")
      rv_artif = DiscreteRV("Artif")
      rv_epid = DiscreteRV("Epid")
      rv_treat = DiscreteRV("Treat")
      rv_travel = DiscreteRV("Travel")
      add_rv!(fg, rv_nat)
      add_rv!(fg, rv_artif)
      add_rv!(fg, rv_epid)
      add_rv!(fg, rv_treat)
      add_rv!(fg, rv_travel)
      f_0 = DiscreteFactor("f0", [rv_epid], [((false,), 50.0), ((true, ), 1.0)])
      f_1 = DiscreteFactor("f1", [rv_epid, rv_nat, rv_artif], [((false, false, false), 12.0), ((false, false, true), 2.0), ((false, true, false), 3.0), ((false, true, true), 1.0), ((true, false, false), 7.0), ((true, false, true), 4.0), ((true, true, false), 5.0), ((true, true, true), 1.0)])
      f_2 = DiscreteFactor("f2", [rv_travel, rv_epid], [((false, false), 24.0), ((false, true), 6.0), ((true, false), 8.0), ((true, true), 2.0)])
      f_3 = DiscreteFactor("f3", [rv_epid, rv_treat], [((false, false), 3.0), ((false, true), 2.0), ((true, false), 1.0), ((true, true), 7.0)])
      add_factor!(fg, f_0)
      add_factor!(fg, f_1)
      add_factor!(fg, f_2)
      add_factor!(fg, f_3)
      
      # maybe API change
      add_edge!(fg, rv_nat, f_1)
      add_edge!(fg, rv_artif, f_1)
      add_edge!(fg, rv_epid, f_1)
      add_edge!(fg, rv_epid, f_0)
      add_edge!(fg, rv_epid, f_2)
      add_edge!(fg, rv_epid, f_3)
      add_edge!(fg, rv_travel, f_2)
      add_edge!(fg, rv_treat, f_3)
      return fg
  end

  function get_fg_sum_out_treat()::FactorGraph
    fg = FactorGraph()
    rv_nat = DiscreteRV("NatDis")
    rv_artif = DiscreteRV("Artif")
    rv_epid = DiscreteRV("Epid")
    rv_sick = DiscreteRV("Sick")
    rv_travel = DiscreteRV("Travel")
    add_rv!(fg, rv_nat)
    add_rv!(fg, rv_artif)
    add_rv!(fg, rv_epid)
    add_rv!(fg, rv_sick)
    add_rv!(fg, rv_travel)
    f_0 = DiscreteFactor("f0", [rv_epid], [((false,), 50.0), ((true, ), 1.0)])
    f_1 = DiscreteFactor("f1", [rv_epid, rv_nat, rv_artif], [((false, false, false), 12.0), ((false, false, true), 2.0), ((false, true, false), 3.0), ((false, true, true), 1.0), ((true, false, false), 7.0), ((true, false, true), 4.0), ((true, true, false), 5.0), ((true, true, true), 1.0)])
    f_2 = DiscreteFactor("f2", [rv_travel, rv_epid, rv_sick], [((false, false, false), 20.0), ((false, false, true), 24.0), ((false, true, false), 5.0), ((false, true, true), 6.0), ((true, false, false), 28.0), ((true, false, true), 8.0), ((true, true, false), 7.0), ((true, true, true), 2.0)])
    f_3 = DiscreteFactor("f3", [rv_epid, rv_sick], [((false, false), 6.0), ((false, true), 5.0), ((true, false), 9.0), ((true, true), 8.0)])
    add_factor!(fg, f_0)
    add_factor!(fg, f_1)
    add_factor!(fg, f_2)
    add_factor!(fg, f_3)
      
    add_edge!(fg, rv_nat, f_1)
    add_edge!(fg, rv_artif, f_1)
    add_edge!(fg, rv_epid, f_1)
    add_edge!(fg, rv_epid, f_0)
    add_edge!(fg, rv_epid, f_2)
    add_edge!(fg, rv_epid, f_3)
    add_edge!(fg, rv_travel, f_2)
    add_edge!(fg, rv_sick, f_2)
    add_edge!(fg, rv_sick, f_3)
    return fg
  end

  function get_fg_multiply_f2_f3()::FactorGraph
    fg = FactorGraph()
    rv_nat = DiscreteRV("NatDis")
    rv_artif = DiscreteRV("Artif")
    rv_epid = DiscreteRV("Epid")
    rv_sick = DiscreteRV("Sick")
    rv_travel = DiscreteRV("Travel")
    add_rv!(fg, rv_nat)
    add_rv!(fg, rv_artif)
    add_rv!(fg, rv_epid)
    add_rv!(fg, rv_sick)
    add_rv!(fg, rv_travel)
    f_0 = DiscreteFactor("f0", [rv_epid], [((false,), 50.0), ((true, ), 1.0)])
    f_1 = DiscreteFactor("f1", [rv_epid, rv_nat, rv_artif], [((false, false, false), 12.0), ((false, false, true), 2.0), ((false, true, false), 3.0), ((false, true, true), 1.0), ((true, false, false), 7.0), ((true, false, true), 4.0), ((true, true, false), 5.0), ((true, true, true), 1.0)])
    f_23 = DiscreteFactor("f23", [rv_travel, rv_epid, rv_sick], [((false, false, false), 120.0), ((false, false, true), 120.0), ((false, true, false), 45.0), ((false, true, true), 48.0), ((true, false, false), 168.0), ((true, false, true), 40.0), ((true, true, false), 63.0), ((true, true, true), 16.0)])
    add_factor!(fg, f_0)
    add_factor!(fg, f_1)
    add_factor!(fg, f_23)
      
    add_edge!(fg, rv_nat, f_1)
    add_edge!(fg, rv_artif, f_1)
    add_edge!(fg, rv_epid, f_1)
    add_edge!(fg, rv_epid, f_0)
    add_edge!(fg, rv_epid, f_23)
    add_edge!(fg, rv_travel, f_23)
    add_edge!(fg, rv_sick, f_23)
    return fg
  end
end

@testitem "absorb_evidence!" setup=[TestSetupSnippet] begin
  test_fg = get_test_fg()
  evidence = Dict("Sick" => true)
  absorb_evidence!(test_fg, evidence)
  @test test_fg == get_fg_absorb_sick_true()
end

@testitem "sum_out!" setup=[TestSetupSnippet] begin
  # sum_out treat
  test_fg = get_test_fg()
  sum_out!(test_fg, "Treat")
  @test test_fg == get_fg_sum_out_treat()
end

@testitem "multiply!" setup=[TestSetupSnippet] begin
  # multiply f2 and f3
  test_fg = get_fg_sum_out_treat() # with rv treat summed out

  multiply!(test_fg, ["f2", "f3"], "f23")
  @test test_fg == get_fg_multiply_f2_f3()
end

@testitem "variable_elimination!" setup=[TestSetupSnippet] begin
  test_fg = get_test_fg()
  factor = variable_elimination!(test_fg, Query("Travel", Dict("sick" => true)))
  
  @test collect(factors(test_fg)) == [factor]
  @test collect(rvs(test_fg)) == [DiscreteRV("Travel")]
  @test isapprox(potentials(factor).dict[(2,)], 0.54, atol=0.01)
  @test isapprox(potentials(factor).dict[(1,)], 0.46, atol=0.01)
end