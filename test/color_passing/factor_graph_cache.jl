if isdefined(@__MODULE__, :LanguageServer)
  @info "Using VS Code workaround..."
  include("../../src/hACP.jl")
  using .hACP
else
  using hACP
end

using TestItemRunner

@testitem "create empty fgc" begin
    fgc = FactorGraphCache(0.1)
    @test fgc.commutative_args_cache == Dict()
    @test fgc.histogram_cache == Dict()
    @test fgc.epsilon == 0.1
end

@testitem "buildhistograms" begin
  # simple expamle of symetric factor with two binary rvs
  rv_a = DiscreteRV("A")
  rv_b = DiscreteRV("B")
  f_1 = DiscreteFactor("f1", [rv_a, rv_b], [((true, true), 0.5), ((true, false), 10.2), ((false, true), 10.2), ((false, false), 30.4)])
  expected_histogram = Dict((2, 0) => 0.5, (1,1) => 10.2, (0, 2) => 30.4)
  @test hACP.buildhistograms(f_1, [rv_a, rv_b]) == expected_histogram

  
end

@testitem "is_rv_commutative" begin
    @test false
end