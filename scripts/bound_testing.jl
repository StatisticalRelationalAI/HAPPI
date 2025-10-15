# run from hACP: julia --project=. scripts/bound_testing.jl
using Plots
using hACP

function eps_distance(eps::Float64, m::Int)::Float64
	# Worst case: Every potential differs by factor (1+eps)
	# (not possible in practice)
	return log((1+eps)^m) - log((1-eps)^m)
end

function eps_distance_squared(eps::Float64, m::Int)::Float64
	# Worst case: Every potential differs by factor (1+eps)
	# (not possible in practice)
	return log(((1+eps)^2)^m) - log(((1-eps)^2)^m)
end

function d_mean(eps::Float64, val::Float64, exp::Int)::Float64
	# One large group of potentials (size exp+1)
	# Numerator is modified joint potential, i.e., mean over all potentials
	# to the power of the group size (exp+1)
	# Denominator is the original joint potential, i.e., product over all vals
	@assert exp > 0 && exp % 2 == 0
	num = ((exp / 2 * val * (1 - eps) + val + exp / 2 * val * (1 + eps)) / (exp+1))^(exp+1)
	denom = (val * (1 - eps))^(exp / 2) * val * (val * (1 + eps))^(exp / 2)
	return log(num / denom)
end

function d_mean_02(eps::Float64, val::Float64, exp::Int)::Float64
	# One large group of potentials (size exp+1) (but now with subtraction of
	# log(denom / num))
	# Numerator is modified joint potential, i.e., mean over all potentials
	# to the power of the group size (exp+1)
	# Denominator is the original joint potential, i.e., product over all vals
	@assert exp > 0 && exp % 2 == 0
	num = ((exp / 2 * val * (1 - eps) + val + exp / 2 * val * (1 + eps)) / (exp+1))^(exp+1)
	denom = (val * (1 - eps))^(exp / 2) * val * (val * (1 + eps))^(exp / 2)
	return log(num / denom) - log(denom / num)
end

function d_mean_03(eps::Float64, val::Float64, exp::Int)::Float64
	# Groups of two potentials each (exp/2 many groups, i.e., exp potentials)
	# Numerator is modified joint potential, i.e., mean over each group (two
	# times per group) to the power of the number of groups (exp/2)
	# Denominator is the original joint potential, i.e., product over all vals
	@assert exp > 0 && exp % 2 == 0
	num = (((val + val * (1 + eps)) / 2)^2)^(exp / 2)
	denom = val^(exp / 2) * (val * (1 + eps))^(exp / 2)
	return log(num / denom) - log(denom / num)
end

function d_mean_04(eps::Float64, val::Float64, exp::Int)::Float64
	# One large group of potentials (size exp+1) skewed towards one end
	# Numerator is modified joint potential, i.e., mean over all potentials
	# to the power of the group size (exp+1)
	# Denominator is the original joint potential, i.e., product over all vals
	@assert exp > 0 && exp % 2 == 0
	num = (((exp-1) * val * (1 - eps) + val + val * (1 + eps)) / (exp+1))^(exp+1)
	denom = (val * (1 - eps))^(exp-1) * val * (val * (1 + eps))
	return log(num / denom) - log(denom / num)
end

function d_mean_05(eps::Float64, val::Float64, exp::Int)::Float64
	# Groups of three potentials each (exp/3 many groups, i.e., exp potentials;
	# maybe one or two additional potentials if exp is not a multiple of 3)
	# Numerator is modified joint potential, i.e., mean over each group (three
	# times per group) to the power of the number of groups (exp/3)
	# Denominator is the original joint potential, i.e., product over all vals
	if exp % 3 != 0 # Ensure exp is a multiple of 3
		exp += 3 - (exp % 3)
	end
	num = (((val * (1 - eps) + val + val * (1 + eps)) / 3)^3)^(exp / 3)
	denom = (val * (1 - eps))^(exp / 3) * val^(exp / 3) * (val * (1 + eps))^(exp / 3)
	return log(num / denom) - log(denom / num)
end

function lowerbound(p::Float64, d::Float64)::Float64
	return (p * (Base.MathConstants.e)^(-d)) / (p * ((Base.MathConstants.e)^(-d) - 1) + 1)
end

function upperbound(p::Float64, d::Float64)::Float64
	return (p * (Base.MathConstants.e)^d) / (p * ((Base.MathConstants.e)^d - 1) + 1)
end

function createplot(d::Float64, file::AbstractString)
	steps = 0.0:0.1:1.0
	y1 = [lowerbound(p, d) for p in steps]
	y2 = [upperbound(p, d) for p in steps]
	plot_ref = plot(
		[i for i in steps],
		[y1, y2],
		xticks = steps,
		fmt = :pdf
	)
	savefig(plot_ref, file)
end



### Entry point ###
if abspath(PROGRAM_FILE) == @__FILE__
	for eps in [0.001, 0.01, 0.1]
		for m in [2, 10, 100, 1000]
			val = 1.0
			d0 = eps_distance(eps, m)
			d1 = eps_distance_squared(eps, m)
			d2 = d_mean(eps, val, m)
			d3 = d_mean_02(eps, val, m)
			d4 = d_mean_03(eps, val, m)
			d5 = d_mean_04(eps, val, m)
			d6 = d_mean_05(eps, val, m)
			@info "eps=$eps, m=$m, d0=$d0, d1=$d1, d2=$d2, d3=$d3, d4=$d4, d5=$d5, d6=$d6"
			createplot(d0, string(@__DIR__, "/../results/plot-eps=$eps-m=$m.pdf"))
			createplot(d1, string(@__DIR__, "/../results/plot-eps=$eps-m=$m-sq.pdf"))
			# createplot(d2, "../results/plotMean-eps=$eps-m=$m-val=$val.pdf")
			# createplot(d3, "../results/plotMean02-eps=$eps-m=$m-val=$val.pdf")
			# createplot(d4, "../results/plotMean03-eps=$eps-m=$m-val=$val.pdf")
			# createplot(d5, "../results/plotMean04-eps=$eps-m=$m-val=$val.pdf")
			# createplot(d6, "../results/plotMean05-eps=$eps-m=$m-val=$val.pdf")
		end
	end
end