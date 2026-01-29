# API Overview

| Function | Short description | Return | MISC |
|:---------|:------------------|:-------|:-----|
|[`FactorGraphCache(epsilon)`](@ref FactorGraphCache(epsilon::Float64))| Empty Factor Graph for a given `epsilon` |[`FactorGraphCache`](@ref)||
|[`is_rv_commutative(fg, fgc, f, rv)`](@ref is_rv_commutative(fg::FactorGraph, fgc::hACP.FactorGraphCache, f::Factor, rv::RandVar))|  |`Bool`||
|[`factors_are_eps_equivalent(fgc, f1, f2, epsilon)::Bool`](@ref hACP.factors_are_eps_equivalent(fgc::FactorGraphCache, f1::Factor, f2::Factor, epsilon::Float64)::Bool)| Check weather two factors `f1`and `f2` are epsilon equivalent |`Bool`||