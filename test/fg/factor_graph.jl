if isdefined(@__MODULE__, :LanguageServer)
  @info "Using VS Code workaround..."
  include("../../src/hACP.jl")
  using .hACP
else
  using hACP
end

using TestItemRunner

@testsnippet TestSetupSnippetFG begin
  function add_one_rv!(fg::FactorGraph, rv_name="A")
    rv_a = DiscreteRV(rv_name)
    add_rv!(fg, rv_a)
    return rv_a
  end

  function add_one_rv_and_factor!(fg::FactorGraph)
    rv_a = add_one_rv!(fg)
    f1 = DiscreteFactor("f1", [rv_a], [((false,), 2.3), ((true,), 1.7)])
    add_factor!(fg, f1)
    return rv_a, f1
  end
end

@testitem "create empty factor graph" begin
  fg = FactorGraph()
  @test fg.rvs == Dict()
  @test fg.factors == Dict()
  @test fg.factor_edges == Dict()
  @test fg.rv_edges == Dict()
end

@testitem "numnodes, numrvs, numfactors" setup=[TestSetupSnippetFG] begin
  fg = FactorGraph()
  @test numnodes(fg) == 0 && numrvs(fg) == 0 && numfactors(fg) == 0
  rv_a = add_one_rv!(fg)
  @test numnodes(fg) == 1 && numrvs(fg) == 1 && numfactors(fg) == 0
  add_factor!(fg, DiscreteFactor("f1", [rv_a], [((false,), 2.3), ((true,), 1.7)]))
  @test numnodes(fg) == 2 && numrvs(fg) == 1 && numfactors(fg) == 1
end

@testitem "add rvs!" begin
  fg = FactorGraph()
  # add rv to empty fg
  @test add_rv!(fg, DiscreteRV("A")) == true
  @test length(keys(fg.rvs)) == 1
  @test get(fg.rvs, "A", nothing) == DiscreteRV("A")
  @test fg.rv_edges == Dict("A" => Set())
  @test fg.factors == Dict()
  @test fg.factor_edges == Dict()

  # rv name already taken
  @test add_rv!(fg, DiscreteRV("A")) == false
end

@testitem "has_rv" begin
    fg = FactorGraph()
    @test has_rv(fg, "A") == false
    fg.rvs["A"] = DiscreteRV("A")
	  fg.rv_edges["A"] = Set()
    @test has_rv(fg, "A") == true
end

@testitem "rvs" begin
  fg = FactorGraph()
  @test collect(rvs(fg)) == []
  add_rv!(fg, DiscreteRV("A"))
  @test collect(rvs(fg)) == [DiscreteRV("A")]
end

@testitem "get_rv" begin
  fg = FactorGraph()
  @test isnothing(get_rv(fg, "A"))
  rv_a = DiscreteRV("A")
  add_rv!(fg, rv_a)
  @test get_rv(fg, "A") == DiscreteRV("A")
end

@testitem "add_factor!" begin
  fg = FactorGraph()
  rv_a = DiscreteRV("A")
  f1 = DiscreteFactor("f1", [rv_a], [((false,), 2.3), ((true,), 1.7)])

  # rv is not present in FactorGraph
  @test add_factor!(fg, f1) == false

  # rv is given in FG
  add_rv!(fg, rv_a)
  @test add_factor!(fg, f1) == true
  @test fg.factors["f1"] == f1 && fg.factor_edges["f1"] == Set(["A"]) && fg.rv_edges["A"] == Set(["f1"]) && length(fg.rv_edges) == 1

  # factor name already exists
  @test add_factor!(fg, DiscreteFactor("f1", [rv_a], [((false,), 2.3), ((true,), 1.7)])) == false 
end

