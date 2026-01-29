using Random

struct HTMLContent
    content::String
end

# Define how to display as HTML
Base.show(io::IO, ::MIME"text/html", h::HTMLContent) = print(io, h.content)

# add show html for FactorGraph
Base.show(io::IO, ::MIME"text/html", pfg::ParfactorGraph) = print(io, visualize_factor_graph("FactorGraph", pfg))

# Your function
function create_badge(text::String, color::String="blue")
    html = """<span style="background-color:$color; color:white; padding:2px 8px; border-radius:4px;">$text</span>"""
    return HTMLContent(html)
end

function visualize_factor_graph(title::AbstractString, pfg::ParfactorGraph)::AbstractString
    # generate random id
    id = randstring(6)

    # get json representation of factor graph
    json = to_json_representation(pfg)

    script = """<script>
    json = """*json*"""

    let node_positions = null
    window.addEventListener('load', function () {
      init_svg_draggable_pfg(document.getElementById('"""*id*"""'), json, node_positions)
    });
    </script>"""
    
    html = """<div style="width: 100%; height: 300px; display: flex; flex-direction: column;">
        <svg style="border: 1px solid gray;" xmlns="http://www.w3.org/2000/svg" aria-label="Link-Node Diagram of Factor Graph"
        id='""" * id * """'></svg>
        <div style="width: 100%;height: 10px; align-items: center;">
            <center><b>Example</b>: """ * title * """</center>
        </div>
    </div>"""
    return html * script
end