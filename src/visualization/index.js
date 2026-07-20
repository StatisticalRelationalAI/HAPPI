//#region helper functions

/**
 * truncate string to decrease overlap
 * @param {String} str 
 * @returns truncated string
 */
function truncateString(str) {
    return str.length > 5 ? str.substring(0, 5) + ".." : str;
}

// step = 10
const snap = (value) => Math.round(value / 10) * 10;
//#endregion



// src: ChatGPT
function layoutRectangles(rectangles, edges, spacing = 40) {
  // Build adjacency list
  const graph = new Map();
  rectangles.forEach(r => graph.set(r.id, []));
  edges.forEach(([a, b]) => {
    graph.get(a).push(b);
    graph.get(b).push(a);
  });

  // BFS from first rectangle
  const root = rectangles[0].id;
  const visited = new Set();
  const levels = new Map(); // id -> depth

  const queue = [{ id: root, depth: 0 }];
  visited.add(root);
  levels.set(root, 0);

  while (queue.length) {
    const { id, depth } = queue.shift();
    for (const n of graph.get(id)) {
      if (!visited.has(n)) {
        visited.add(n);
        levels.set(n, depth + 1);
        queue.push({ id: n, depth: depth + 1 });
      }
    }
  }

  // Group nodes by level
  const byLevel = {};
  rectangles.forEach(r => {
    const level = levels.get(r.id) ?? 0;
    if (!byLevel[level]) byLevel[level] = [];
    byLevel[level].push(r);
  });

  // Assign positions
  const positions = {};
  let y = 60; // init: 0

  Object.keys(byLevel).sort((a, b) => a - b).forEach(level => {
    let x = 110; // init: 0
    let maxHeight = 0;

    for (const r of byLevel[level]) {
      positions[r.id] = { x, y };
      x += r.width + spacing;
      maxHeight = Math.max(maxHeight, r.height);
    }

    y += maxHeight + spacing;
  });

  return positions;
}


function calculate_node_positions(internal_representation, svg_width, svg_height) {
    node_positions = {}

    // get list of rectangles and edges
    rects = []
    edges = []
    Object.values(internal_representation.nodes).forEach(element => {
        if (element.type == "parameterizedRandomVariable" || element.type == "randomVariable") {
            rects.push({id: element.id, width: 110, height: 60})
        } else {
            // factor
            rects.push({id: element.id, width: 30, height: 40})
            connected_random_vars = element.connectedRandomVariables
            connected_random_vars.forEach(randvar => {
                edges.push([element.id, randvar.id])
            })
        }
    });
    // computed positions
    positions = layoutRectangles(rects, edges, 40)
    return positions
}

function init_svg_draggable_pfg(svg, json_pfg, node_positions) {
    console.log("init pfg with id ", svg.id)
    internal_representation = julia_to_internal_representation(json_pfg)

    if (node_positions == null) {
        // do automatic layout
        boundingClientRect = svg.getBoundingClientRect()
        node_positions = calculate_node_positions(internal_representation, boundingClientRect.width, boundingClientRect.height)
    }

    // change positions in internal representation
    for (let index = 0; index < internal_representation.nodes.length; index++) {
        let element = internal_representation.nodes[index]
        element.x = node_positions[element.id].x
        element.y = node_positions[element.id].y
    }

    add_internal_representation_to_svg(svg, internal_representation)
    makeDraggable(svg, internal_representation);
}

function log_node_positions(svgId) {
    node_positions = {}
    svg = document.getElementById(svgId);
    children = Array.prototype.slice.call(svg.children);
    children = children.filter(s => s.classList.contains("rv") || s.classList.contains("factor"))
    children.forEach(element => {
        let x = element.transform.baseVal.getItem(0).matrix.e
        let y = element.transform.baseVal.getItem(0).matrix.f
        node_positions[element.id] = { "x": x, "y": y }
    });
    // console.log(JSON.stringify(node_positions))
}

function julia_to_internal_representation(julia_representation) {
    let localRepresentation = { nodes: [], edges: [] }

    // prvs
    Object.entries(julia_representation.prvs).forEach(arr => {
        key = arr[0]
        element = arr[1]

        if (element.logvars.length > 0) {
            type = "parameterizedRandomVariable"
            text = element.name + "(" + element.logvars.map(e => e.name).join(", ") + ")"
        } else {
            type = "randomVariable"
            text = element.name
        }

        localRepresentation.nodes.push({
            "id": "r" + key,
            "type": type,
            "text": text,

            // for information
            "range": element.range,

            // for layouting
            "DOM": null,
            "x": 0,
            "y": 0
        })
    });

    // factors
    Object.entries(julia_representation.parfactors).forEach(arr => {
        key = arr[0]
        element = arr[1]

        factor = {
            "id": "f" + key,
            "type": "factor",
            "text": element.name,
            "connectedRandomVariables": [],

            // for information
            "potentials": element.potentials,

            // for layouting
            "domObject": null,
            "x": 0,
            "y": 0
        }

        // add connected prvs
        Object.entries(element.prvs).forEach(arr2 => {
            let rv = localRepresentation.nodes.find(pred => pred.id == "r" + arr2[1].name)
            factor.connectedRandomVariables.push(rv)
        })
        localRepresentation.nodes.push(factor)

    });
    return localRepresentation
}

