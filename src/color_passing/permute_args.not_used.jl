"""
	permute_args!(f1::Factor, f2::Factor, epsilon::Float64 = 0.0)::Bool

Permute the arguments of `f1` such that its potentials are identical to
those of `f2`. Return `true` if a permutation was found and performed,
otherwise `false` (in this case, no changes are made).
"""
function permute_args!(f1::Factor, f2::Factor, epsilon::Float64 = 0.0)::Bool
	@assert length(rvs(f1)) == length(rvs(f2))

	# Note: Currently only for Boolean RVs
	@assert all(x -> range(x) == [true, false] || range(x) == [false, true], rvs(f1))
	@assert all(x -> range(x) == [true, false] || range(x) == [false, true], rvs(f2))

	for perm in permutations(1:length(rvs(f1)))
		found_mismatch = false
		for c in sort([collect((Base.Iterators.product(map(x -> range(x), rvs(f1))...)))...], rev=true)
			conf = collect(c)
			conf_permutated = [conf[perm[i]] for i in eachindex(conf)]
			if !is_equal_epsilon(potential(f2, conf), potential(f1, conf_permutated), epsilon)
				found_mismatch = true
				break
			end
		end
		if !found_mismatch
			perm == 1:length(rvs(f1)) && return true # No changes in order
			rvs_new_order = Vector{DiscreteRV}(undef, length(rvs(f1)))
			for i in eachindex(perm)
				rvs_new_order[perm[i]] = f1.rvs[i]
			end
			f1.rvs = rvs_new_order
			old_potentials = deepcopy(f1.potentials)
			for conf in keys(f2.potentials)
				conf_arr = split(conf, ",")
				conf_permutated = [conf_arr[perm[i]] for i in eachindex(conf_arr)]
				f1.potentials[join(conf_permutated, ",")] = old_potentials[conf]
			end
			return true
		end
	end

	return false
end