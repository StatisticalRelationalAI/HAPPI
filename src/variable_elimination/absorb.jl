# nothing = no evidence
# rvs evidence maps the name of the random variable to a value (nothing for no evidence)
function absorb_evidence(fg::FactorGraph, rvs_evidence::Dict{String, Any})
    # for each factor containing rv in the evidence

        # change potentials: remove potential-entries where RV has different realisation than evidence

        # remove rv from factor
end