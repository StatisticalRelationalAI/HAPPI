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