async function layout_representation(representation, layout_algorithm = "force") {
    // get elks representation
    let elks_representation = {
        id: "root",
        layoutOptions: {
            'elk.algorithm': layout_algorithm,               // or 'force', 'box', etc.
            'elk.direction': 'RIGHT',                 // layout direction
            'elk.spacing.nodeNode': 50,
            'elk.aspectRatio': 1.0,                   // keeps width/height balanced
            'elk.padding': '[top=20,left=20,bottom=20,right=20]'
        },
        children: [],
        edges: []
    }
    let edge_counter = 0
    representation.nodes.forEach(element => {
        if (element.type == "factor") {
            elks_representation.children.push({
                id: element.id,
                width: 22,
                height: 22
            })

            // add edges
            element.connectedRandomVariables.forEach(rv => {
                elks_representation.edges.push({
                    id: "e" + edge_counter,
                    sources: [element.id],
                    targets: [rv.id]
                })
                edge_counter += 1
            })
        } else {
            elks_representation.children.push({
                id: element.id,
                width: 62,
                height: 62
            })
        }
    });

    let elk = new ELK()
    await elk.layout(elks_representation)

    // update x,y
    for (let index = 0; index < representation.nodes.length; index++) {
        let element = representation.nodes[index];
        child = elks_representation.children.find(pred => pred.id == element.id)
        if (child == null) {
            throw Error("element doesnt exist")
        }

        element.x = snap(child.x)
        element.y = snap(child.y)
    }
}

function add_internal_representation_to_svg(svg, representation) {
    // create DOM random variables
    representation.nodes.filter(pred => pred.type == "randomVariable").forEach(element => {
        rv = createSvg_RandomVariable(element.id, element.text, element.x, element.y)
        element.DOM = rv
    })

    representation.nodes.filter(pred => pred.type == "factor").forEach(element => {
        fac = createSvg_Factor(element.id, element.text, element.x, element.y)
        element.DOM = fac

        // add edges
        element.connectedRandomVariables.forEach(rv => {
            edge = createSvg_Edge(element.DOM, rv.DOM)
            representation.edges.push({
                "DOM": edge,
                "DOM_factor": element.DOM,
                "DOM_randomVariable": rv.DOM,
            })
        });
    })

    // add DOM Edges
    representation.edges.forEach(element => {
        svg.appendChild(element.DOM);
    })

    // add DOM Nodes
    representation.nodes.forEach(element => {
        svg.appendChild(element.DOM);
    })
}

//#region create svg elements

function createSvg_Edge(DOM_factor, DOM_randomVariable) {
    const path = document.createElementNS("http://www.w3.org/2000/svg", "path");

    let transform_rv = DOM_randomVariable.transform.baseVal.getItem(0);
    let transform_fac = DOM_factor.transform.baseVal.getItem(0);
    fac_x = transform_fac.matrix.e + 11
    fac_y = transform_fac.matrix.f + 11
    rv_x = transform_rv.matrix.e
    rv_y = transform_rv.matrix.f

    // Set attributes for the path
    path.setAttribute('d', `M ${fac_x} ${fac_y} L ${rv_x} ${rv_y}`);
    path.setAttribute("class", "connection")
    return path
}

function createSvg_RandomVariable(id, text, x, y) {
    // Create the group element
    const group = document.createElementNS("http://www.w3.org/2000/svg", "g");
    group.setAttribute("class", "rv draggable");
    group.setAttribute("id", id)
    group.setAttribute("transform", `translate(${x},${y})`)
    const ellipse_hidden = document.createElementNS("http://www.w3.org/2000/svg", "ellipse");
    ellipse_hidden.setAttribute("class", "hoverEllipse")
    const ellipse = document.createElementNS("http://www.w3.org/2000/svg", "ellipse");
    ellipse.setAttribute("class", "state")

    // text with latex
    let textElementForeign = document.createElementNS("http://www.w3.org/2000/svg", "foreignObject");
    textElementForeign.setAttribute("x", "-40px")
    textElementForeign.setAttribute("y", "-10px")
    textElementForeign.setAttribute("width", "80px")
    textElementForeign.setAttribute("height", "20px")
    let div = document.createElement("div");
    textElementForeign.appendChild(div)
    render_latex_text(text, div)

    group.appendChild(ellipse_hidden);
    group.appendChild(ellipse);
    group.appendChild(textElementForeign);

    return group;
}

