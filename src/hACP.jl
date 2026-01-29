module hACP
    using DataFrames
    using Clustering
    using Combinatorics, Multisets, Statistics # advanced_color_passing, fg_to_pfg
    using Distributions, Random, Serialization, StatsBase # helper
    import CSV # helper
    import BayesNets # used in the process of creating pfg

    export
    # database
    Cardinality, 
    OneToOne, OneToMany, ManyToOne, ManyToMany, # (enum Cardinality)
    Attribute, Entity, Relationship, Schema, add_entity!, get_entity, has_entity, entities, add_relationship!, get_relationship, has_relationship, relationships, attributes, add_attribute!, entities, cardinality, 
    DataBase, schema, tables, table_names, add_table!, get_table, has_table, get_ids, set_ids!,
    dataframe_to_array, dataframe_to_num!, col_to_num!, df_col_range,


    # fg
    name, rvs, configuration_range,
    RandVar, DiscreteRV, evidence, set_evidence!, range,
    Factor, DiscreteFactor,  rvpos, potentials, potential, is_unknown, is_valid, print_potentials,
    FactorGraph, numrvs, add_rv!, has_rv, get_rv, get_rvs, rem_rv!, factors, numfactors, add_factor!, has_factor, get_factor, rem_factor!, numnodes, edges, add_edge!, has_edge, rem_edge!, unknown_factors, is_valid, reachable, is_connected,

    # pfg
    LogVar, domain, domain_size,
    Constraint, RConstraint, TopConstraint, logvars, add_lvs!, add_assignment!,
    PRV, counted_over, counted_in, is_crv,
    Parfactor, potentials_ordered, set_potentials, constraint, set_constraint,
    ParfactorGraph, prvs, numprvs, add_prv!, has_prv, get_prv,  rem_prv!, parfactors, numparfactors, add_parfactor!, has_parfactor, get_parfactor, rem_parfactor!, ground, 
    model_to_blog,

    # fg
    construct_fg!,

    # helper
    is_equal_epsilon, load_from_file, save_to_file, load_df, execute_inference_algo, run_with_timeout, dist_to_str, dist_to_fn, kl_divergence, chan_distance, parse_blog_output, permute_factors!, permute_factor!, gen_randpots, gen_asc_pots, gen_same_pots, gen_commutative_randpots, add_noise!, nanos_to_millis,

    # color_passing
    FactorGraphCache, is_rv_commutative, factors_are_eps_equivalent, has_same_arg_types,
    ColorPassingResult, advanced_color_passing!, color_passing, 
    initalize_factor_colors_h_acp!, hierarchical_advanced_color_passing!,

    # groups to pfg
    groups_to_pfg, # colors_to_groups, set_identical_lvs!, # some more are not exported

    # clustering
    compute_clusters!, # add_clusters!, clusters, cluster_to_ids, id_to_cluster, num_clusters

    # learning
    learn_pfg!, empty_pfg, learn_graph_structure, add_potentials,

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
end # module HACP