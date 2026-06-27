if isdefined(@__MODULE__, :LanguageServer)
  @info "Using VS Code workaround..."
  include("../../src/hACP.jl")
  using .hACP
else
  using hACP
end

using TestItemRunner

@testitem "create boolean discrete prv" begin
  prv = PRV("A")
  @test prv.rv.name == "A"
  @test prv.rv.range == FiniteRange([true, false])
  @test prv.logvars == []
end

@testitem "create non boolean prv" begin
  fr = FiniteRange([1, 2, 3])
  prv = PRV("B", fr)
  @test prv.rv.name == "B"
  @test prv.rv.range == fr
  @test prv.logvars == []

  logvars = [LogVar("A", 4)]
  prv2 = PRV("C", fr, logvars)
  @test prv2.rv.name == "C"
  @test prv2.rv.range == fr
  @test prv2.logvars == logvars
end

@testitem "name and range" begin
  fr = FiniteRange([1, 2, 3])
  rv = PRV("B", fr)
  @test name(rv) == "B"
  @test range(rv) == fr
end

@testitem "hash and equality" begin
  prv = PRV("E", FiniteRange([1, 2, 3]))
  @test prv == PRV("E", FiniteRange([1, 2, 3]))
  @test prv != PRV("F", FiniteRange([1, 2, 3]))
  @test prv != PRV("E", FiniteRange([1, 2, 4]))
  @test hash(prv) == hash(PRV("E", FiniteRange([1, 2, 3])))

  lv = LogVar("A", 2)
  prv_with_logvar = PRV("E", FiniteRange([1, 2, 3]), [lv])
  @test prv_with_logvar == PRV("E", FiniteRange([1, 2, 3]), [LogVar("A", 2)])
  @test prv_with_logvar != PRV("E", FiniteRange([1, 2, 3]), [LogVar("B", 2)])
  @test hash(prv_with_logvar) == hash(PRV("E", FiniteRange([1, 2, 3]), [LogVar("A", 2)]))
end

@testitem "deepcopy prv" begin
  lv = LogVar("A", [[1], [2]])
  prv = PRV("E", FiniteRange([[true], [false]]), [lv])
  prv_copy = deepcopy(prv)

  @test prv_copy == prv
  @test prv_copy !== prv
  @test range(prv_copy) !== range(prv)
  @test logvars(prv_copy) !== logvars(prv)
end
