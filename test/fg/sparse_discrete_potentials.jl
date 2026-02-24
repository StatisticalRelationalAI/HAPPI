if isdefined(@__MODULE__, :LanguageServer)
  @info "Using VS Code workaround..."
  include("../../src/hACP.jl")
  using .hACP
else
  using hACP
end

using Test

@testset "sparse_discrete_potentials" begin
    range = FiniteRange(Set([true, false]))
    array_potentials = [((false,), 0.4), ((true,), 0.5)]
    array_potentials2 = [((true, ), 0.3)]

    # create empty potentials
    potentials = SparseDiscretePotentials()
    @test length(potentials.dict) == 0

    # create non empty potentials
    potentials = SparseDiscretePotentials(array_potentials, [range])
    @test length(potentials.dict) == 2
    @test potentials.dict == Dict{ConfigurationIndex, Float64}([((1,),0.4), ((2,),0.5)])

    # create potential with double configuration
    @test_throws "Double Configuration: The configuration" SparseDiscretePotentials([((true,), 0.4), ((true,), 0.5)], [range])

    # summed squared potentials
    # it is asserted that the ranges are equal
    @test summed_squared_difference(SparseDiscretePotentials(array_potentials, [range]), SparseDiscretePotentials(array_potentials2, [range])) ≈ 0.2 # approx. because of flaoting point arithmetics
    ranges = [FiniteRange(Set([1, 2, 3])), FiniteRange(Set([1, 2, 3]))]
    sdp1 = SparseDiscretePotentials([((1, 2), 0.4), ((2,1), 0.5)], ranges)
    sdp2 = SparseDiscretePotentials([((1,2), 0.3), ((1,3), 0.2)], ranges)
    @test summed_squared_difference(sdp1, sdp2) ≈ 0.3 # 0.1^2 + 0.5^2 + 0.2^2

    # equality and hash
    @test SparseDiscretePotentials([((1, 2), 0.4), ((2,1), 0.5)], ranges) == SparseDiscretePotentials([((2,1), 0.5), ((1, 2), 0.4)], ranges)
    @test SparseDiscretePotentials([((1, 2), 0.4), ((2,1), 0.5)], ranges) != SparseDiscretePotentials([((2,2), 0.5), ((1, 2), 0.4)], ranges)
    @test SparseDiscretePotentials([((1, 2), 0.4), ((2,1), 0.5)], ranges) != SparseDiscretePotentials([((1, 2), 0.4)], ranges)
    @test hash(SparseDiscretePotentials([((1, 2), 0.4), ((2,1), 0.5)], ranges)) == hash(SparseDiscretePotentials([((2,1), 0.5), ((1, 2), 0.4)], ranges))
    @test hash(SparseDiscretePotentials([((1, 2), 0.4), ((2,1), 0.5)], ranges)) != hash(SparseDiscretePotentials([((2,2), 0.5), ((1, 2), 0.4)], ranges))
    @test hash(SparseDiscretePotentials([((1, 2), 0.4), ((2,1), 0.5)], ranges)) != hash(SparseDiscretePotentials([((1, 2), 0.4)], ranges))

    # absorb_evidence!
    # epid, sick, treat example StaRAI p.38
    sdp_example = SparseDiscretePotentials([((false, false, false), 5.0), ((false, false, true), 1.0), ((false, true, false), 3.0), ((false, true, true), 2.0), ((true, false, false), 5.0), ((true, false, true), 4.0), ((true, true, false), 1.0), ((true, true, true), 7.0)], [range, range, range])
    sdp_example_absorb_sick_true = SparseDiscretePotentials([((false, false), 3.0), ((false, true), 2.0), ((true, false), 1.0), ((true, true), 7.0)], [range, range])
    @test absorb_evidence(sdp_example, (nothing, true, nothing), [range, range, range]) == sdp_example_absorb_sick_true
  end