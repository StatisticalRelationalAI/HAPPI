if isdefined(@__MODULE__, :LanguageServer)
  @info "Using VS Code workaround..."
  include("../../src/hACP.jl")
  using .hACP
else
  using hACP
end

using TestItemRunner

# written by ChatGPT 5.5
@testitem "deepcopy parfactor" begin
  lv = LogVar("A", [[1], [2]])
  prv = PRV("E", FiniteRange([true, false]), [lv])
  constraint = RConstraint("constraint")
  add_lvs!(constraint, [lv])
  add_assignment!(constraint, ([1],))
  parfactor = Parfactor("pf", [prv], [((true,), 0.3), ((false,), 0.7)], constraint)

  parfactor_copy = deepcopy(parfactor)

  @test parfactor_copy == parfactor
  @test parfactor_copy !== parfactor
  @test prvs(parfactor_copy) !== prvs(parfactor)
  @test parfactor_copy.potentials !== parfactor.potentials
  @test parfactor_copy.constraint !== parfactor.constraint
end
