# run from hACP: julia --project=. scripts/run_db_example.jl
using DataFrames
using hACP

exams = DataFrame(
    gender=["male", "female"],
    ethnicity=["group A", "group B", "group C", "group D", "group E"],
    parental_level=["some college", "associate's degree", "high school", "some high school", "bachelor's degree"],
    lunch=["standard", "free/reduced"],
    test_preparation=["none", "completed"],
    math_score=[]
)

er = Schema()
e_exams = Entity("exams")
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
color_passing_result, factor_graph_cache = algo(fg_cpy_res, nothing, epsilon)
new_pfg, rv_to_ind = groups_to_pfg(fg_cpy_res, color_passing_result, factor_graph_cache)

println(to_json_representation(new_pfg))
# println(pfg)