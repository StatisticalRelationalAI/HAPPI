if isdefined(@__MODULE__, :LanguageServer)
  @info "Using VS Code workaround..."
  include("../../src/hACP.jl")
  using .hACP
else
  using hACP
end

using TestItemRunner

@testitem "create constraint and test add" begin
    constraint = RConstraint("test_constraint")
    @test constraint.name == "test_constraint"
    @test constraint.lvs == []
    @test constraint.assignments == Set([])
end

@testitem "add lvs" begin
    constraint = RConstraint("test_constraint")

    # add logvar
    lv_a = LogVar("A", ["Peter", "Anette"])
    add_lvs!(constraint, [lv_a, lv_a, lv_a])
    @test constraint.name == "test_constraint"
    @test constraint.lvs == [lv_a]
    @test constraint.assignments == Set([])

    lv_b = LogVar("B", ["adsADS", "asdads"])
    add_lvs!(constraint, [lv_b])
    @test constraint.name == "test_constraint"
    @test constraint.lvs == [lv_a, lv_b]
    @test constraint.assignments == Set([])

    # existing assignments prevent
    add_assignment!(constraint, ("Peter", "asdads"))
    lv_c = LogVar("C", ["adsADS", "asdads"])
    @test_throws AssertionError add_lvs!(constraint, [lv_c])
end

@testitem "add assignment" begin
  # top constraint
  constraint = RConstraint("empty_constraint")
  @test_throws AssertionError add_assignment!(constraint, (1,2,3))

  constraint = RConstraint("test_constraint")
  lv_a = LogVar("A", ["Peter", "Anette"])
  lv_b = LogVar("B", ["adsADS", "asdads"])
  add_lvs!(constraint, [lv_a, lv_b])

  # add assignment
  add_assignment!(constraint, ("Peter", "asdads"))
  @test constraint.assignments == Set([("Peter", "asdads")])

  # no double entries are allowed
  add_assignment!(constraint, ("Peter", "asdads"))
  @test constraint.assignments == Set([("Peter", "asdads")])
end

@testitem "hash/equality" begin
  c1 = RConstraint("lol")
  @test c1 == RConstraint("lol")
  @test c1 != RConstraint("lol1")
  add_lvs!(c1, [LogVar("A", 2), LogVar("B", 2)])
  c2 = RConstraint("lol")
  @test c1 !=  RConstraint("lol")
  add_lvs!(c2, [LogVar("A", 2)])
  @test c1 != c2
  add_lvs!(c2, [LogVar("B", 2)])
  @test c1 == c2
  add_assignment!(c1, ("a_1", "b_2"))
  @test c1 != c2
  add_assignment!(c2, ("a_1", "b_2"))
  @test c1 == c2

  c1 = RConstraint("lol")
  @test hash(c1) == hash(RConstraint("lol"))
  @test hash(c1) != hash(RConstraint("lol1"))
  add_lvs!(c1, [LogVar("A", 2), LogVar("B", 2)])
  c2 = RConstraint("lol")
  @test hash(c1) !=  hash(RConstraint("lol"))
  add_lvs!(c2, [LogVar("A", 2)])
  @test hash(c1) != hash(c2)
  add_lvs!(c2, [LogVar("B", 2)])
  @test hash(c1) == hash(c2)
  add_assignment!(c1, ("a_1", "b_2"))
  @test hash(c1) != hash(c2)
  add_assignment!(c2, ("a_1", "b_2"))
  @test hash(c1) == hash(c2)
end

@testitem "deepcopy restriction constraint" begin
  constraint = RConstraint("test_constraint")
  lv = LogVar("A", [[1], [2]])
  add_lvs!(constraint, [lv])
  add_assignment!(constraint, ([1],))

  constraint_copy = deepcopy(constraint)

  @test constraint_copy == constraint
  @test constraint_copy !== constraint
  @test logvars(constraint_copy) !== logvars(constraint)
  @test constraint_copy.assignments !== constraint.assignments
end
