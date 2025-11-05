# run from hACP: julia --project=. scripts/run_hACP.jl
using Dates
using DataFrames
using hACP

function evaluate_on_mimic_iv()
    mimic_dir = string(@__DIR__, "../instances/mimic/")
    jar_file = string(@__DIR__, "../instances/ljt-v1.0-jar-with-dependencies.jar")
    seed = 123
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
    add_attribute!(e_patient, Attribute("age", df_col_range(patient, "age")))
    add_attribute!(e_patient, Attribute("hairColour", df_col_range(patient, "hairColour")))
    add_entity!(er, e_patient)
    e_medication = Entity("medication")
    add_attribute!(e_medication, Attribute("costs", df_col_range(medication, "costs")))
    add_entity!(er, e_medication)
    add_relationship!(er, Relationship("treat", (e_patient, e_medication), ManyToMany))

    db = DataBase(er)
    add_table!(db, "patient", patient)
    add_table!(db, "medication", medication)
    add_table!(db, "treat", treat)
    set_ids!(db, "patient", [:patient_id])
    set_ids!(db, "medication", [:medication_id])
    set_ids!(db, "treat", [:patient_id, :medication_id])

    choosen_epsilon = 0.3
    fg = construct_fg!(db, choosen_epsilon)
    # hierarchical_advanced_color_passing!(fg, choosen_epsilon)
    for factor in factors(fg)
        sum_pot = 0
        for t in potentials(factor)
            sum_pot += t[2]
        end
        if sum_pot != 0
            for t in potentials(factor)
                t[2] = t[2] / sum_pot
            end
        end

        for t in potentials(factor)
            print(t[2])
        end
    end
end

# main
start = Dates.now()

run_hierarchical_clustering()

@info "=> Start:      $start"
@info "=> End:        $(Dates.now())"
@info "=> Total time: $(Dates.now() - start)"