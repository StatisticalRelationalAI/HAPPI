# run from hACP/docs: julia --project=. make.jl
using Documenter, hACP

DocMeta.setdocmeta!(hACP, :DocTestSetup, :(using hACP); recursive=true)

makedocs(
    source = "src",
    format = Documenter.HTML(prettyurls=false),
    sitename = "hACP.jl",
    modules = [hACP],
    pages = [
        "Introduction" => "index.md",
        "Theory" => [
            "Introduction" => "theory/introduction.md",
            "Data to PFG" => "theory/from_data_to_pfg.md",
        ],
        "Overview" => [
            "Factor Graphs" => "overview/factor_graph.md",
            "Parameterized FGs" => "overview/par_factor_graph.md",
        ],
        "Reference" => [
            "Factor Graph" => "reference/fg.md",
            "Database" => "reference/database.md",
            "Parameterized Factor Graph" => "reference/pfg.md",
        ]
    ],
    doctest = false, ## !! IMPORTANT: should be true generally
    checkdocs=:none, ## DELETE THIS LINE AT SOME POINT 
    remotes = nothing,
)