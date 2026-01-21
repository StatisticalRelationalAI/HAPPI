# run from hACP: julia --project=. scripts/run_eval_hACP.jl
using hACP
using BenchmarkTools, Dates, Random

function normalize_factors_in_fg!(fg)
    for factor in factors(fg)
        sum_pot = 0
        for t in potentials(factor)
            sum_pot += t[2]
        end
        # normalize potentials if they dont sum to one
        if sum_pot != 0
            new_potentials = Dict(join(tuple[1], ",") => (tuple[2] / sum_pot) for tuple in potentials(factor))
            factor.potentials = new_potentials
        end
    end
end

function run_eval_hACP(;
    input_dir=string(@__DIR__, "/../instances/input/"),
    output_dir=string(@__DIR__, "/../instances/output/"),
    logfile=string(@__DIR__, "/../results/results.csv"),
    jar_file=string(@__DIR__, "/../instances/ljt-v1.0-jar-with-dependencies.jar"),
    seed=123,
    normalize_factors=false
)
    Random.seed!(seed)
    logfile_exists = isfile(logfile)
    
    csv_cols = string(
        "instance,", # name of the input instance
        "algo,", # name of the colour passing variant (ACP or EACP)
        "epsilon,", # value of parameter epsilon
        "d,", # domain size
        "p,", # percentage of factors on which noise is added
        "query,", # name of the query
        "n_rvs,", # number of random variables
        "n_factors,", # number of factors
        "n_max_args,", # max number of arguments of a factor
        "n_rvs_compressed,", # number of random variables after compression
        "n_factors_compressed,", # number of factors after compression
        "perc_reduced_size,", # percentage of reduction in size (size = n_rvs + n_factors)
        "largest_group_size,", # size of the largest group
        "num_groups,", # number of groups
        "cp_runtime,", # runtime of offline compression
        "init_cp_runtime,", # runtime of cp init factor colors
        "kl_divergence,", # KL divergence between choice of epsilon and epsilon = 0
        "chan_dist,", # Chan distance between choice of epsilon and epsilon = 0
        "query_quotient,", # Quotient of the query results from ACP and EACP
        "query_result", # result of the query
        "\n"
    )

    open(logfile, "a") do io
        !logfile_exists && write(io, csv_cols)
        for (root, dirs, files) in walkdir(input_dir)
            for f in files
                (!occursin(".DS_Store", f) && !occursin("README", f) &&
                 !occursin(".gitkeep", f)) || continue
                fpath = string(root, endswith(root, "/") ? "" : "/", f)
                @info "Processing file '$fpath'..."
                fg, queries = load_from_file(fpath)
                n_rvs = numrvs(fg)
                n_factors = numfactors(fg)
                n_max_args = maximum([length(rvs(f)) for f in factors(fg)])
                eps = match(r"eps=(\d+)-", fpath)[1]
                eps = parse(Float64, string(eps[1], ".", eps[2:end]))
                d = parse(Int, match(r"d1?=(\d+)", fpath)[1])

                # no match when using MIMIC
                if input_dir == string(@__DIR__, "/../instances/mimic/")
                    p = 0
                else
                    p = match(r"p=(\d+)-", fpath)[1]
                    p = parse(Float64, string(p[1], ".", p[2:end]))
                end

                # IMPORTANT: ACP changes the order of arguments in factors.
                # Thus, run ACP on a copy of the input!
                dist_grt = Dict{Query,Dict{String,Float64}}()
                for epsilon in [0.0, eps]
                    for algorithm in ["EACP", "hACP"]
                        cp_name = epsilon == 0.0 ? "ACP" : algorithm
                        @info "Running $(algorithm) with epsilon = $epsilon..."

                        fg_cpy_bench = deepcopy(fg)
                        if normalize_factors
                            normalize_factors_in_fg!(fg_cpy_bench)
                        end

                        #### JHH: changes
                        # benchmark_init times
                        # hACP = init factors then ACP with init
                        init_factor_colors = nothing
                        bench_init_time = 0

                        if algorithm == "hACP"
                            benchmark_init = @btimed initalize_factor_colors_h_acp!($fg_cpy_bench, $epsilon) samples = 1 evals = 1
                            init_factor_colors = benchmark_init.value
                            bench_init_time = round(Int64, benchmark_init.time * 1000)
                        end

                        # time is in seconds first here !
                        benchmark_algo = @btimed advanced_color_passing!($fg_cpy_bench, $init_factor_colors, $epsilon) samples = 1 evals = 1
                        bench_algo_time = round(Int64, benchmark_algo.time * 1000)
                        # println(benchmark_algo.value)
                        color_passing_result, factor_graph_cache = benchmark_algo.value

                        #### changes

                        n_rvs_compressed = length(unique(values(color_passing_result.rvs_colors)))
                        n_factors_compressed = length(unique(values(color_passing_result.factor_colors)))
                        perc_reduced_size = (n_rvs_compressed + n_factors_compressed) /
                                            (n_rvs + n_factors)

                        @info "Converting output of ACP to blog file..."

                        pfg, rv_to_ind = groups_to_pfg(
                            fg_cpy_bench,
                            color_passing_result,
                            factor_graph_cache
                        )
                        largest_group_size = maximum(
                            [isempty(logvars(prv)) ? 1 :
                             reduce(+, map(lv -> length(domain(lv)), logvars(prv)))
                             for prv in prvs(pfg)]
                        )
                        num_groups = length(prvs(pfg))
                        io_buffer = IOBuffer()
                        model_to_blog(pfg, io_buffer)
                        model_str = String(take!(io_buffer))
                        for (idx, query) in enumerate(queries)
                            new_f = string(
                                output_dir,
                                replace(f, ".ser" => "-cp=$cp_name-q$idx.blog")
                            )
                            open(new_f, "w") do out_io
                                write(out_io, model_str)
                                write(out_io, join(query_to_blog(query, rv_to_ind), "\n"))
                            end

                            @info "\t'LVE' for query $query..."
                            dist = execute_inference_algo(
                                jar_file,
                                new_f,
                                "fove.LiftedVarElim",
                                replace(logfile, ".csv" => "")
                            )
                            epsilon == 0.0 && (dist_grt[query] = dist)
                            if !haskey(dist_grt[query], "timeout") && !haskey(dist, "timeout")
                                dist_grt_as_fn = dist_to_fn(dist_grt[query])
                                dist_as_fn = dist_to_fn(dist)
                                kl_div = kl_divergence(
                                    dist_grt_as_fn,
                                    dist_as_fn,
                                    [0, 1],
                                )
                                # Due to floating point arithmetic the distribution
                                # might not exactly sum up to 1 and kl_div becomes
                                # negative.
                                kl_div < 0 && (kl_div = kl_divergence(
                                    dist_as_fn,
                                    dist_grt_as_fn,
                                    [0, 1],
                                ))
                                chan_dist = chan_distance(
                                    dist_grt_as_fn,
                                    dist_as_fn,
                                    [0, 1],
                                )
                                query_quotient = "true=$(dist_as_fn(1) / dist_grt_as_fn(1));false=$(dist_as_fn(0) / dist_grt_as_fn(0))"
                            else
                                kl_div = "timeout"
                                chan_dist = "timeout"
                                query_quotient = "timeout"
                            end

                            write(io, join([
                                        replace(f, ".ser" => "-cp=$cp_name-q$idx"),
                                        cp_name,
                                        epsilon,
                                        d,
                                        p,
                                        query,
                                        n_rvs,
                                        n_factors,
                                        n_max_args,
                                        n_rvs_compressed,
                                        n_factors_compressed,
                                        perc_reduced_size,
                                        largest_group_size,
                                        num_groups,
                                        bench_algo_time,
                                        bench_init_time,
                                        kl_div,
                                        chan_dist,
                                        query_quotient,
                                        dist_to_str(dist)
                                    ], ","), "\n")
                            flush(io)
                        end
                    end
                end
            end
        end
    end
