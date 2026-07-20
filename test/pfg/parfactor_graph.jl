if isdefined(@__MODULE__, :LanguageServer)
  @info "Using VS Code workaround..."
  include("../../src/hACP.jl")
  using .hACP
else
  using hACP
end

using TestItemRunner

@testitem "empty parfactor graph" begin
  pfg = ParfactorGraph()
  @test isempty(pfg.prvs)
  @test isempty(pfg.parfactors)
  @test isempty(pfg.parfactor_edges)
  @test isempty(pfg.prv_edges)
end

@testitem "add and get parfactor graph nodes" begin
  lv = LogVar("A", 2)
  prv_e = PRV("E", FiniteRange([true, false]), [lv])
  prv_f = PRV("F", FiniteRange(["high", "low"]), [lv])
  pf = Parfactor("pf", [prv_e, prv_f], [((true, "high"), 0.1), ((false, "low"), 0.9)])
  pfg = ParfactorGraph()

  # test that adding existing prv and parfactor is not allowed (return false)
  @test add_prv!(pfg, prv_e)
  @test add_prv!(pfg, prv_f)
  @test !add_prv!(pfg, PRV("E", FiniteRange([true, false]), [lv]))
  @test add_parfactor!(pfg, pf)
  @test !add_parfactor!(pfg, Parfactor("pf", [prv_e], [((true,), 1.0)]))

  # test getters
  @test Set(prvs(pfg)) == Set([prv_e, prv_f])
  @test Set(parfactors(pfg)) == Set([pf])
  @test has_prv(pfg, "E")
  @test get_prv(pfg, "E") == prv_e
  @test has_parfactor(pfg, "pf")
  @test get_parfactor(pfg, "pf") == pf
end

@testitem "parfactor graph hasedge" begin
  lv = LogVar("A", 2)
  prv_e = PRV("E", FiniteRange([true, false]), [lv])
  prv_f = PRV("F", FiniteRange(["high", "low"]), [lv])
  pf = Parfactor("pf", [prv_e, prv_f], [((true, "high"), 0.1), ((false, "low"), 0.9)])
  pfg = ParfactorGraph()

  @test !has_edge(pfg, prv_e, pf)
  add_prv!(pfg, prv_e)
  add_prv!(pfg, prv_f)
  add_parfactor!(pfg, pf)
  @test !has_edge(pfg, prv_e, pf)

  add_edge!(pfg, prv_e, pf)
  @test has_edge(pfg, prv_e, pf)
  @test !has_edge(pfg, prv_f, pf)
end

@testitem "parfactor graph edges" begin
  lv = LogVar("A", 2)
  prv_e = PRV("E", FiniteRange([true, false]), [lv])
  prv_f = PRV("F", FiniteRange(["high", "low"]), [lv])
  pf = Parfactor("pf", [prv_e, prv_f], [((true, "high"), 0.1), ((false, "low"), 0.9)])
  pfg = ParfactorGraph()

  # test add edge
  @test !add_edge!(pfg, prv_e, pf)
  @test add_prv!(pfg, prv_e)
  @test add_prv!(pfg, prv_f)
  @test add_parfactor!(pfg, pf)

  # add edge
  @test add_edge!(pfg, prv_e, pf)
  @test has_edge(pfg, prv_e, pf) && has_edge(pfg, pf, prv_e)
  @test !add_edge!(pfg, prv_e, pf)

  @test add_edge!(pfg, pf, prv_f)
  @test edges(pfg, pf) == Set([prv_e, prv_f])

  # remove edge
  @test rem_edge!(pfg, pf, prv_e)
  @test !has_edge(pfg, prv_e, pf)
  @test edges(pfg, prv_e) == Set{Parfactor}()
  @test edges(pfg, pf) == Set([prv_f])
  @test !rem_edge!(pfg, prv_e, pf)
end

@testitem "remove parfactor graph nodes (cleans edges)" begin
  lv = LogVar("A", 2)
  prv_e = PRV("E", FiniteRange([true, false]), [lv])
  prv_f = PRV("F", FiniteRange(["high", "low"]), [lv])
  pf = Parfactor("pf", [prv_e, prv_f], [((true, "high"), 0.1), ((false, "low"), 0.9)])
  pfg = ParfactorGraph()

  add_prv!(pfg, prv_e)
  add_prv!(pfg, prv_f)
  add_parfactor!(pfg, pf)
  add_edge!(pfg, prv_e, pf)
  add_edge!(pfg, prv_f, pf)

  # remove prv 
  @test rem_prv!(pfg, "E")
  @test !has_prv(pfg, "E")
  @test !has_edge(pfg, prv_e, pf)
  @test edges(pfg, pf) == Set([prv_f])
  @test !rem_prv!(pfg, "E")

  # remove prv
  @test rem_parfactor!(pfg, "pf")
  @test !has_parfactor(pfg, "pf")
  @test edges(pfg, prv_f) == Set{Parfactor}()
  @test !rem_parfactor!(pfg, "pf")
  @test numnodes(pfg) == 1
end
