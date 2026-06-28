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

@testitem "parfactor name, prvs, and logvars" begin
  lv_a = LogVar("A", 2)
  lv_b = LogVar("B", 2)
  prv_e = PRV("E", FiniteRange([true, false]), [lv_a])
  prv_f = PRV("F", FiniteRange(["high", "low"]), [lv_b])
  initial_potentials = [((true, "high"), 0.1), ((false, "low"), 0.9)]
  parfactor = Parfactor("pf", [prv_e, prv_f], initial_potentials)

  @test name(parfactor) == "pf"
  @test prvs(parfactor) == [prv_e, prv_f]
  @test logvars(parfactor) == Set([lv_a, lv_b])

end

@testitem "parfactor potentials" begin
  lv_a = LogVar("A", 2)
  lv_b = LogVar("B", 2)
  prv_e = PRV("E", FiniteRange([true, false]), [lv_a])
  prv_f = PRV("F", FiniteRange(["high", "low"]), [lv_b])
  initial_potentials = [((true, "high"), 0.1), ((false, "low"), 0.9)]
  parfactor = Parfactor("pf", [prv_e, prv_f], initial_potentials)

  @test potentials(parfactor) == SparseDiscretePotentials(initial_potentials, range.([prv_e, prv_f]))
  @test potential(parfactor, (true, "high")) == 0.1
  @test isnothing(potential(parfactor, (true, "low")))
  @test isnothing(potential(parfactor, ("invalid", "high")))
end

@testitem "set parfactor potentials" begin
  lv_a = LogVar("A", 2)
  lv_b = LogVar("B", 2)
  prv_e = PRV("E", FiniteRange([true, false]), [lv_a])
  prv_f = PRV("F", FiniteRange(["high", "low"]), [lv_b])
  parfactor = Parfactor("pf", [prv_e, prv_f], [((true, "high"), 0.1), ((false, "low"), 0.9)])

  new_potentials = SparseDiscretePotentials([((true, "low"), 0.4), ((false, "high"), 0.6)], range.([prv_e, prv_f]))
  @test set_potentials!(parfactor, new_potentials)
  @test potentials(parfactor) == new_potentials
  @test potential(parfactor, (true, "low")) == 0.4
  @test isnothing(potential(parfactor, (true, "high")))

  invalid_potentials = SparseDiscretePotentials()
  invalid_potentials.dict[(1, 2, 1)] = 1.0
  @test !set_potentials!(parfactor, invalid_potentials)
  @test potentials(parfactor) == new_potentials
end

@testitem "parfactor constraint" begin
  lv_a = LogVar("A", 2)
  prv = PRV("E", FiniteRange([true, false]), [lv_a])
  parfactor = Parfactor("pf", [prv], [((true,), 0.3), ((false,), 0.7)])

  @test hACP.constraint(parfactor) == TopConstraint()
  new_constraint = RConstraint("constraint")
  add_lvs!(new_constraint, [lv_a])
  add_assignment!(new_constraint, ("a_1",))
  set_constraint!(parfactor, new_constraint)
  @test hACP.constraint(parfactor) == new_constraint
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
