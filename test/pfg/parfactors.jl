if isdefined(@__MODULE__, :LanguageServer)
  @info "Using VS Code workaround..."
  include("../../src/hACP.jl")
  using .hACP
else
  using hACP
end

using TestItemRunner

@testitem "create parfactor" begin
  lv = LogVar("A", 2)
  prv = PRV("E", FiniteRange([true, false]), [lv])
  potentials = [((true,), 0.3), ((false,), 0.7)]

  parfactor = Parfactor("pf", [prv], potentials)
  @test name(parfactor) == "pf"
  @test prvs(parfactor) == [prv]
  @test parfactor.potentials == SparseDiscretePotentials(potentials, [range(prv)])
  @test constraint(parfactor) == TopConstraint()

  constraint = RConstraint("constraint")
  add_lvs!(constraint, [lv])
  add_assignment!(constraint, ("a_1",))
  constrained_parfactor = Parfactor("pf", [prv], SparseDiscretePotentials(potentials, [range(prv)]), constraint)
  @test name(constrained_parfactor) == "pf"
  @test prvs(constrained_parfactor) == [prv]
  @test constrained_parfactor.potentials == SparseDiscretePotentials(potentials, [range(prv)])
  @test hACP.constraint(constrained_parfactor) == constraint
end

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

@testitem "hash and equality" begin
  lv = LogVar("A", 2)
  prv = PRV("E", FiniteRange([true, false]), [lv])
  parfactor = Parfactor("pf", [prv], [((true,), 0.3), ((false,), 0.7)])
  equal_parfactor = Parfactor("pf", [PRV("E", FiniteRange([true, false]), [LogVar("A", 2)])], [((false,), 0.7), ((true,), 0.3)])

  @test parfactor == equal_parfactor
  @test hash(parfactor) == hash(equal_parfactor)
  @test parfactor != Parfactor("pf2", [prv], [((true,), 0.3), ((false,), 0.7)])
end
