if isdefined(@__MODULE__, :LanguageServer)
  @info "Using VS Code workaround..."
  include("../../src/hACP.jl")
  using .hACP
else
  using hACP
end

using TestItemRunner

@testitem "create discrete prv" begin
  # TODO: continue here
  @test true
  @test rv.range == FiniteRange([true, false])
end