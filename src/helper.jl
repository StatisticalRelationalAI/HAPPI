export is_equal_epsilon

"""
	load_from_file(path::String)

Load a serialized object from the given file.
"""
function load_from_file(path::String)
	io = open(path, "r")
	obj = deserialize(io)
	close(io)
	return obj
end

"""
	save_to_file(obj, path::String)

Serialize an object to a given file.
"""
function save_to_file(obj, path::String)
	open(path, "w") do io
		serialize(io, obj)
	end
end

"""
	load_df(file::AbstractString)::DataFrame

Load a `.csv` file into a DataFrame.
"""
function load_df(file::AbstractString)::DataFrame
	return CSV.File(file) |> DataFrame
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
)::Dict{String, Float64}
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
function run_with_timeout(command, timeout::Int = 300)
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
	dist_to_str(d::Dict{String, Float64})::String

Convert a distribution for a random variable to a string that can be shown
in the logfile.
"""
function dist_to_str(d::Dict{String, Float64})::String
	haskey(d, "timeout") && return "timeout"
	return join(["$k=$v" for (k, v) in d], ";")
end

"""
	dist_to_fn(d::Dict{String, Float64})::Function

Convert a distribution for a Boolean random variable to a function
(for the purpose of computing the KL divergence).
"""
function dist_to_fn(d::Dict{String, Float64})::Function
	# Note that this works only for Boolean random variables
	eps = 1e-14 # Avoid division by zero in KL divergence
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
	return function(x)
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

"""
	parse_blog_output(o::AbstractString)::Dict{String, Float64}

Retrieve the probability distribution from the output of the BLOG inference
algorithm.
"""
function parse_blog_output(o::AbstractString)::Dict{String, Float64}
	dist = Dict{String, Float64}()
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
	is_equal_epsilon(val1::Number, val2::Number, epsilon::Float64)::Bool

Check if two numbers are equal with an allowed difference controlled by the
parameter `epsilon`.
This implementation checks whether `val2` lies in the interval
[`val1` - `val1` * `epsilon`, `val1` + `val1` * `epsilon`] and
`val1` lies within the interval
[`val2` - `val2` * `epsilon`, `val2` + `val2` * `epsilon`].
"""
# definition 3 (exactly like in the paper)
function is_equal_epsilon(val1::Number, val2::Number, epsilon::Float64)::Bool
	@assert epsilon >= 0.0
	@assert epsilon <= 1.0

	return val2 >= val1 - val1 * epsilon && val2 <= val1 + val1 * epsilon &&
		val1 >= val2 - val2 * epsilon && val1 <= val2 + val2 * epsilon
end


"""
	add_noise!(potentials::Dict, epsilon::Float64, seed::Int=123)

Add noise to the given potentials.
"""
function add_noise!(potentials::Dict, epsilon::Float64, seed::Int=123)
	Random.seed!(seed)
	sign = rand([-1,1])
	for (key, _) in potentials
		sign *= -1
		sign == -1 && (epsilon = epsilon / (1 + epsilon))
		potentials[key] += potentials[key] * sign * rand(Uniform(0, epsilon))
	end
end

"""
	nanos_to_millis(t::AbstractFloat)::Float64

Convert nanoseconds to milliseconds.
"""
function nanos_to_millis(t::AbstractFloat)::Float64
    # Nano /1000 -> Micro /1000 -> Milli /1000 -> Second
    return t / 1000 / 1000
end