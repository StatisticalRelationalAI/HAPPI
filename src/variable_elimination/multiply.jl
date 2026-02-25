export multiply!

function multiply!(fg::FactorGraph, factor1_name::String, factor2_name::String)
    # for each factor containing rv given by the name
    f1 = get_factor(fg, factor1_name)
    f2 = get_factor(fg, factor2_name)

    # continue here
end