end

"""
	execute_inference_algo(
		jar_file::String,
		input_file::String,
		engine::String,
		output_dir=string(@__DIR__, "/../results/"),
	)::Dict{String, Float64}
Execute the `.jar` file with the specified inference engine on the specified
BLOG input file.
"""
function execute_inference_algo(
    jar_file::String,
    input_file::String,
    engine::String,
    output_dir=string(@__DIR__, "/../results/"),
)::Dict{String,Float64}
    @assert engine in [
        "jt.JTEngine",
        "fojt.LiftedJTEngine",
        "ve.VarElimEngine",
        "fove.LiftedVarElim"
    ]
    cmd = `java -jar $jar_file -e $engine -o $output_dir $input_file`
    res = run_with_timeout(cmd)
    return res == "timeout" ? Dict("timeout" => 1) : parse_blog_output(res)
end
"""
	run_with_timeout(command, timeout::Int = 300)
Run an external command with a timeout. If the command does not finish within
the specified timeout, the process is killed and `timeout` is returned.
"""
function run_with_timeout(command, timeout::Int=300)
    out = Pipe()
    cmd = run(pipeline(command, stdout=out); wait=false)
    close(out.in)
    for _ in 1:timeout
        !process_running(cmd) && return read(out, String)
        sleep(1)
    end
    kill(cmd)
    return "timeout"