function render_latex_text(text, div) {
    method_options = ["mathjax", "temml"]
    method = method_options[0]
    if (method == "mathjax") {
        div.innerHTML = "$$" + text + "$$"
    } else if (method == "temml") {
        temml.render(text, div)
    } else {
        div.innerHTML = text
    }
}

function createSvg_Factor(id, text, x, y) {
    // Create the group element
    const group = document.createElementNS("http://www.w3.org/2000/svg", "g");
    group.setAttribute("class", "factor draggable");
    group.setAttribute("id", id)
    group.setAttribute("transform", `translate(${x},${y})`)
    const rect_hidden = document.createElementNS("http://www.w3.org/2000/svg", "rect");
    rect_hidden.setAttribute("class", "hoverFactor")
    const rect = document.createElementNS("http://www.w3.org/2000/svg", "rect");
    rect.setAttribute("class", "factor")

    let textElementForeign = document.createElementNS("http://www.w3.org/2000/svg", "foreignObject");
    textElementForeign.setAttribute("x", "-30px")
    textElementForeign.setAttribute("y", "20px")
    textElementForeign.setAttribute("width", "80px")
    textElementForeign.setAttribute("height", "20px")
    let div = document.createElement("div");
    textElementForeign.appendChild(div)
    render_latex_text(text, div)

    group.appendChild(rect_hidden);
    group.appendChild(rect);
    group.appendChild(textElementForeign);

    return group;
}

function createSvg_ParFactor(id, text, x, y) {
    // Create the group element
    const group = document.createElementNS("http://www.w3.org/2000/svg", "g");
    group.setAttribute("class", "factor draggable");
    group.setAttribute("id", id)
    group.setAttribute("transform", `translate(${x},${y})`)

    const polygon_hidden = document.createElementNS("http://www.w3.org/2000/svg", "polygon");
    polygon_hidden.setAttribute("points", "0,0 20,0 20,5 25,5 25,10 30,10 30,30 10,30 10,25 5,25 5,20 0,20 0,0");
    polygon_hidden.setAttribute("class", "hoverFactor")

    const rect = document.createElementNS("http://www.w3.org/2000/svg", "rect");
    rect.setAttribute("x", "0px");
    rect.setAttribute("y", "0px");
    rect.setAttribute("class", "factor")
    let rect2 = document.createElementNS("http://www.w3.org/2000/svg", "rect");
    rect2.setAttribute("x", "5px");
    rect2.setAttribute("y", "5px");
    rect2.setAttribute("class", "factor")
    let rect3 = document.createElementNS("http://www.w3.org/2000/svg", "rect");
    rect3.setAttribute("x", "10px");
    rect3.setAttribute("y", "10px");
    rect3.setAttribute("class", "factor")

    const textElement = document.createElementNS("http://www.w3.org/2000/svg", "text");
    textElement.textContent = truncateString(text);
    textElement.setAttribute("x", "16px")
    textElement.setAttribute("y", "45px")
    textElement.setAttribute("dominant-baseline", "middle")

    group.appendChild(polygon_hidden);
    group.appendChild(rect);
    group.appendChild(rect2);
    group.appendChild(rect3);
    group.appendChild(textElement);

    return group;
}

//#endregion

