if isdefined(@__MODULE__, :LanguageServer)
  @info "Using VS Code workaround..."
  include("../../src/hACP.jl")
  using .hACP
else
  using hACP
end

using TestItemRunner

@testitem "create empty potentials" begin
    potentials = SparseDiscretePotentials()
    @test length(potentials.dict) == 0
end

@testitem "create non empty potentials" begin
  potentials = SparseDiscretePotentials([((false,), 0.4), ((true,), 0.5)], [FiniteRange([true, false])])
  @test length(potentials.dict) == 2
  @test potentials.dict == Dict{ConfigurationIndex, Float64}([((2,),0.4), ((1,),0.5)])
end

@testitem "create potential with double configuration" begin
  @test_throws "Double Configuration: The configuration" SparseDiscretePotentials([((true,), 0.4), ((true,), 0.5)], [FiniteRange([true, false])])
end

# it is asserted that the ranges are equal
@testitem "summed squared potentials" begin
  bool_range = FiniteRange([true, false])
  array_potentials = [((false,), 0.4), ((true,), 0.5)]
  array_potentials2 = [((true, ), 0.3)]

  @test summed_squared_difference(SparseDiscretePotentials(array_potentials, [bool_range]), SparseDiscretePotentials(array_potentials2, [bool_range])) ≈ 0.2 # approx. because of flaoting point arithmetics
  ranges = [FiniteRange([1, 2, 3]), FiniteRange([1, 2, 3])]
  sdp1 = SparseDiscretePotentials([((1, 2), 0.4), ((2,1), 0.5)], ranges)
  sdp2 = SparseDiscretePotentials([((1,2), 0.3), ((1,3), 0.2)], ranges)
  @test summed_squared_difference(sdp1, sdp2) ≈ 0.3 # 0.1^2 + 0.5^2 + 0.2^2
end

@testitem "equality and hash" begin
  ranges = [FiniteRange([1, 2, 3]), FiniteRange([1, 2, 3])]
  @test SparseDiscretePotentials([((1, 2), 0.4), ((2,1), 0.5)], ranges) == SparseDiscretePotentials([((2,1), 0.5), ((1, 2), 0.4)], ranges)
  @test SparseDiscretePotentials([((1, 2), 0.4), ((2,1), 0.5)], ranges) != SparseDiscretePotentials([((2,2), 0.5), ((1, 2), 0.4)], ranges)
  @test SparseDiscretePotentials([((1, 2), 0.4), ((2,1), 0.5)], ranges) != SparseDiscretePotentials([((1, 2), 0.4)], ranges)
  @test hash(SparseDiscretePotentials([((1, 2), 0.4), ((2,1), 0.5)], ranges)) == hash(SparseDiscretePotentials([((2,1), 0.5), ((1, 2), 0.4)], ranges))
end

@testitem "deepcopy sparse discrete potentials" begin
  using hACP

  ranges = [FiniteRange([1, 2, 3]), FiniteRange([1, 2, 3])]
  sdp = SparseDiscretePotentials([((1, 2), 0.4), ((2,1), 0.5)], ranges)
  sdp_copy = deepcopy(sdp)

  @test sdp_copy == sdp
  @test sdp_copy !== sdp
  @test sdp_copy.dict !== sdp.dict

  sdp_copy.dict[(1, 2)] = 0.9
  @test sdp.dict[(1, 2)] == 0.4
  @test sdp_copy.dict[(1, 2)] == 0.9
end

@testitem "absorb evidence" begin
  bool_range = FiniteRange([true, false])

  # epid, sick, treat example StaRAI p.38
  sdp_example = SparseDiscretePotentials([((false, false, false), 5.0), ((false, false, true), 1.0), ((false, true, false), 3.0), ((false, true, true), 2.0), ((true, false, false), 5.0), ((true, false, true), 4.0), ((true, true, false), 1.0), ((true, true, true), 7.0)], [bool_range, bool_range, bool_range])
  sdp_example_absorb_sick_true = SparseDiscretePotentials([((false, false), 3.0), ((false, true), 2.0), ((true, false), 1.0), ((true, true), 7.0)], [bool_range, bool_range])
  @test absorb_evidence(sdp_example, (nothing, true, nothing), [bool_range, bool_range, bool_range]) == sdp_example_absorb_sick_true
end

@testitem "sum out" begin
  bool_range = FiniteRange([true, false])

  sdp_example = SparseDiscretePotentials([((false, false, false), 120.0), ((false, false, true), 120.0), ((false, true, false), 45.0), ((false, true, true), 48.0), ((true, false, false), 168.0), ((true, false, true), 40.0), ((true, true, false), 63.0), ((true, true, true), 16.0)], [bool_range, bool_range, bool_range])
  sdp_example_sum_sick = SparseDiscretePotentials([((false, false), 240.0), ((false, true), 93.0), ((true, false), 208.0), ((true, true), 79.0)], [bool_range, bool_range])
  @test sum_out(sdp_example, 3) == sdp_example_sum_sick
end

@testitem "is_valid" begin
  bool_range = FiniteRange([true, false])
  sdp_example = SparseDiscretePotentials([((false, false, false), 120.0), ((false, false, true), 120.0), ((false, true, false), 45.0), ((false, true, true), 48.0), ((true, false, false), 168.0), ((true, false, true), 40.0), ((true, true, false), 63.0), ((true, true, true), 16.0)], [bool_range, bool_range, bool_range])
  
  # empty sdps are always valid
  @test is_valid(SparseDiscretePotentials(), [bool_range]) 
  @test is_valid(SparseDiscretePotentials(), [bool_range, bool_range, bool_range])

  # test for valid ranges
  @test is_valid(sdp_example, [bool_range, bool_range, bool_range])
  # this is compatible because the indexrange of [true, false] = [1,2] is included in  indexrange of [3, 4, 6] = [1, 2, 3]
  @test is_valid(sdp_example, [bool_range, bool_range, FiniteRange([3, 4, 6]) ]) == true

  # test for invalid ranges
  @test is_valid(sdp_example, [bool_range, bool_range, bool_range, bool_range]) == false # one rv to much
  @test is_valid(sdp_example, [bool_range, bool_range, FiniteRange([3]) ]) == false # rv with to small indexrange
end

@testitem "get_potential" begin
  bool_range = FiniteRange([false, true])
  sdp_example = SparseDiscretePotentials([((false, false, false), 120.0), ((false, false, true), 125.0), ((false, true, false), 45.0), ((false, true, true), 48.0), ((true, false, false), 168.0), ((true, false, true), 40.0), ((true, true, false), 63.0), ((true, true, true), 16.0)], [bool_range, bool_range, bool_range])

  @test isnothing(get_potential(sdp_example, (1,)))
  @test isnothing(get_potential(sdp_example, (5,6)))
  @test isnothing(get_potential(sdp_example, (1,1,1,1)))
  @test get_potential(sdp_example, (1,1,1)) == 120.0
  @test get_potential(sdp_example, (1,1,2)) == 125.0
  @test get_potential(sdp_example, (1,2,1)) == 45.0
  @test get_potential(sdp_example, (1,2,2)) == 48.0
  @test get_potential(sdp_example, (2,1,1)) == 168.0
  @test get_potential(sdp_example, (2,1,2)) == 40.0
  @test get_potential(sdp_example, (2,2,1)) == 63.0
  @test get_potential(sdp_example, (2,2,2)) == 16.0
end
