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

# possible datasets: "mimic", "employee", "epid", "ds"
function generat_plot_runtime(result_file_path, dataset="ds")
    result_df = DataFrame(CSV.File(result_file_path))
    rename!(result_df, :d => :domain_size)
    dataset_subset_df = subset(result_df, :instance => ByRow(str_instance -> split(str_instance, "-")[1] == dataset))

    acp_df = subset(dataset_subset_df, :algo => ByRow(==("ACP")))
    result_acp = combine(groupby(acp_df, :domain_size),
        :cp_runtime => mean => :mean_time,
        :cp_runtime => std => :std_time,
    )

    hacp_df = subset(dataset_subset_df, :algo => ByRow(==("hACP")))
    result_hacp = combine(groupby(hacp_df, :domain_size),
        :cp_runtime => mean => :mean_time,
        :cp_runtime => std => :std_time
    )

    result_init_hacp = combine(groupby(hacp_df, :domain_size),
        :init_cp_runtime => mean => :mean_time,
        :init_cp_runtime => std => :std_time
    )

    # Plot
    plot(result_acp.domain_size, result_acp.mean_time;
        yerror=result_acp.std_time,
        label="ACP",
        lw=2,
        marker=:rect,
        seriescolor=:green)

    plot!(result_hacp.domain_size, result_hacp.mean_time;
        yerror=result_hacp.std_time,
        label="hACP",
        lw=2,
        marker=:circle,
        seriescolor=:yellow)

    plot!(result_init_hacp.domain_size, result_init_hacp.mean_time;
        yerror=result_init_hacp.std_time,
        label="hACP-init",
        lw=2,
        marker=:star,
        seriescolor=:blue)

    xlabel!("Domain Size")
    ylabel!("Mean Time (ms)")
    title!("Comparison of Mean Time vs Domain Size")
    savefig("domain_size_vs_time.png")
end

function quotient_string_to_float(str)
    q_arr = match(r"true=(\d\.\d+);false=(\d\.\d+)", str)
    if !isnothing(q_arr)
        q1, q2 = parse(Float64, q_arr[1]), parse(Float64, q_arr[2])
        return q1 / q2
    end
    return NaN
end

# possible datasets: "mimic", "employee", "epid", "ds"
function generat_plot_boxplot(result_file_path, dataset="ds")
    result_df = DataFrame(CSV.File(result_file_path))
    subset!(result_df, :instance => ByRow(str_instance -> split(str_instance, "-")[1] == dataset))
    subset!(result_df, :algo => ByRow(==("hACP"))) # only for hACP

    # transform quotient
    transform!(result_df, :query_quotient => ByRow(str -> quotient_string_to_float(str)) => :query_quotient)
    subset!(result_df, :query_quotient => ByRow(!isnan))
    transform!(result_df, :d => ByRow(string) => :domain_size)
    sort!(result_df, :d)

    # on different epsilons
    # print(unique(result_df.epsilon))
    # exit()

    result_df.d = categorical(result_df.d)

    # Boxplot for each domain_size group
    @df result_df boxplot!(:d, :query_quotient,
        xlabel="Domain Size",
        ylabel="Quotient",
        title="Boxplot of Quotient by Domain Size",
        fillalpha=0.75,
        linewidth=2,
        legend=false,
        ylims=(0.98,1.01)
        # xticks=([2,4,8,16,32,64,128], ["2", "4", "8", "16", "32", "64", "128"])
    )
    # xticks!(1:length(unique(result_df.d)), unique(result_df.domain_size))
    savefig("quotient_box_plot.png")
end

### Entry point ###
if abspath(PROGRAM_FILE) == @__FILE__
    "debug" in ARGS && (ENV["JULIA_DEBUG"] = "all")
    results_csv_path = string(@__DIR__, "/../results/results.csv")
    generat_plot_runtime(results_csv_path, "ds")
    # generat_plot_boxplot(results_csv_path, "ds")
end