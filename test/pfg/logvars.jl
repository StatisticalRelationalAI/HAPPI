if isdefined(@__MODULE__, :LanguageServer)
  @info "Using VS Code workaround..."
  include("../../src/hACP.jl")
  using .hACP
else
  using hACP
end

using TestItemRunner

@testitem "create logvar and name" begin
  lv = LogVar("A", ["Peter", "Anette"])
  @test lv.name == "A"
  @test lv.domain == ["Peter", "Anette"]

  @test name(lv) == "A"
end

@testitem "create logvar with numbers" begin
  lv = LogVar("A", 6)
  @test lv.name == "A"
  @test lv.domain == ["a_1", "a_2", "a_3", "a_4", "a_5", "a_6"]
  @test domain_size(lv) == 6
end

@testitem "create empty logvar" begin
  lv = LogVar("B", [])
  @test name(lv) == "B"
  @test domain(lv) == []
  @test domain_size(lv) == 0
end

@testitem "domain logvar" begin
  lv = LogVar("A", ["Peter", "Anette"])
  @test domain(lv) == ["Peter", "Anette"]
  @test domain_size(lv) == 2
end

@testitem "hash/equality" begin
  lv = LogVar("A", ["Peter", "Anette"])
  @test lv != LogVar("B", ["Peter", "Anette"])
  @test lv != LogVar("A", ["Anette"])
  @test lv != LogVar("A", ["peter", "Anette"])

  @test hash(lv) != hash(LogVar("B", ["Peter", "Anette"]))
  @test hash(lv) != hash(LogVar("A", ["Anette"]))
  @test hash(lv) != hash(LogVar("A", ["peter", "Anette"]))
end

@testitem "deepcopy logvar" begin
  lv = LogVar("A", [[1], [2]])
  lv_copy = deepcopy(lv)

  @test lv_copy == lv
  @test lv_copy !== lv
  @test domain(lv_copy) !== domain(lv)
end
