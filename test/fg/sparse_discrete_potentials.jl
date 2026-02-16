if isdefined(@__MODULE__, :LanguageServer)
  @info "Using VS Code workaround..."
  include("../../src/hACP.jl")
  using .hACP
else
  using hACP
end

using Test

@testset "sparse_discrete_potentials" begin
    # range = FiniteRange(Set([true, false]))
    # array_potentials = [((false), 0.4), ((true), 0.5)]

    # create empty potentials
    # potentials = SparseDiscretePotentials([range, ])
    # @test potentials.ranges[1].values == [false, true]
    # @test length(potentials.dict) == 0

    # create non empty potentials
    # potentials = SparseDiscretePotentials(array_potentials)
    # @test potentials.ranges[1].values == [false, true]
    # @test length(potentials.dict) == 2
  end