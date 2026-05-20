using Random
import JSON

struct HTMLContent
    content::String
end

export visualize_factor_graph, dummy_fg_to_pfg

# Define how to display as HTML
Base.show(io::IO, ::MIME"text/html", h::HTMLContent) = print(io, h.content)

# add show html for FactorGraph
Base.show(io::IO, ::MIME"text/html", pfg::ParfactorGraph) = print(io, visualize_factor_graph("FactorGraph", pfg))

# Your function
function create_badge(text::String, color::String="blue")
    html = """<span style="background-color:$color; color:white; padding:2px 8px; border-radius:4px;">$text</span>"""
    return HTMLContent(html)
end

# DEPRECATED
function to_json_representation(pfg::ParfactorGraph)::String
	return JSON.json(pfg)

	"""
	# add prvs
	rv = "'rvs': [ "
	for key in keys(pfg.prvs)
		# key and name are the same
		str_range = join(string.(range(pfg.prvs[key])), ", ")
    	rv *= "{ 'name': '$(name(pfg.prvs[key]))', 'range': [$(str_range)] }, "
		print(pfg.prvs[key].counted_over)
	end
	rv *= " ], "

	# parfactors
	pf = "'pf': [ "
	for key in keys(pfg.parfactors)
    	pf *= "{ 'name': '$(name(pfg.parfactors[key]))', 'rvs': [\"$( join(string.(prvs(pfg.parfactors[key])), "\", \"") )\"] }, "
	end
	pf *= " ], "

	return "{" * rv * pf * " }"
	"""
end

function visualize_factor_graph(title::AbstractString, pfg::ParfactorGraph)::AbstractString
    # add JavaScript and css
    css = read(joinpath(@__DIR__, "./styles.css"), String)
    js  = read(joinpath(@__DIR__, "./index.js"), String)

    # generate random id
    id = randstring(6)

    # get json representation of factor graph
    json = JSON.json(pfg)

    script = """
    <style>$css</style>
    <script>$js</script>
    <script>
    json = """*json*"""

    node_positions = null
    // window.addEventListener('load', function () {
    init_svg_draggable_pfg(document.getElementById('"""*id*"""'), json, node_positions)
    // });
    </script>"""
    
    html = """<div style="width: 100%; height: 300px; display: flex; flex-direction: column;">
        <svg class="factorgraph" style="border: 1px solid gray;" xmlns="http://www.w3.org/2000/svg" aria-label="Link-Node Diagram of Factor Graph"
        id='""" * id * """'></svg>
        <div style="width: 100%;height: 10px; align-items: center;">
            <center><b>Example</b>: """ * title * """</center>
        </div>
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