# run from hACP: julia --project=. scripts/run_db_example.jl
using DataFrames
using hACP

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


pfg = learn_pfg!(db, 0.5)

# run eps-acp color passing
epsilon = 0.1
algo = advanced_color_passing!
fg_cpy_res = ground(pfg)
node_c, factor_c, com_args_cache, hist_cache = algo(fg_cpy_res, Dict{Factor,Int}(), epsilon)
new_pfg, rv_to_ind = groups_to_pfg(
    fg_cpy_res,
    node_c,
    factor_c,
    com_args_cache,
    hist_cache
)

println(to_json_representation(new_pfg))
# println(pfg)