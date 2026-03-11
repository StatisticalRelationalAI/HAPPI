if isdefined(@__MODULE__, :LanguageServer)
  @info "Using VS Code workaround..."
  include("../../src/hACP.jl")
  using .hACP
else
  using hACP
end

using Test

function add_one_rv!(fg::FactorGraph, rv_name = "A")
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

@testset "factor_graph" begin
    # create empty Factor Graph
    fg = FactorGraph()
    @test fg.rvs == Dict() && fg.factors == Dict() && fg.factor_edges == Dict() && fg.rv_edges == Dict()

    # numnodes, numrvs, numfactors
    fg = FactorGraph()
    @test numnodes(fg) == 0 && numrvs(fg) == 0 && numfactors(fg) == 0
    rv_a = add_one_rv!(fg)
    @test numnodes(fg) == 1 && numrvs(fg) == 1 && numfactors(fg) == 0
    add_factor!(fg, DiscreteFactor("f1", [rv_a], [((false,), 2.3), ((true,), 1.7)]))
    @test numnodes(fg) == 2 && numrvs(fg) == 1 && numfactors(fg) == 1
    
    """
    # index_rv, index_factor
    fg = FactorGraph()
    @test isnothing(index_rv(fg, "A"))
    @test isnothing(index_factor(fg, "f1"))
    add_one_rv_and_factor!(fg)
    add_rv!(fg, DiscreteRV("RV1"))
    add_factor!(fg, DiscreteFactor("FAC1", [get_rv(fg, "RV1")], [((false,), 74.1), ((true,), 3.12)]))
    @test index_rv(fg, "A") == 1
    @test index_factor(fg, "f1") == 1
    @test index_rv(fg, "RV1") == 2
    @test index_factor(fg, "FAC1") == 2
    @test isnothing(index_rv(fg, "B"))
    @test isnothing(index_factor(fg, "f2"))
    """

    # add rvs!, has_rv
    fg = FactorGraph()
    @test has_rv(fg, "A") == false
    @test add_rv!(fg, DiscreteRV("A")) == true
    @test has_rv(fg, "A") == true
    @test length(keys(fg.rvs)) == 1 
    @test get(fg.rvs, "A", nothing) == DiscreteRV("A")
    @test fg.rv_edges == Dict("A" => Set())
    @test fg.factors == Dict() 
    @test fg.factor_edges == Dict()
    @test add_rv!(fg, DiscreteRV("A")) == false # name already taken

    # rvs
    fg = FactorGraph()
    @test collect(rvs(fg)) == []
    add_rv!(fg, DiscreteRV("A"))
    @test collect(rvs(fg)) == [DiscreteRV("A")]

    # get_rv
    fg = FactorGraph()
    @test isnothing(get_rv(fg, "A"))
    rv_a = DiscreteRV("A")
    add_rv!(fg, rv_a)
    @test get_rv(fg, "A") == DiscreteRV("A")

    # add_factor!, has_factor
    fg = FactorGraph()
    add_rv!(fg, DiscreteRV("A"))
    f1 = DiscreteFactor("f1", [rv_a], [((false,), 2.3), ((true,), 1.7)])
    @test add_factor!(fg, f1) == true
    @test fg.factors["f1"] == f1 && fg.factor_edges["f1"] == Set(["A"]) && fg.rv_edges["A"] == Set(["f1"]) && length(fg.rv_edges) == 1
    @test add_factor!(fg, DiscreteFactor("f1", [rv_a], [((false,), 2.3), ((true,), 1.7)])) == false # name already exists
    
    # factors
    fg = FactorGraph()
    @test isempty(collect(factors(fg)))
    (rv_a, f1) = add_one_rv_and_factor!(fg)
    @test collect(factors(fg)) == [f1]

    # rem_rv!
    @test rem_rv!(fg, "B") == false # B does not exist
    add_rv!(fg, DiscreteRV("C", FiniteRange(Set([1,2,3]))))
    @test rem_rv!(fg, "C") == true 
    @test has_rv(fg, "C") == false 
    @test haskey(fg.rv_edges, "C") == false
    @test !any(x -> x == "C", values(fg.factor_edges))
    
    # when it is connected to any factors
    add_rv!(fg, DiscreteRV("C", FiniteRange(Set([1,2,3]))))
    # TODO: write test here

    # edges, connected_factors, connected_rvs
    fg = FactorGraph()
    @test connected_rvs(fg, f1) == Set() && connected_factors(fg, rv_a) == Set()
    @test edges(fg, rv_a) == Set() && edges(fg, f1) == Set()
    (rv_a, f1) = add_one_rv_and_factor!(fg)
    @test connected_rvs(fg, f1) == Set([rv_a]) && connected_factors(fg, rv_a) == Set([f1])
    @test edges(fg, rv_a) == Set([f1]) && edges(fg, f1) == Set([rv_a])

end