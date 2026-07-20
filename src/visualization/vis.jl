using Random
import JSON

struct HTMLContent
    content::String
end

export visualize_factor_graph, dummy_fg_to_pfg

# Define how to display as HTML
Base.show(io::IO, ::MIME"text/html", h::HTMLContent) = print(io, h.content)

# add show html for FactorGraph
Base.show(io::IO, ::MIME"text/html", pfg::ParfactorGraph) = print(io, visualize_factor_graph("ParfactorGraph", pfg))
Base.show(io::IO, ::MIME"text/html", fg::FactorGraph) = print(io, visualize_factor_graph("FactorGraph", fg))

# Your function
function create_badge(text::String, color::String="blue")
    html = """<span style="background-color:$color; color:white; padding:2px 8px; border-radius:4px;">$text</span>"""
    return HTMLContent(html)
end

function visualize_factor_graph(title::AbstractString, graph::Union{ParfactorGraph, FactorGraph})::AbstractString
    json = JSON.json(graph)
    return generate_fg_vis(title, json)
end

function generate_fg_vis(title::String, json::String)::AbstractString 
    # add JavaScript and css
    css = read(joinpath(@__DIR__, "./styles.css"), String)
    js  = read(joinpath(@__DIR__, "./layout_factor_graph.js"), String)

    # generate random id
    id = randstring(6)

    script = """
    <style>$css</style>
    <script>$js</script>
    <script>
    json = """*json*"""

    state = convert_json_to_state_representation(json)
    svgElement = document.getElementById('"""*id*"""')
    add_and_calculate_position_information(state, svgElement)
    render_layout(state, svgElement)

    // window.addEventListener('load', function () {
    // });
    </script>"""
    
    html = """<div style="width: 100%; height: 300px; display: flex; flex-direction: column;">
        <svg class="factorgraph" style="border: 1px solid gray;" xmlns="http://www.w3.org/2000/svg" aria-label="Link-Node Diagram of Factor Graph"
        id='""" * id * """'></svg>
        <!--<div style="width: 100%;height: 10px; align-items: center;">
            <center><b>Example</b>: """ * title * """</center>
        </div> --!>
    </div>"""
    return html * script
end

function dummy_fg_to_pfg(fg::FactorGraph)::ParfactorGraph
    pfg = ParfactorGraph()

    # rvs to prvs
    prvs = Vector{PRV}()
    for rv in rvs(fg)
        new_prv = PRV(name(rv), range(rv).values)
        push!(prvs, new_prv)
        add_prv!(pfg, new_prv)
    end
    
    for factor in factors(fg)
        factor_prvs = filter(x -> name(x) in name.(rvs(factor)), prvs)
        new_parfactor = Parfactor(name(factor), factor_prvs, [])
        add_parfactor!(pfg, new_parfactor)

        # add edges
        for factor_prv in factor_prvs
            add_edge!(pfg, new_parfactor, factor_prv)
        end
    end

    return pfg
end