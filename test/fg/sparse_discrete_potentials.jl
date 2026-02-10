if isdefined(@__MODULE__, :LanguageServer)
  @info "Using VS Code workaround..."
  include("../../src/hACP.jl")
  using .hACP
else
  using hACP
end

using Test

@testset "sparse_discrete_potentials" begin
    # test potentials to ranges
    potentials = [([false], 0.5), ([true], 0.5)]
end