if isdefined(@__MODULE__, :LanguageServer)
  @info "Using VS Code workaround..."
  include("../../src/hACP.jl")
  using .hACP
else
  using hACP
end

using TestItemRunner

@testitem "create simple crv" begin
    lv1 = LogVar("A", 2)
    lv2 = LogVar("B",2)
    lv3 = LogVar("C",2)
    prv1 = PRV("prv1", FiniteRange([true, false]), [lv1])
    prv2 = PRV("prv2", FiniteRange([true, false]), [lv2])
    constraint = TopConstraint()

    # counted lv is not in prvs
    @test_throws AssertionError CRV("crv1", [prv1, prv2], Set([lv3]), constraint)
    # no prvs given
    @test_throws AssertionError CRV("crv1", Vector{PRV}([]), Set([lv1]), constraint)
    # no counted logvars given
    @test_throws AssertionError CRV("crv1", [prv1], Set(Vector{LogVar}([])), constraint)
    # mising prv from constraint
    c1 = RConstraint("lol")
    add_lvs!(c1, [lv2])
    @test_throws AssertionError CRV("crv1", [prv1], Set([lv1]), c1)

    crv1 = CRV("crv1", [prv1], Set(Vector{LogVar}([lv1])), constraint)
    @test crv1.constraint == constraint
    @test crv1.counted_logvars == Set([lv1])
    @test crv1.name == "crv1"
    @test crv1.prvs == [prv1]

    crv2 = CRV("crv2", [prv1, prv2], Set(Vector{LogVar}([lv1, lv2])), constraint)
    @test crv2.constraint == constraint
    @test crv2.counted_logvars == Set([lv1, lv2])
    @test crv2.name == "crv2"
    @test crv2.prvs == [prv1, prv2]
end

@testitem "getters of crv" begin
    lv1 = LogVar("A", 2)
    prv1 = PRV("prv1", FiniteRange([true, false]), [lv1])
    cnstr = TopConstraint()
    crv1 = CRV("crv1", [prv1], Set([lv1]), cnstr)

    @test counted_logvars(crv1) == Set([lv1])
    @test name(crv1) == "crv1"
    @test prvs(crv1) == [prv1]
    @test constraint(crv1) == cnstr
end

@testitem "range of crv" begin
    lv1 = LogVar("A", 2)
    lv2 = LogVar("B", 3)
    prv1 = PRV("prv1", FiniteRange([true, false]), [lv1])
    prv2 = PRV("prv2", FiniteRange([true, false]), [lv2])

    crv1 = CRV("crv1", [prv1], Set([lv1]), TopConstraint())
    @test Set(range(crv1).values) == Set([[0, 2], [1, 1], [2, 0]])

    crv2 = CRV("crv2", [prv1, prv2], Set([lv1, lv2]), TopConstraint())
    expected_histograms = Set(
        [[a, b, c, 6 - a - b - c] for a in 0:6 for b in 0:(6 - a) for c in 0:(6 - a - b)]
    )
    @test length(range(crv2)) == 84
    @test Set(range(crv2).values) == expected_histograms
end

@testitem "range of crv simple boolsch lv" begin
    people = LogVar("X", ["anna", "peter", "dieter"])
    attends = PRV("attends", FiniteRange([true, false]), [people])
    crv = CRV("count_attends", [attends], Set([people]), TopConstraint())
    @test Set(range(crv).values) == Set([[0, 3], [1, 2], [2, 1], [3, 0]])
end

@testitem "range of crv categorical rv" begin
    people = LogVar("X", ["anna", "peter", "dieter"])
    attends = PRV("attends", FiniteRange([1, 2, 3, 4]), [people])

    crv = CRV("count_attends", [attends], Set([people]), TopConstraint())

    expected_histograms = Set(
        [[a, b, c, 3 - a - b - c] for a in 0:3 for b in 0:(3 - a) for c in 0:(3 - a - b)]
    )

    @test Set(range(crv).values) == expected_histograms
end

@testitem "range of crv with two bound variables" begin
    people = LogVar("X", ["anna", "peter", "dieter"])
    courses = LogVar("Y", ["math", "cs"])
    attends = PRV("attends", FiniteRange([true, false]), [people, courses])

    crv = CRV("count_attends", [attends], Set([people, courses]), TopConstraint())

    @test Set(range(crv).values) == Set([[0, 6], [1, 5], [2, 4], [3, 3], [4, 2], [5, 1], [6, 0]])
end

@testitem "range of crv with two prvs sharing one counted lv" begin
    people = LogVar("X", ["anna", "peter", "dieter"])
    attends = PRV("attends", FiniteRange([true, false]), [people])
    smokes = PRV("smokes", FiniteRange([true, false]), [people])

    crv = CRV("count_attends_smokes", [attends, smokes], Set([people]), TopConstraint())

    expected_histograms = Set(
        [[a, b, c, 3 - a - b - c] for a in 0:3 for b in 0:(3 - a) for c in 0:(3 - a - b)]
    )

    print(expected_histograms)

    @test Set(range(crv).values) == expected_histograms
end

@testitem "hash and equality" begin
    lv1 = LogVar("A", 2)
    lv2 = LogVar("B",2)
    lv3 = LogVar("C",2)
    prv1 = PRV("prv1", FiniteRange([true, false]), [lv1])
    prv2 = PRV("prv2", FiniteRange([true, false]), [lv2])
    constraint = TopConstraint()

    crv = CRV("abc", [prv1, prv2], Set([lv1]), constraint)
    equal_crv = CRV("abc", [PRV("prv1", FiniteRange([true, false]), [LogVar("A", 2)]), PRV("prv2", FiniteRange([true, false]), [LogVar("B",2)])],  Set([LogVar("A", 2)]), TopConstraint())
    @test crv == equal_crv
    @test hash(crv) == hash(equal_crv)
    @test crv !=  CRV("ab2c", [prv1, prv2],  Set([lv1]), constraint)
    @test crv !=  CRV("abc", [prv1], Set([lv1]), constraint)
    @test crv !=  CRV("abc", [prv1, prv2],  Set([lv2]), constraint)
    @test crv !=  CRV("abc", [prv1, prv2],  Set([lv1]), RConstraint("lol"))
end

@testitem "deepcopy crv" begin
    lv = LogVar("A", [[1], [2]])
    prv = PRV("prv1", FiniteRange([true, false]), [lv])
    constraint = RConstraint("constraint")
    add_lvs!(constraint, [lv])
    add_assignment!(constraint, ([1],))
    crv = CRV("crv1", [prv], Set([lv]), constraint)

    crv_copy = deepcopy(crv)

    @test crv_copy == crv
    @test crv_copy !== crv
    @test prvs(crv_copy) !== prvs(crv)
    @test counted_logvars(crv_copy) !== counted_logvars(crv)
    @test crv_copy.constraint !== crv.constraint
end