//#region draggable
function makeDraggable(svg, representation) {
    svg.addEventListener('mousedown', startDrag);
    svg.addEventListener('mousemove', drag);
    svg.addEventListener('mouseup', endDrag);
    svg.addEventListener('mouseleave', endDrag);

    svg.addEventListener('touchstart', startDrag);
    svg.addEventListener('touchmove', drag);
    svg.addEventListener('touchend', endDrag);
    svg.addEventListener('touchleave', endDrag);
    svg.addEventListener('touchcancel', endDrag);

    svg.addEventListener("click", onClickListener)

    function getMousePosition(evt) {
        var CTM = svg.getScreenCTM();
        if (evt.touches) { evt = evt.touches[0]; }
        return {
            x: (evt.clientX - CTM.e) / CTM.a,
            y: (evt.clientY - CTM.f) / CTM.d
        };
    }


    let clickOutsideListener = (event) => {
        let group = event.target.closest('g');
        let potential_table = document.getElementById('potential_table');

        // clicked outside 
        // event also fired on the initial click
        if ((group == null || !group.classList.contains("factor")) && !potential_table.contains(event.target)) {
            document.removeEventListener("click", clickOutsideListener)
            potential_table.remove()
        }
    }

    function createTable(data) {
        // Create the table element
        const table = document.createElement('table');
        table.style.borderCollapse = 'collapse'; // For better styling

        // Create the header row if needed
        let thead = document.createElement("thead");
        const headerRow = document.createElement('tr');
        const headerKeyCell = document.createElement('th');
        headerKeyCell.textContent = 'Config';
        const headerValueCell = document.createElement('th');
        headerValueCell.textContent = 'Pot.';
        headerRow.appendChild(headerKeyCell);
        headerRow.appendChild(headerValueCell);
        thead.appendChild(headerRow)
        table.appendChild(thead);

        // Iterate over the data object to create rows
        for (const [key, value] of Object.entries(data)) {
            const row = document.createElement('tr');

            // Key cell
            const keyCell = document.createElement('td');
            keyCell.textContent = key;
            row.appendChild(keyCell);

            // Value cell
            const valueCell = document.createElement('td');
            valueCell.textContent = value.toString(); // Ensure value is a string
            row.appendChild(valueCell);

            table.appendChild(row);
        }

        // Append the table to the container
        return table
    }

    function onClickListener(evt) {
        // console.log("click", evt)
        let group = evt.target.closest('g');
        if (!group) return;

        if (group.classList.contains("factor")) {
            factor = representation.nodes.find(el => el.id == group.id)

            // if potential table already exists
            if(group.querySelector('foreignObject#potential_table') !== null) {
                return
            }
            
            // add potentials table to group
            let foreignElement = document.createElementNS("http://www.w3.org/2000/svg", "foreignObject");
            foreignElement.id = "potential_table"
            foreignElement.setAttribute("x", "20px")
            foreignElement.setAttribute("y", "40px")
            foreignElement.setAttribute("width", "150px")
            foreignElement.setAttribute("height", "200px")

            table = createTable(factor.potentials)
            foreignElement.appendChild(table)
            
            group.appendChild(foreignElement);

            document.addEventListener('click', clickOutsideListener);
        } else if (group.classList.contains("rv")) {
            // do nothing
            return
        }
    }

    var selectedElement, offset, transform;

    function startDrag(evt) {
        // console.log("start drag", evt)
        // always use g for draggable
        const group = evt.target.closest('g');
        if (!group) return;

        if (group.classList.contains('draggable')) {
            selectedElement = group;
            offset = getMousePosition(evt);

            // Make sure the first transform on the element is a translate transform
            var transforms = selectedElement.transform.baseVal;

            // transform should be always be there
            //if (transforms.length === 0 || transforms.getItem(0).type !== SVGTransform.SVG_TRANSFORM_TRANSLATE) {
            //    // Create an transform that translates by (0, 0)
            //    var translate = svg.createSVGTransform();
            //    translate.setTranslate(0, 0);
            //    selectedElement.transform.baseVal.insertItemBefore(translate, 0);
            //}

            // Get initial translation
            transform = transforms.getItem(0);
            offset.x -= transform.matrix.e;
            offset.y -= transform.matrix.f;
        }
    }

    function drag(evt) {
        // console.log("drag", evt)
        if (selectedElement) {
            evt.preventDefault();
            var coord = getMousePosition(evt);

            // only change translate if necessary (transform matrix e,f is the coolumn for translation)
            let snapped_x = snap(coord.x - offset.x)
            let snapped_y = snap(coord.y - offset.y)
            if ((transform.matrix.e - snapped_x) != 0 || (transform.matrix.f - snapped_y) != 0) {
                transform.setTranslate(snapped_x, snapped_y);

                if (selectedElement.classList.contains("factor")) {
                    // selected node is factor
                    fac_x = snapped_x + 11
                    fac_y = snapped_y + 11

                    toUpdatePaths = representation.edges.filter(el => el.DOM_factor === selectedElement)
                    toUpdatePaths.forEach(element => {
                        matrix = element.DOM_randomVariable.transform.baseVal.getItem(0).matrix
                        element.DOM.setAttribute("d", "M " + matrix.e + " " + matrix.f + " L " + fac_x + " " + fac_y)
                    });
                } else {
                    // random variable
                    toUpdatePaths = representation.edges.filter(el => el.DOM_randomVariable === selectedElement)
                    toUpdatePaths.forEach(element => {
                        matrix = element.DOM_factor.transform.baseVal.getItem(0).matrix
                        fac_x = matrix.e + 11
                        fac_y = matrix.f + 11
                        element.DOM.setAttribute("d", "M " + snapped_x + " " + snapped_y + " L " + fac_x + " " + fac_y)
                    });
                }
            }
        }
    }

    function endDrag(evt) {
        // console.log("end drag", evt)
        if (evt.type === 'mouseup') {
            // console.log(evt)
        }
        evt.preventDefault(); // prevent click
        selectedElement = false;
    }
}
//#endregion