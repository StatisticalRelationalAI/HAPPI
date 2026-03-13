module hACP
    using DataFrames
    using Clustering
    using Combinatorics, Multisets, Statistics # advanced_color_passing, fg_to_pfg
    using Distributions, Random, Serialization, StatsBase # helper
    import CSV # helper
    import BayesNets # used in the process of creating pfg

    export
    # helper
    is_equal_epsilon, load_from_file, save_to_file, load_df, execute_inference_algo, run_with_timeout, dist_to_str, dist_to_fn, kl_divergence, chan_distance, parse_blog_output, add_noise!, nanos_to_millis,

    # color_passing
    FactorGraphCache, is_rv_commutative, factors_are_eps_equivalent, has_same_arg_types,
    ColorPassingResult, advanced_color_passing!, color_passing, 
    initalize_factor_colors_h_acp!, hierarchical_advanced_color_passing!,

    # main
    Query, blog_to_queries, query_to_blog,

    # hierarchical_clustering
    distance_1DEED, hierarchical_clustering,

    # tmp
    to_json_representation, 
    
    visualize_factor_graph

    include("database/schema.jl")
    include("database/database.jl")
    include("database/dataframes.jl")

    include("fg/range.jl")
    include("fg/configuration.jl")
    include("fg/sparse_discrete_potentials.jl")

    include("fg/rand_vars.jl")
    include("fg/factors.jl")
    include("fg/factor_graph.jl")
    
    include("color_passing/color_passing.jl")

    include("pfg/logvars.jl")
    include("pfg/constraints.jl")
    include("pfg/prvs.jl")
    include("pfg/parfactors.jl")
    include("pfg/parfactor_graph.jl")
    include("pfg/blog_parser.jl")
    include("pfg/ground.jl")

    include("helper.jl")

    include("color_passing/factor_graph_cache.jl")
    include("color_passing/hierarchical_advanced_color_passing.jl")
    include("color_passing/advanced_color_passing.jl")

    include("fg/fg_to_pfg.jl")

    include("queries.jl")

    include("database/learning.jl")
    include("database/dataframes.jl")
    include("database/full_join_db.jl")
    include("database/cluster_df.jl")

    include("vis.jl")

    include("variable_elimination/variable_elimination.jl")
end # module HACP