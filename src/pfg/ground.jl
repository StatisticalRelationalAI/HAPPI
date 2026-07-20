export ground

"""
	ground(pfg::ParfactorGraph)::FactorGraph

Ground the parfactor graph `pfg` and return the corresponding factor graph.

NOTE: This function is only implemented for parfactor graphs without any
constraints and counted random variables.
"""
function ground(pfg::ParfactorGraph)::FactorGraph
	fg = FactorGraph()

	for prv in prvs(pfg)
		# TODO: how to treat counted random variable ??
		doms = [domain(lv) for lv in logvars(prv)]
		for conf in Iterators.product(doms...)
			rv_suffix = join(conf, ".")
			rv_name = isempty(rv_suffix) ? name(prv) : string(name(prv), ".", rv_suffix)
			add_rv!(fg, DiscreteRV(rv_name, range(prv)))
		end
	end

	for pf in parfactors(pfg)
		@assert isempty(logvars(constraint(pf)))
		doms = Dict(lv => domain(lv) for lv in logvars(pf))
		doms_rev = Dict()
		for lv in logvars(pf), d in domain(lv)
			doms_rev[d] = lv
		end

		idx = 1
		for conf in Iterators.product(values(doms)...)
			lv_d = Dict(doms_rev[d] => d for d in conf)
			rvs = Vector{DiscreteRV}()
			for prv in prvs(pf)
				lvs_joined = join([lv_d[lv] for lv in logvars(prv)], ".")
				rv_name = isempty(lvs_joined) ? name(prv) : string(name(prv), ".", lvs_joined)
				push!(rvs, get_rv(fg, rv_name))
			end
			f = DiscreteFactor(string(name(pf), "_", idx), rvs, SparseDiscretePotentials())
			f.potentials = pf.potentials
			add_factor!(fg, f)
			for rv in rvs
				add_edge!(fg, rv, f)
			end
			idx += 1
		end
	end

	return fg
end
