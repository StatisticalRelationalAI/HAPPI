if isdefined(@__MODULE__, :LanguageServer)
  @info "Using VS Code workaround..."
  include("../src/hACP.jl")
  using .hACP
else
  using hACP
end

using TestItemRunner

@testsnippet LiftedVESetup begin
  function get_lifted_epidemic_pfg(n::Int)::ParfactorGraph
    people = LogVar("X", ["p_$i" for i in 1:n])

    epid = PRV("Epid")
    sick = PRV("Sick", FiniteRange([true, false]), [people])
    treat = PRV("Treat", FiniteRange([true, false]), [people])

    pfg = ParfactorGraph()
    add_prv!(pfg, epid)
    add_prv!(pfg, sick)
    add_prv!(pfg, treat)

    f0 = Parfactor("f0", [epid], [((true,), 1.0), ((false,), 9.0)])
    f1 = Parfactor("f1", [epid, sick], [
      ((true, true), 8.0),
      ((true, false), 2.0),
      ((false, true), 1.0),
      ((false, false), 5.0),
    ])
    f2 = Parfactor("f2", [sick, treat], [
      ((true, true), 7.0),
      ((true, false), 3.0),
      ((false, true), 2.0),
      ((false, false), 4.0),
    ])

    for pf in [f0, f1, f2]
      add_parfactor!(pfg, pf)
      for prv in prvs(pf)
        add_edge!(pfg, get_prv(pfg, name(prv)), pf)
      end
    end

    return pfg
  end

  function normalised_dict(factor_or_parfactor)
    return potentials(factor_or_parfactor).dict
  end
end

@testitem "lifted_sum_out! exponentiates exchangeable eliminations" setup=[LiftedVESetup] begin
  pfg = get_lifted_epidemic_pfg(3)
  lifted_multiply!(pfg, ["f1", "f2"], "f12")
  lifted_sum_out!(pfg, "Treat", "sumout_Treat")
  lifted_sum_out!(pfg, "Sick", "sumout_Sick")

  pf = get_parfactor(pfg, "sumout_Sick")
  @test !isnothing(pf)

  # For Epid=true: sum_s f1(E,s) * sum_t f2(s,t) = 8*10 + 2*6 = 92, then ^3.
  # For Epid=false: 1*10 + 5*6 = 40, then ^3.
  @test potentials(pf).dict[(1,)] == 92.0^3
  @test potentials(pf).dict[(2,)] == 40.0^3
end

@testitem "lifted_variable_elimination! matches grounded VE" setup=[LiftedVESetup] begin
  pfg_for_lve = get_lifted_epidemic_pfg(4)
  pfg_for_ground = get_lifted_epidemic_pfg(4)

  lifted = lifted_variable_elimination!(pfg_for_lve, Query("Epid"))
  grounded = ground_variable_elimination_from_pfg!(pfg_for_ground, Query("Epid"))

  @test collect(keys(normalised_dict(lifted))) == collect(keys(normalised_dict(grounded)))
  for key in keys(normalised_dict(grounded))
    @test isapprox(normalised_dict(lifted)[key], normalised_dict(grounded)[key]; atol=1e-10)
  end
end

@testitem "lifted absorption of whole PRV evidence matches grounded VE" setup=[LiftedVESetup] begin
  pfg = get_lifted_epidemic_pfg(2)
  lifted_absorb!(pfg, Dict("Sick" => true))

  f1_abs = only([pf for pf in parfactors(pfg) if startswith(name(pf), "f1_abs")])
  # Observing Sick(X)=true for both people raises f1(Epid,true) to the domain size.
  @test potentials(f1_abs).dict[(1,)] == 8.0^2
  @test potentials(f1_abs).dict[(2,)] == 1.0^2
end

@testitem "lifted operators reject cases outside the implemented StaRAI subset" setup=[LiftedVESetup] begin
  people = LogVar("X", ["p_1", "p_2"])
  places = LogVar("Y", ["a", "b"])
  sick = PRV("Sick", FiniteRange([true, false]), [people])
  rain = PRV("Rain", FiniteRange([true, false]), [places])

  pfg = ParfactorGraph()
  add_prv!(pfg, sick)
  add_prv!(pfg, rain)
  pf = Parfactor("f", [sick, rain], [
    ((true, true), 1.0),
    ((true, false), 2.0),
    ((false, true), 3.0),
    ((false, false), 4.0),
  ])
  add_parfactor!(pfg, pf)
  add_edge!(pfg, sick, pf)
  add_edge!(pfg, rain, pf)

  @test_throws AssertionError lifted_sum_out!(pfg, "Sick")

  pfg2 = ParfactorGraph()
  add_prv!(pfg2, sick)
  add_prv!(pfg2, rain)
  f1 = Parfactor("f1", [sick], [((true,), 1.0), ((false,), 2.0)])
  f2 = Parfactor("f2", [sick, rain], [
    ((true, true), 1.0),
    ((true, false), 2.0),
    ((false, true), 3.0),
    ((false, false), 4.0),
  ])
  for f in [f1, f2]
    add_parfactor!(pfg2, f)
    for prv in prvs(f)
      add_edge!(pfg2, get_prv(pfg2, name(prv)), f)
    end
  end

  @test_throws AssertionError lifted_multiply!(pfg2, ["f1", "f2"], "f12")
end
