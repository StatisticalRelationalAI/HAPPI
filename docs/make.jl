# run from hACP/docs: julia --project=. make.jl
using Documenter, hACP

DocMeta.setdocmeta!(hACP, :DocTestSetup, :(using hACP); recursive=true)

makedocs(
    source = "src",
    format = Documenter.HTML(prettyurls=false),
    sitename = "hACP.jl",
    modules = [hACP],
    pages = [
        "Overview" => "index.md",
        "Theory" => [
            "Introduction" => "introduction.md",
            "Data to PFG" => "from_data_to_pfg.md",
            "Constructing a PFG" => "constr_pfg.md",
        ]
    ],
    doctest = false, ## !! IMPORTANT: should be true generally
    checkdocs=:none, ## DELETE THIS LINE AT SOME POINT 
    remotes = nothing
)