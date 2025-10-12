module hACP
    using Distributions
    using Random
    using Serialization
    using StatsBase
    using Combinatorics
    using Multisets
    using Statistics
    using DataFrames
    using Clustering
    using Plots
    using Dates

    import CSV
    import BayesNets

    export
    # database
    Cardinality, 
    OneToOne, OneToMany, ManyToOne, ManyToMany, # (enum Cardinality)
    Attribute, Entity, Relationship, Schema, add_entity!, get_entity, has_entity, entities, add_relationship!, get_relationship, has_relationship, relationships, attributes, add_attribute!, entities, cardinality, 
    DataBase, schema, tables, table_names, add_table!, get_table, has_table, get_ids, set_ids!,
    add_clusters!, clusters, cluster_to_ids, id_to_cluster, num_clusters, dataframe_to_array, dataframe_to_num!, col_to_num!, df_col_range,

    # fg
    name, rvs,
    RandVar, DiscreteRV, evidence, set_evidence!, range,
    Factor, DiscreteFactor,  rvpos, potentials, potential, is_unknown, is_valid, print_potentials,
    FactorGraph, numrvs, add_rv!, has_rv, get_rv, get_rvs, rem_rv!, factors, numfactors, add_factor!, has_factor, get_factor, rem_factor!, numnodes, edges, add_edge!, has_edge, rem_edge!, unknown_factors, is_valid, reachable, is_connected,
    color_passing,

    # pfg
    LogVar, domain, domain_size,
    Constraint, RConstraint, TopConstraint, logvars, add_lvs!, add_assignment!,
    PRV, counted_over, counted_in, is_crv,
    Parfactor, potentials_ordered, set_potentials, constraint, set_constraint,
    ParfactorGraph, prvs, numprvs, add_prv!, has_prv, get_prv,  rem_prv!, parfactors, numparfactors, add_parfactor!, has_parfactor, get_parfactor, rem_parfactor!, ground, 
    model_to_blog,

    # fg
    groups_to_pfg, colors_to_groups, set_identical_lvs!, # some are not exported

    # helper
    is_equal_epsilon, load_from_file, save_to_file, load_df, execute_inference_algo, run_with_timeout, dist_to_str, dist_to_fn, kl_divergence, chan_distance, parse_blog_output, permute_factors!, permute_factor!, gen_randpots, gen_asc_pots, gen_same_pots, gen_commutative_randpots, add_noise!, nanos_to_millis,

    # fg
    advanced_color_passing!,

    # learning
    learn_pfg!, empty_pfg, compute_clusters!, learn_graph_structure, add_potentials,

    # main
    eps_distance, eps_distance_squared, d_mean, lowerbound, upperbound, 
    Query, blog_to_queries, query_to_blog,

    # hierarchical_clustering
    distance_1DEED, hierarchical_clustering,

    # visualize
    visualize_fg,

    # tmp
    to_json_representation


    include("database/schema.jl")
    include("database/database.jl")
    include("database/dataframes.jl")

    include("fg/rand_vars.jl")
    include("fg/factors.jl")
    include("fg/factor_graph.jl")
    include("fg/color_passing.jl")

    include("pfg/logvars.jl")
    include("pfg/constraints.jl")
    include("pfg/prvs.jl")
    include("pfg/parfactors.jl")
    include("pfg/parfactor_graph.jl")
    include("pfg/blog_parser.jl")

    include("fg/fg_to_pfg.jl")
    include("helper.jl")
    include("fg/advanced_color_passing.jl")

    include("bound_testing.jl")
    include("queries.jl")

    include("database/learning.jl")

    include("hierarchical_ordering.jl")

    include("fg/visualize_fg.jl")
end # module HACP