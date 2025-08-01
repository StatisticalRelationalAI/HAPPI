@isdefined(execute_inference_algo) || include(string(@__DIR__, "/helper.jl"))
@isdefined(ParfactorGraph) || include(string(@__DIR__, "/pfg/parfactor_graph.jl"))
@isdefined(model_to_blog) || include(string(@__DIR__, "/pfg/blog_parser.jl"))
@isdefined(Query) || include(string(@__DIR__, "/queries.jl"))

function generate_example_pfg(p1::Vector, p2::Vector)::ParfactorGraph
	a = PRV("A")
	b = PRV("B")
	c = PRV("C")

	f1 = Parfactor("f1", [a, b], [
		([true,  true],  p1[1]),
		([true,  false], p1[2]),
		([false, true],  p1[3]),
		([false, false], p1[4])
	])
	f2 = Parfactor("f2", [c, b], [
		([true,  true],  p2[1]),
		([true,  false], p2[2]),
		([false, true],  p2[3]),
		([false, false], p2[4])
	])

	pfg = ParfactorGraph()
	add_prv!(pfg, a)
	add_prv!(pfg, b)
	add_prv!(pfg, c)
	add_parfactor!(pfg, f1)
	add_parfactor!(pfg, f2)
	add_edge!(pfg, a, f1)
	add_edge!(pfg, b, f1)
	add_edge!(pfg, b, f2)
	add_edge!(pfg, c, f2)
	return pfg
end

function generate_example_pfg2(n::Int, p1::Vector, p2::Vector)::ParfactorGraph
	pfg = ParfactorGraph()

	b = PRV("B")
	add_prv!(pfg, b)

	for i in 1:n
		a = PRV("A_$i")
		add_prv!(pfg, a)
		f = Parfactor("f_$i", [a, b], [
			([true,  true],  i % 2 == 1 ? p1[1] : p2[1]),
			([true,  false], i % 2 == 1 ? p1[2] : p2[2]),
			([false, true],  i % 2 == 1 ? p1[3] : p2[3]),
			([false, false], i % 2 == 1 ? p1[4] : p2[4])
		])
		add_parfactor!(pfg, f)
		add_edge!(pfg, a, f)
		add_edge!(pfg, b, f)
	end

	return pfg
end

function create_blog_file(g::ParfactorGraph, qs::Vector{Query}, f::AbstractString)
	io_buffer = IOBuffer()
	model_to_blog(g, io_buffer)
	model_str = String(take!(io_buffer))

	open(f, "w") do io
		write(io, model_str)
		for query in qs
			write(io, join(query_to_blog(query), "\n"))
		end
	end
end



### Entry point ###
if abspath(PROGRAM_FILE) == @__FILE__
	epsilon = 0.1
	# [1,100,1,100]
	for p1 in [[1,2,3,4], [4,1,2,3], [1,4,2,3], [1,50,1,50], [50,1,50,1]]
		queries = [Query("B")]
		input_file = string(@__DIR__, "/../instances/test.blog")

		output_file = string(@__DIR__, "/../results/bruteforce.csv")
		output_file_exists = isfile(output_file)
		col_names = "p1,p2,scale,P(b),P(not b),P'(b),P'(not b),P(b)/P'(b),P(not b)/P'(not b)\n"

		open(output_file, "a") do io
			!output_file_exists && write(io, col_names)
			# [[1, -1, 1, -1]]
			for scale in Iterators.product([[-1, -0.5, 0, 0.5, 1] for _ in 1:length(p1)]...)
				scale = epsilon * collect(scale)
				p2 = p1 .* (1 .+ scale)
				pfg = generate_example_pfg(p1, p2)
				create_blog_file(pfg, queries, input_file)
				dist = execute_inference_algo(
					string(@__DIR__, "/../instances/ljt-v1.0-jar-with-dependencies.jar"),
					input_file,
					"ve.VarElimEngine",
					string(@__DIR__, "/../results/")
				)
				new_p = (p1 + p2) / 2
				new_pfg = generate_example_pfg(new_p, new_p)
				create_blog_file(new_pfg, queries, input_file)
				new_dist = execute_inference_algo(
					string(@__DIR__, "/../instances/ljt-v1.0-jar-with-dependencies.jar"),
					input_file,
					"ve.VarElimEngine",
					string(@__DIR__, "/../results/")
				)

				write(io, string(
					join(p1, ";"), ",",
					join(p2, ";"), ",",
					join(scale, ";"), ",",
					dist["true"], ",",
					dist["false"], ",",
					new_dist["true"], ",",
					new_dist["false"], ",",
					dist["true"] / new_dist["true"], ",",
					dist["false"] / new_dist["false"],
					"\n"
				))
				flush(io)
			end
		end
	end

	# for n in [6, 10, 50, 100]
	# 	for p1 in [[1,100,1,100]]
	# 		queries = [Query("B")]
	# 		input_file = string(@__DIR__, "/../instances/test.blog")

	# 		output_file = string(@__DIR__, "/../results/bruteforce.csv")
	# 		output_file_exists = isfile(output_file)
	# 		col_names = "n,p1,p2,scale,P(b),P(not b),P'(b),P'(not b),P(b)/P'(b),P(not b)/P'(not b)\n"

	# 		open(output_file, "a") do io
	# 			!output_file_exists && write(io, col_names)
	# 			for scale in [[-1, 1, -1, -1]]
	# 				scale = epsilon * collect(scale)
	# 				p2 = p1 .* (1 .+ scale)
	# 				pfg = generate_example_pfg2(n, p1, p2)
	# 				create_blog_file(pfg, queries, input_file)
	# 				dist = execute_inference_algo(
	# 					string(@__DIR__, "/../instances/ljt-v1.0-jar-with-dependencies.jar"),
	# 					input_file,
	# 					"ve.VarElimEngine",
	# 					string(@__DIR__, "/../results/")
	# 				)
	# 				new_p = ((n/2) * p1 + (n/2) * p2) / n
	# 				new_pfg = generate_example_pfg2(n, new_p, new_p)
	# 				create_blog_file(new_pfg, queries, input_file)
	# 				new_dist = execute_inference_algo(
	# 					string(@__DIR__, "/../instances/ljt-v1.0-jar-with-dependencies.jar"),
	# 					input_file,
	# 					"ve.VarElimEngine",
	# 					string(@__DIR__, "/../results/")
	# 				)

	# 				write(io, string(
	# 					n, ",",
	# 					join(p1, ";"), ",",
	# 					join(p2, ";"), ",",
	# 					join(scale, ";"), ",",
	# 					dist["true"], ",",
	# 					dist["false"], ",",
	# 					new_dist["true"], ",",
	# 					new_dist["false"], ",",
	# 					dist["true"] / new_dist["true"], ",",
	# 					dist["false"] / new_dist["false"],
	# 					"\n"
	# 				))
	# 				flush(io)
	# 			end
	# 		end
	# 	end
	# end
end