//#region add_node

function add_node(state, node_id, svg_element) {
    // factor, parfactor, randvar, par_randvar
    switch (node_information.type) {
        case "factor":
            add_factor(state, node_id, svg_element)
            break
        case "parfactor":
            add_parfactor(state, node_id, svg_element)
            break
        case "randvar":
        case "par_randvar":
            add_randvar(state, node_id, svg_element)
            break
    }
}

function add_factor(state, factor_id, svg_element) {
    node_information = state.nodes.find(s => s.id == factor_id)

    // group contains rect and rect_hidden used to display hover
    let group = document.createElementNS("http://www.w3.org/2000/svg", "g")
    group.setAttribute("width", node_information.width)
    group.setAttribute("height", node_information.height)
    group.setAttribute("class", "factor draggable")
    // group.setAttribute("id", node_information.id)
    group.setAttribute("transform", `translate(${x},${y})`)
    let rect_hidden = document.createElementNS("http://www.w3.org/2000/svg", "rect")
    rect_hidden.setAttribute("class", "hoverFactor")
    let rect = document.createElementNS("http://www.w3.org/2000/svg", "rect")
    rect.setAttribute("class", "factor")

    group.appendChild(rect_hidden)
    group.appendChild(rect)

    // add annotation

    // add to svg and update dom info
    node_information.DOM = group
    layer1 = svg_element.getElementById("layer1")
    svg_element.insertBefore(node_information.DOM, layer1);
}

function add_parfactor(state, factor_id, svg_element) {
    node_information = state.nodes.find(s => s.id == factor_id)

    // group contains rect and rect_hidden used to display hover
    let group = document.createElementNS("http://www.w3.org/2000/svg", "g")
    group.setAttribute("width", node_information.width)
    group.setAttribute("height", node_information.height)
    group.setAttribute("class", "factor draggable")
    group.setAttribute("transform", `translate(${x},${y})`)

    let polygon_hidden = document.createElementNS("http://www.w3.org/2000/svg", "polygon");
    polygon_hidden.setAttribute("points", "0,0 20,0 20,5 25,5 25,10 30,10 30,30 10,30 10,25 5,25 5,20 0,20 0,0");
    polygon_hidden.setAttribute("class", "hoverFactor")

    let rect = document.createElementNS("http://www.w3.org/2000/svg", "rect");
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

    // add annotation

    group.appendChild(polygon_hidden);
    group.appendChild(rect);
    group.appendChild(rect2);
    group.appendChild(rect3);

    // add to svg and update dom info
    node_information.DOM = group
    layer1 = svg_element.getElementById("layer1")
    svg_element.insertBefore(node_information.DOM, layer1);
}

function add_randvar(state, randvar_id, svg_element) {
    // Create the group element
    let group = document.createElementNS("http://www.w3.org/2000/svg", "g");
    group.setAttribute("class", "rv draggable");
    group.setAttribute("transform", `translate(${x},${y})`)
    let ellipse_hidden = document.createElementNS("http://www.w3.org/2000/svg", "ellipse");
    ellipse_hidden.setAttribute("class", "hoverEllipse")
    let ellipse = document.createElementNS("http://www.w3.org/2000/svg", "ellipse");
    ellipse.setAttribute("class", "state")

    // text
    let textElement = document.createElementNS("http://www.w3.org/2000/svg", "text");
    textElement.setAttribute("x", "-40px")
    textElement.setAttribute("y", "-10px")
    textElement.setAttribute("width", "80px")
    textElement.setAttribute("height", "20px")
    textElement.innerHTML = node_information.name
    ellipse.appendChild(textElement)

    /*let textElementForeign = document.createElementNS("http://www.w3.org/2000/svg", "foreignObject");
    textElementForeign.setAttribute("x", "-40px")
    textElementForeign.setAttribute("y", "-10px")
    textElementForeign.setAttribute("width", "80px")
    textElementForeign.setAttribute("height", "20px")
    let div = document.createElement("div");
    textElementForeign.appendChild(div)
    render_latex_text(text, div)*/

    group.appendChild(ellipse_hidden);
    group.appendChild(ellipse);
    group.appendChild(textElementForeign);

    // add to svg and update dom info
    node_information.DOM = group
    layer1 = svg_element.getElementById("layer1")
    svg_element.insertBefore(node_information.DOM, layer1);
}
//#endregion

function update_node(state, node_id, svg_element) {
    node_information = state.nodes.find(s => s.id == node_id)
    node_information.DOM.setAttribute("width", node_information.width)
    node_information.DOM.setAttribute("height", node_information.height)
    node_information.DOM.setAttribute("transform", `translate(${x},${y})`)

    // update edges (includes updating annotations, context info)
    state.edges.forEach(element => {
        if (element.node_1 == node_information.id || element.node_2 == node_information.id) {
            update_edge(state, element, svg_element)
        }
    });

    // update annotations
    state.annotations.forEach(element => {
        if (element.anchor == "node_" + node_information.id) {
            update_annotation(state, element.id, svg_element)
        }
    });

    // update context info
}

function remove_node(state, node_id, svg_element) {
    node_information = state.nodes.find(s => s.id == node_id)

    // remove edges (includinf edge annotations)
    state.edges.forEach(element => {
        if (element.node_1 == node_information.id || element.node_2 == node_information.id) {
            remove_edge(state, element, svg_element)
        }
    });

    // remove node annotations
    state.annotations.forEach(element => {
        if (element.anchor == "node_" + node_information.id) {
            remove_annotation(state, element.id, svg_element)
        }
    });

    // update context info
}

function add_edge(state, node_1_id, node_2_id, svg_element) {
    let node_information_1 = state.nodes.find(s => s.id == edge_tuple[0])
    let node_information_2 = state.nodes.find(s => s.id == edge_tuple[1])
    let edge_information = state.edges.find(s => (s.node_1 == node_1_id && s.node_2 == node_2_id) || (s.node_1 == node_2_id && s.node_2 == node_1_id))

    let path = document.createElementNS("http://www.w3.org/2000/svg", "path");

    let transform_node1 = node_information_1.DOM.transform.baseVal.getItem(0);
    let transform_node2 = node_information_1.DOM.transform.baseVal.getItem(0);
    node1_x = transform_node1.matrix.e + 11
    node1_y = transform_node1.matrix.f + 11
    node2_x = transform_node2.matrix.e
    node2_y = transform_node2.matrix.f

    // Set attributes for the path
    path.setAttribute('d', `M ${fac_x} ${fac_y} L ${rv_x} ${rv_y}`);
    path.setAttribute("class", "connection")

    // add to svg and update dom info
    edge_information.DOM = path
    layer2 = svg_element.getElementById("layer2")
    svg_element.insertBefore(edge_information.DOM, layer2);
}

function update_edge(state, node_1_id, node_2_id, svg_element) {

    // update annotations

    // update context info
}

function remove_edge(state, edge_tuple, svg_element) {

}

function add_annotation(state, annotation_id, svg_element) {

}

function remove_annotation(state, annotation_id, svg_element) {

}

function update_annotation(state, annotation_id, svg_element) {

}