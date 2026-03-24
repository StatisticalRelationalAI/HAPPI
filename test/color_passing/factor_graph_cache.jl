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

@testitem "is_rv_commutative" begin
    @test false
end