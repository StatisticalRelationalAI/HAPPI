using Documenter, hACP

makedocs(
    source = "src",
    format = Documenter.HTML(prettyurls=false),
    sitename = "hACP.jl",
    modules = [hACP],
    pages = [
        "Introduction" => "index.md",
    ],
    remotes = nothing
)