module hACP
    using Distributions
    using Random
    using Serialization
    using StatsBase
    using Combinatorics
    using Multisets
    using Statistics

    import CSV

    export
    # helper


    # fg
    name, rvs,
    Factor, DiscreteFactor,  rvpos, potentials, potential, is_unknown, is_valid, print_potentials,
    RandVar, DiscreteRV, range, evidence, set_evidence!,
    FactorGraph, numrvs, add_rv!, has_rv, get_rv, get_rvs, rem_rv!, factors, numfactors, add_factor!, has_factor, get_factor, rem_factor!, numnodes, edges, add_edge!, has_edge, rem_edge!, unknown_factors, is_valid, reachable, is_connected,
    color_passing,

    is_equal_epsilon, load_from_file, save_to_file, load_df, execute_inference_algo, run_with_timeout, dist_to_str, dist_to_fn, kl_divergence, chan_distance, parse_blog_output, permute_factors!, permute_factor!, gen_randpots, gen_asc_pots, gen_same_pots, gen_commutative_randpots, add_noise!, nanos_to_millis
    advanced_color_passing!
    


    include("fg/factors.jl")
    include("fg/rand_vars.jl")
    include("fg/factor_graph.jl")
    include("fg/color_passing.jl")
    include("fg/fg_to_pfg.jl")
    include("helper.jl")
    include("fg/advanced_color_passing.jl")
end # module HACP