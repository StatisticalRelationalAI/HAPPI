if isdefined(@__MODULE__, :LanguageServer)
  @info "Using VS Code workaround..."
  include("../../src/hACP.jl")
  using .hACP
else
  using hACP
end

using Test

@testset "range_functions" begin
    finite_range1 = FiniteRange(Set([false]))
    finite_range2 = FiniteRange(Set([false, 5]))
    finite_range3 = FiniteRange(Set([true, false]))

    @test length(finite_range1) == 1
    @test length(finite_range2) == 2

    @test isnothing(index(finite_range3, "true"))
    @test index(finite_range3, true) == 2
    @test index(finite_range3, false) == 1

    @test value(finite_range3, 1) == false
    @test value(finite_range3, 2) == true
    @test isnothing(value(finite_range3, 3))
end