@testitem "has_factor, get_factor" begin
  fg = FactorGraph()

  @test has_factor(fg, "A") == false
  @test has_factor(fg,"f1") == false
  @test isnothing(get_factor(fg, "A"))
  @test isnothing(get_factor(fg, "f1"))

  rv_a = DiscreteRV("A")
  add_rv!(fg, rv_a)
  f1 = DiscreteFactor("f1", [rv_a], [((false,), 2.3), ((true,), 1.7)])
  add_factor!(fg, f1)

  @test has_factor(fg, "A") == false
  @test has_factor(fg,"f1") == true
  @test isnothing(get_factor(fg, "A"))
  @test get_factor(fg, "f1") == f1
end

@testitem "factors" setup=[TestSetupSnippetFG] begin
  fg = FactorGraph()
  @test isempty(collect(factors(fg)))
  (rv_a, f1) = add_one_rv_and_factor!(fg)
  @test collect(factors(fg)) == [f1]
end

@testitem "rem_rv!" begin
  fg = FactorGraph()
  @test rem_rv!(fg, "B") == false # B does not exist
  add_rv!(fg, DiscreteRV("C", FiniteRange([1, 2, 3])))
  @test rem_rv!(fg, "C") == true
  @test has_rv(fg, "C") == false
  @test haskey(fg.rv_edges, "C") == false
  @test !any(x -> x == "C", values(fg.factor_edges))
end

@testitem "rem_rv! rv connected to factor" setup=[TestSetupSnippetFG] begin
  fg = FactorGraph()
  (rv_a, f1) = add_one_rv_and_factor!(fg)
  @test rem_rv!(fg, name(rv_a)) == false
  @test has_rv(fg, "A") == true
  @test fg.rv_edges["A"] == Set(["f1"])
  @test fg.factor_edges["f1"] == Set(["A"])
end

@testitem "rem_factor!" setup=[TestSetupSnippetFG] begin
  fg = FactorGraph()
  @test rem_factor!(fg, "f1") == false
  (rv_a, f1) = add_one_rv_and_factor!(fg)
  @test rem_factor!(fg, "f1") == true
  @test length(fg.factors) == 0
  @test haskey(fg.factor_edges, "f1") == false
  @test fg.rv_edges["A"] == Set()
end

@testitem "edges, connected_factors, connected_rvs" setup=[TestSetupSnippetFG] begin
  fg = FactorGraph()
  rv_a = DiscreteRV("A")
  f1 = DiscreteFactor("f1", [rv_a], [((false,), 2.3), ((true,), 1.7)])

  @test connected_rvs(fg, f1) == Set() && connected_factors(fg, rv_a) == Set()
  @test edges(fg, rv_a) == Set() && edges(fg, f1) == Set()
  add_rv!(fg, rv_a)
  add_factor!(fg, f1)
  
  @test connected_rvs(fg, f1) == Set([rv_a]) && connected_factors(fg, rv_a) == Set([f1])
  @test edges(fg, rv_a) == Set([f1]) && edges(fg, f1) == Set([rv_a])
end

@testitem "has_edge" setup=[TestSetupSnippetFG] begin
  fg = FactorGraph()
  rv_a = DiscreteRV("A")
  f1 = DiscreteFactor("f1", [rv_a], [((false,), 2.3), ((true,), 1.7)])

  # both nodes are not given or just rv
  @test has_edge(fg, f1, rv_a) == false
  add_rv!(fg, rv_a)
  @test has_edge(fg, f1, rv_a) == false

  # nodes are connected and given
  add_factor!(fg, f1)
  @test has_edge(fg, f1, rv_a) == true

  # nodes are given but not connected
  rv_b = DiscreteRV("B")
  add_rv!(fg, rv_b)
  @test has_edge(fg, f1, rv_b) == false
end

