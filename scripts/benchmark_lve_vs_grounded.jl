# Run from the repository root with an instantiated package environment:
# julia --project=. scripts/benchmark_lve_vs_grounded.jl
# If only the test environment is instantiated, use:
# julia --project=test scripts/benchmark_lve_vs_grounded.jl

using hACP

function benchmark_lifted_epidemic_pfg(n::Int)::ParfactorGraph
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

println("domain_size,lifted_min_ms,grounded_min_ms")
for n in [2, 4, 8, 16, 32]
    # lifted_times = [@elapsed lifted_variable_elimination!(benchmark_lifted_epidemic_pfg(n), Query("Epid")) for _ in 1:20]
    # grounded_times = [@elapsed ground_variable_elimination_from_pfg!(benchmark_lifted_epidemic_pfg(n), Query("Epid")) for _ in 1:10]
    # println(join([n, minimum(lifted_times) * 1000, minimum(grounded_times) * 1000], ","))
    parfactor = lifted_variable_elimination!(benchmark_lifted_epidemic_pfg(n), Query("Epid"))
    factor = ground_variable_elimination_from_pfg!(benchmark_lifted_epidemic_pfg(n), Query("Epid"))
    print("n ", n, string(potentials(parfactor)) *  " | " * string(potentials(factor)))
end
