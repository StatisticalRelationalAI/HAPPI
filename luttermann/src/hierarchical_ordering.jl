using Clustering, Dates, Plots, DataFrames

# include("fg/factor_graph.jl")
include(joinpath(@__DIR__, "fg", "factor_graph.jl"))
@isdefined(FactorGraph)       || include(string(@__DIR__, "/fg/factor_graph.jl"))
@isdefined(DataBase)          || include(string(@__DIR__, "/database/database.jl"))
@isdefined(ParfactorGraph)    || include(string(@__DIR__, "/pfg/parfactor_graph.jl"))
@isdefined(dataframe_to_num!) || include(string(@__DIR__, "/database/dataframes.jl"))
@isdefined(learn_pfg!)        || include(string(@__DIR__, "/database/learning.jl"))

"Implementation of the One-dimensional eps-Equivalence Distance (Definition 4 in Speller et al.)"
function distance_1DEED(
    vec_1::Vector{Number},
    vec_2::Vector{Number}
)::Number
    element_wise_function = (element1::Number, element2::Number) -> (abs(element1 - element2) / min(abs(element1), abs(element2)))
    return maximum(element_wise_function.(vec_1 ,vec_2)) # broadcast operation and return max
end

"function distance_1DEED(
    phi_1::Factor,
    phi_2::Factor
)
    return distance_1DEED(phi_1., phi_2.)
end"

function hierarchical_clustering(
    factor_graph::FactorGraph,
    linkage::Symbol = :complete
)
    # create distance matrix
    m = factor_graph.numfactors
    distance_matrix = zeros(m, m)
    factors = factor_graph.factors
    for i in 1:m
        for j in 1:i-1
            distance_matrix[i,j] = distance_1DEED(factors[i], factors[j])
        end
    end

    # apply clustering
    hclust_result = hclust(distance_matrix, linkage, :U)

    # show dendrogram
    plot(hclust_result)
end

function run_hierarchical_clustering()
    patient = DataFrame(
        patient_id=["alice", "bob", "charlie", "dave", "eve"],
        #age=[">=18", ">=18", ">=18", "<18", "<18"],
        age=[true, true, true, false, false],
        #hairColour=["H", "H", "H", "D", "D"]
        hairColour=[true, true, true, false, false]
    )

    medication = DataFrame(
        medication_id=["m1", "m2", "m3", "m4", "m5"],
        #costs=["high", "high", "low", "low", "high"]
        costs=[true, true, false, false, true]
    )

    treat = DataFrame(
        patient_id=["alice", "alice", "bob", "bob", "charlie", "charlie"],
        medication_id=["m1", "m2", "m3", "m4", "m3", "m4"]
    )

    er = Schema()
    e_patient = Entity("patient")
    add_attribute!(e_patient, Attribute("age", range(patient, "age")))
    add_attribute!(e_patient, Attribute("hairColour", range(patient, "hairColour")))
    add_entity!(er, e_patient)
    e_medication = Entity("medication")
    add_attribute!(e_medication, Attribute("costs", range(medication, "costs")))
    add_entity!(er, e_medication)
    add_relationship!(er, Relationship("treat", (e_patient, e_medication), ManyToMany))


    db = DataBase(er)
    add_table!(db, "patient", patient)
    add_table!(db, "medication", medication)
    add_table!(db, "treat", treat)
    set_ids!(db, "patient", [:patient_id])
    set_ids!(db, "medication", [:medication_id])
    set_ids!(db, "treat", [:patient_id, :medication_id])


    pfg = learn_pfg!(db, 0.5)
    # get clustering result
    print("Hallo")
end

### Entry point ###
if abspath(PROGRAM_FILE) == @__FILE__
	"debug" in ARGS && (ENV["JULIA_DEBUG"] = "all")
	start = Dates.now()
    
    run_hierarchical_clustering()

	@info "=> Start:      $start"
	@info "=> End:        $(Dates.now())"
	@info "=> Total time: $(Dates.now() - start)"
end