@testitem "add_edge!" setup=[TestSetupSnippetFG] begin
  fg = FactorGraph()
  rv_a = DiscreteRV("A")
  rv_b = DiscreteRV("B")
  f1 = DiscreteFactor("f1", [rv_a], [((false,), 2.3), ((true,), 1.7)])

  add_rv!(fg, rv_a)
  add_rv!(fg, rv_b)
  add_factor!(fg, f1)

  # edge exists already
  @test add_edge!(fg, f1, rv_a) == false

  # new edge
  @test add_edge!(fg, f1, rv_b) == true
  @test fg.factor_edges["f1"] == Set(["A", "B"])
  @test fg.rv_edges["A"] == Set(["f1"])
  @test fg.rv_edges["B"] == Set(["f1"])
end

@testitem "rem_edge!" setup=[TestSetupSnippetFG] begin
  fg = FactorGraph()
  rv_a = DiscreteRV("A")
  rv_b = DiscreteRV("B")
  f1 = DiscreteFactor("f1", [rv_a], [((false,), 2.3), ((true,), 1.7)])

  # remove edge on empty FactorGraph
  @test rem_edge!(fg, rv_a, f1) == false

  add_rv!(fg, rv_a)
  add_rv!(fg, rv_b)
  add_factor!(fg, f1)
  add_edge!(fg, f1, rv_b)

  # remove edge from A to f1
  @test rem_edge!(fg, f1, rv_a) == true
  @test fg.factor_edges["f1"] == Set(["B"])
  @test fg.rv_edges["A"] == Set([])
  @test fg.rv_edges["B"] == Set(["f1"])

  # remove edge from B to f1
  @test rem_edge!(fg, f1, rv_b) == true
  @test fg.factor_edges["f1"] == Set([])
  @test fg.rv_edges["A"] == Set([])
  @test fg.rv_edges["B"] == Set([])
end

@testitem "add_rv! same range" setup=[TestSetupSnippetFG] begin
  fg = FactorGraph()
  rv_a = DiscreteRV("A", FiniteRange(["1", "2", "3"]))
  rv_b = DiscreteRV("B", FiniteRange(["3", "2", "1"]))

  @assert rv_a.range == rv_b.range && rv_a != rv_b
  @assert rv_a.range.values == ["1", "2", "3"]
  @assert rv_b.range.values == ["3", "2", "1"]
  add_rv!(fg, rv_a)
  add_rv!(fg, rv_b)
  # adapted the range of rv_b
  @assert rv_a.range.values == ["1", "2", "3"]
  @assert rv_b.range.values == ["1", "2", "3"]
end

@testitem "deepcopy factor graph" begin
  fg = FactorGraph()
  rv_a = DiscreteRV("A", FiniteRange([[1], [2]]))
  add_rv!(fg, rv_a)
  add_factor!(fg, DiscreteFactor("f1", [rv_a], [(([1],), 0.3), (([2],), 0.7)]))

  fg_copy = deepcopy(fg)

  @test fg_copy == fg
  @test fg_copy !== fg
  @test fg_copy.rvs !== fg.rvs
  @test fg_copy.factors !== fg.factors
  @test fg_copy.rv_edges !== fg.rv_edges
  @test fg_copy.factor_edges !== fg.factor_edges
end

@testitem "hash and equality" begin
  fg = FactorGraph()
  rv_a = DiscreteRV("A", FiniteRange([[1], [2]]))
  add_rv!(fg, rv_a)
  add_factor!(fg, DiscreteFactor("f1", [rv_a], [(([1],), 0.3), (([2],), 0.7)]))

  fg_copy = deepcopy(fg)

  @test fg == fg_copy
  @test hash(fg) == hash(fg_copy)

  # different rv
  add_rv!(fg_copy, DiscreteRV("B"))
  @test fg != fg_copy

  # different potential for factor
  fg_different_factor = deepcopy(fg)
  set_potentials!(get_factor(fg_different_factor, "f1"), SparseDiscretePotentials([(([1],), 0.4), (([2],), 0.6)], [range(rv_a)]))
  @test fg != fg_different_factor

  # different edge
  fg_different_edge = deepcopy(fg)
  fg_different_edge.factor_edges["f1"] = Set{String}()
  @test fg != fg_different_edge
end
