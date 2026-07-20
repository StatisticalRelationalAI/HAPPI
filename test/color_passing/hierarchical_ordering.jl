if isdefined(@__MODULE__, :LanguageServer)
  @info "Using VS Code workaround..."
  include("../../src/hACP.jl")
  using .hACP
else
  using hACP
end

using TestItemRunner

@testitem "distance_1DEED" begin
    vec_1 = [1,6,9] # abs(delta) = [3, 1, 7], min = [1, 6, 2] : res = [3/1, 1/6, 7/2]
    vec_2 = [4,7,2]
    vec_3 = [1,2]
    
    @test distance_1DEED(vec_1, vec_2) == 7/2
    @test distance_1DEED(vec_2, vec_1) == 7/2
    @test_throws AssertionError distance_1DEED(vec_2, vec_3)
end