# run from hACP: julia --project=. scripts/generate_plots.jl
using hACP
using Plots
using DataFrames, CSV, Statistics
using StatsPlots
using CategoricalArrays

# plot([rand(10), rand(20)], color = [:black :orange], line = (:dot, 4), marker = ([:hex :d], 12, 0.8, Plots.stroke(3, :gray)))
function generate_plot_domain_size_time()
    print("not implemented yet")
end

function nanos_to_millis(t::Number)::Float64
    # Nano /1000 -> Micro /1000 -> Milli /1000 -> Second
    return t / 1000 / 1000
end

# possible datasets: "mimic", "employee", "epid", "ds"
# query times in results_stats
function generat_plot_runtime(result_file_path, dataset="ds", eps=nothing)
    result_df = DataFrame(CSV.File(result_file_path))
    subset!(result_df, :name => ByRow(str_instance -> split(str_instance, "-")[1] == dataset))
    transform!(result_df, :name => ByRow(str_instance -> match(r"-cp=([a-zA-Z]+)-", str_instance)[1]) => :algo)
    transform!(result_df, "|gr(G)|" => ByRow(x -> x / 2) => :domain_size)
    transform!(result_df, :total_t => ByRow(t -> nanos_to_millis(t)) => :total_t)

    additional_text = ""
    additional_file_name = ""
    if !isnothing(eps)
        # filter for specific epsilon
        transform!(result_df, :name => ByRow(str_instance -> match(r"-eps=([0-9]+)-", str_instance)[1]) => :eps)
        str_eps = replace(string(eps), "." => "")
        subset!(result_df, :eps => ByRow(local_eps -> local_eps == str_eps))

        additional_text = " (eps=$(eps))"
        additional_file_name = "_eps_$(eps)"
    end

    p = plot()
    plot_colors = ["#2066a8", "#3594cc", "#8cc5e3"]
    line_styles = [:solid, :solid, :solid, :dot, :dash]
    for (i, algo) in enumerate(["ACP", "EACP", "hACP"])
        current_subset = subset(result_df, :algo => ByRow(==(algo)))
        current_result = combine(groupby(current_subset, :domain_size),
            :total_t => mean => :mean_time,
            :total_t => std => :std_time
        )

        if algo == "ACP"
            additional_text = ""
        end
        
        plot!(p, current_result.domain_size, current_result.mean_time;
            yerror=current_result.std_time,
            label=algo * additional_text,
            lw=2,
            marker=:rect,
            linecolor=plot_colors[i], # for error bars
            seriescolor=plot_colors[i],
            line=:solid,
            error)
    end

    xlabel!("Domain Size")
    ylabel!("Mean Time (ms)")
    # title!("Time vs Domain Size" * additional_text)
    savefig("domain_size_vs_time$(additional_file_name).png")
end

function generat_plot_compression(result_file_path, dataset="ds", eps=nothing)
    result_df = DataFrame(CSV.File(result_file_path))
    subset!(result_df, :instance => ByRow(str_instance -> split(str_instance, "-")[1] == dataset))
    transform!(result_df, :instance => ByRow(str_instance -> match(r"-cp=([a-zA-Z]+)-", str_instance)[1]) => :algo)

    additional_text = ""
    additional_file_name = ""
    if !isnothing(eps)
        # filter for specific epsilon
        transform!(result_df, :instance => ByRow(str_instance -> match(r"-eps=([0-9]+)-", str_instance)[1]) => :eps)
        str_eps = replace(string(eps), "." => "")
        subset!(result_df, :eps => ByRow(local_eps -> local_eps == str_eps))

        additional_text = " (eps=$(eps))"
        additional_file_name = "_eps_$(eps)"
    end

    plot_colors = ["#2066a8", "#3594cc", "#8cc5e3"]
    p = plot()
    for (i, algo) in enumerate(["ACP", "EACP", "hACP"])
        if algo == "ACP"
            additional_text = ""
        end

        current_subset = subset(result_df, :algo => ByRow(==(algo)))
        current_result = combine(groupby(current_subset, :d),
            :perc_reduced_size => mean => :mean_perc_reduced_size,
            :perc_reduced_size => std => :std_perc_reduced_size
        )

        plot!(p, current_result.d, current_result.mean_perc_reduced_size;
            yerror=current_result.std_perc_reduced_size,
            label=algo * additional_text,
            lw=2,
            marker=:rect,
            linecolor=plot_colors[i], # for error bars
            seriescolor=plot_colors[i],
            error)
    end

    xlabel!("Domain Size")
    ylabel!("Compression (%)")
    # title!("Time vs Domain Size" * additional_text)
    savefig("domain_size_vs_compression$(additional_file_name).png")
