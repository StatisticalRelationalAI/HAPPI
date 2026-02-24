if isdefined(@__MODULE__, :LanguageServer)
  @info "Using VS Code workaround..."
  include("../../src/hACP.jl")
  using .hACP
else
  using hACP
end

using Test

@testset "factor_graph" begin
    # create empty Factor Graph
    fg = FactorGraph()
    @test fg.rvs == Dict() && fg.factors == Dict() && fg.factor_edges == Dict() && fg.rv_edges == Dict()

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

    # rvs, numrvs
    fg = FactorGraph()
    @test collect(rvs(fg)) == []
    @test numrvs(fg) == 0
    add_rv!(fg, DiscreteRV("A"))
    @test collect(rvs(fg)) == [DiscreteRV("A")]
    @test numrvs(fg) == 1

    # get_rv
    fg = FactorGraph()
    @test isnothing(get_rv(fg, "A"))
    add_rv!(fg, DiscreteRV("A"))
    @test get_rv(fg, "A") == DiscreteRV("A")
end