end
"""
	parse_blog_output(o::AbstractString)::Dict{String, Float64}
Retrieve the probability distribution from the output of the BLOG inference
algorithm.
"""
function parse_blog_output(o::AbstractString)::Dict{String,Float64}
    dist = Dict{String,Float64}()
    flag = false
    for line in split(o, "\n")
        if flag && !isempty(strip(line))
            prob, val = split(replace(lstrip(line), r"\s" => " "), " ")
            dist[val] = parse(Float64, prob)
        end
        occursin("Distribution of values for", line) && (flag = true)
        occursin("mem error", line) && return Dict("timeout" => 1)
    end
    return dist
end

"""
	dist_to_str(d::Dict{String, Float64})::String

Convert a distribution for a random variable to a string that can be shown
in the logfile.
"""
function dist_to_str(d::Dict{String,Float64})::String
    haskey(d, "timeout") && return "timeout"
    return join(["$k=$v" for (k, v) in d], ";")
end

"""
	dist_to_fn(d::Dict{String, Float64})::Function

Convert a distribution for a Boolean random variable to a function
(for the purpose of computing the KL divergence).
"""
function dist_to_fn(d::Dict{String,Float64})::Function
    # Note that this works only for Boolean random variables
    eps = 1e-14 # Avoid division by zero in KL divergence

    # added from helper (used for mimic)
    if !haskey(d, "true") && haskey(d, "false")
		d["true"] = 1.0 - d["false"]
	elseif !haskey(d, "false") && haskey(d, "true")
		d["false"] = 1.0 - d["true"]
	end

    if d["false"] == 0.0
        d["false"] = eps
        d["true"] = 1.0 - eps
    elseif d["true"] == 0.0
        d["true"] = eps
        d["false"] = 1.0 - eps
    end
    return function (x)
        return x == 0 ? d["false"] : d["true"]
    end
end

"""
	kl_divergence(p::Function, q::Function)::Float64

Compute the Kullback-Leibler divergence between two probability distributions
`p` and `q` over the given domain `d`.
"""
function kl_divergence(p::Function, q::Function, d::Vector)::Float64
    return sum([p(x) * log(p(x) / q(x)) for x in d])
end

"""
	chan_distance(p::Function, q::Function, d::Vector)::Float64

Compute the distance measure introduced in the paper
"A Distance Measure for Bounding Probabilistic Belief Change"
by Hei Chan and Adnan Darwiche between two probability distributions
`p` and `q` over the given domain `d`.

### References
Hei Chan and Adnan Darwiche.
A Distance Measure for Bounding Probabilistic Belief Change.
International Journal of Approximate Reasoning, 38:149-174, 2005.
"""
function chan_distance(p::Function, q::Function, d::Vector)::Float64
    quotients = [p(x) > 0 ? q(x) / p(x) : 1 for x in d]
    return log(maximum(quotients)) - log(minimum(quotients))
end


### Entry point ###
if abspath(PROGRAM_FILE) == @__FILE__
    "debug" in ARGS && (ENV["JULIA_DEBUG"] = "all")
    start = Dates.now()

    # run_eval_hACP(; normalize_factors=false)

    # run mimic
    run_eval_hACP(; input_dir=string(@__DIR__, "/../instances/mimic/"),
        output_dir=string(@__DIR__, "/../instances/output/"),
        logfile=string(@__DIR__, "/../results/results-mimic.csv"),
        jar_file=string(@__DIR__, "/../instances/ljt-v1.0-jar-with-dependencies.jar"),
        seed=123)



    @info "=> Start:      $start"
    @info "=> End:        $(Dates.now())"
    @info "=> Total time: $(Dates.now() - start)"
end