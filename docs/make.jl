# run from hACP/docs: julia --project=. make.jl
using Documenter, hACP

DocMeta.setdocmeta!(hACP, :DocTestSetup, :(using hACP); recursive=true)

makedocs(
    source = "src",
    format = Documenter.HTML(prettyurls=false),
    assets = [
        "assets/favicon.svg"
    ],
    sitename = "hACP.jl",
    modules = [hACP],
    pages = [
        "Overview" => "index.md",
        "Theory" => [
            "Introduction" => "theory/introduction.md",
            "Data to PFG" => "theory/from_data_to_pfg.md",
            "Constructing a PFG" => "theory/constr_pfg.md",
        ],
        "Guide" => [
            "Getting Started" => "guide/getting_started.md",
        ],
        "Reference" => [
            "Factor Graph" => "reference/fg.md",
            "Database" => "reference/database.md",
            "Parameterized Factor Graph" => "reference/pfg.md",
        ]
    ],
    doctest = false, ## !! IMPORTANT: should be true generally
    checkdocs=:none, ## DELETE THIS LINE AT SOME POINT 
    remotes = nothing
)