end

function quotient_string_to_float(str)
    q_arr = match(r"true=(\d\.\d+);false=(\d\.\d+)", str)
    if !isnothing(q_arr)
        q1, q2 = parse(Float64, q_arr[1]), parse(Float64, q_arr[2])
        return q1, q2
    end
    return NaN, NaN
end

# possible datasets: "mimic", "employee", "epid", "ds"
function generat_plot_boxplot(result_file_path, dataset="ds", eps=nothing)
    result_df = DataFrame(CSV.File(result_file_path))
    subset!(result_df, :instance => ByRow(str_instance -> split(str_instance, "-")[1] == dataset))
    subset!(result_df, :algo => ByRow(==("hACP"))) # only for hACP
    
    additional_text = ""
    additional_file_name = ""
    if !isnothing(eps)
        # filter for specific epsilon
        transform!(result_df, :instance => ByRow(str_instance -> match(r"-eps=([0-9]+)-", str_instance)[1]) => :eps)
        str_eps = replace(string(eps), "." => "")
        subset!(result_df, :eps => ByRow(local_eps -> local_eps == str_eps))

        additional_text = " (eps=$(eps))"
        additional_file_name = "_eps_$(eps)"
    end

    # transform quotient
    transform!(result_df, :query_quotient => ByRow(str -> quotient_string_to_float(str)) => :query_quotient)
    subset!(result_df, :query_quotient => ByRow(item -> !isnan(item[1]))) # kick out nans
    result_df = flatten(result_df, :query_quotient) # flatten array items to rows
    sort!(result_df, :d)
    result_df.d = categorical(result_df.d)

    # Boxplot for each domain_size group
    p = plot()
    @df result_df boxplot!(:d, :query_quotient,
        xlabel="Domain Size",
        ylabel="Quotient",
        fillalpha=0.75,
        linewidth=2,
        legend=true,
        ylims=(0.97, 1.03)
    )
    savefig("quotient_box_plot$(additional_file_name).png")
end

function generate_query_time_plots(file_name::AbstractString="results_stats.csv")
    results_stats_csv_path = string(@__DIR__, "/../results/"*file_name)

    # generate plot query times for all epsilon
    generat_plot_runtime(results_stats_csv_path, "ds")
    for eps in [0.001, 0.01, 0.1]
        generat_plot_runtime(results_stats_csv_path, "ds", eps)
    end
end

function generate_compression_plots(file_name::AbstractString="results.csv")
    results_csv_path = string(@__DIR__, "/../results/"*file_name)

    # generate plot query times for all epsilon
    generat_plot_compression(results_csv_path, "ds")
    for eps in [0.001, 0.01, 0.1]
        generat_plot_compression(results_csv_path, "ds", eps)
    end
end

function generate_quotient_box_plots(file_name::AbstractString="results.csv")
    results_csv_path = string(@__DIR__, "/../results/"*file_name)

    # generate plot query times for all epsilon
    generat_plot_boxplot(results_csv_path, "ds")
    for eps in [0.001, 0.01, 0.1]
        generat_plot_boxplot(results_csv_path, "ds", eps)
    end
end

function mimic_runtime(result_file_path, dataset="ds")
    result_df = DataFrame(CSV.File(result_file_path))
    subset!(result_df, :name => ByRow(str_instance -> split(str_instance, "-")[1] == dataset))
    transform!(result_df, :name => ByRow(str_instance -> match(r"-cp=([a-zA-Z]+)-", str_instance)[1]) => :algo)
    transform!(result_df, "|gr(G)|" => ByRow(x -> x / 2) => :domain_size)
    transform!(result_df, :total_t => ByRow(t -> nanos_to_millis(t)) => :total_t)

    current_result = combine(groupby(result_df, :algo),
        :total_t => mean => :mean_time,
        :total_t => std => :std_time
    )
    print(current_result)
end


### Entry point ###
if abspath(PROGRAM_FILE) == @__FILE__
    "debug" in ARGS && (ENV["JULIA_DEBUG"] = "all")
    
    generate_query_time_plots()
    generate_compression_plots()
    generate_quotient_box_plots()

    # generate_query_time_plots("results-mimic_stats.csv")
    # generate_compression_plots("results-mimic.csv")
    # generate_quotient_box_plots("results-mimic.csv")
    # mimic_runtime(string(@__DIR__, "/../results/"*"results-mimic_stats.csv"), "mimic")
end