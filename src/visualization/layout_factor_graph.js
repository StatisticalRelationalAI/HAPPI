//#region calculate layout
function is_connected(state, first_node_id, second_node_id) {
    for (edge in state.edges) {
        if ((edge.node_1 == first_node_id && edge.node_2 == second_node_id) || (edge.node_1 == second_node_id && edge.node_2 == first_node_id)) {
            return true
        }
    }
    return false
}


// src: Gemini 3.1 Pro
// changes made
/**
 * Calculates a force-directed layout constrained within a specific width and height.
 * 
 * @param {Array} nodes - Array of objects with {width, height}
 * @param {Array} adjMatrix - 2D Array representing edge connections
 * @param {number} maxWidth - Maximum width of the bounding box
 * @param {number} maxHeight - Maximum height of the bounding box
 * @param {Object} options - Configuration for the physics simulation
 * @returns {Array} - Array of nodes with added {x, y, cx, cy} properties
 */
function calculateConstrainedForceLayout(nodes, adjMatrix, maxWidth, maxHeight, options = {}) {
    const numNodes = nodes.length;

    // Physics parameters
    const ITERATIONS = options.iterations || 300;
    const REPULSION = options.repulsion || 40000;
    const SPRING_CONSTANT = options.spring || 0.05;
    const SPRING_LENGTH = options.springLength || 60;
    const DAMPING = options.damping || 0.8;      // Friction (lower = less jitter against walls)
    const GRAVITY = options.gravity || 0.05;     // Pull towards center of the box

    const centerX = maxWidth / 2;
    const centerY = maxHeight / 2;

    // 1. Initialize nodes (using center coordinates 'cx' and 'cy' for physics)
    const layoutNodes = nodes.map(node => ({
        ...node,
        // Approximate radius for repulsion calculation
        radius: Math.sqrt(node.width * node.width + node.height * node.height) / 2,
        // Start randomly within the box
        cx: (Math.random() * (maxWidth - node.width)) + (node.width / 2),
        cy: (Math.random() * (maxHeight - node.height)) + (node.height / 2),
        vx: 0,
        vy: 0
    }));

    // 2. Simulation loop
    for (let iter = 0; iter < ITERATIONS; iter++) {

        const forces = Array.from({ length: numNodes }, () => ({ x: 0, y: 0 }));

        for (let i = 0; i < numNodes; i++) {
            const node1 = layoutNodes[i];

            // A. Gravity - gently pull everything towards the center of the box
            forces[i].x += (centerX - node1.cx) * GRAVITY;
            forces[i].y += (centerY - node1.cy) * GRAVITY;

            for (let j = i + 1; j < numNodes; j++) {
                const node2 = layoutNodes[j];

                let dx = node1.cx - node2.cx;
                let dy = node1.cy - node2.cy;
                let distance = Math.sqrt(dx * dx + dy * dy);

                // Prevent overlap division errors
                if (distance === 0) {
                    dx = (Math.random() - 0.5) * 2;
                    dy = (Math.random() - 0.5) * 2;
                    distance = Math.sqrt(dx * dx + dy * dy);
                }

                const dirX = dx / distance;
                const dirY = dy / distance;

                // --- B. Repulsion Force ---
                // ChatGPT:
                const minDistance = node1.radius + node2.radius;
                const safeDistance = Math.max(distance, minDistance * 0.8);

                const repulsionForce = REPULSION / (safeDistance * safeDistance);

                // GEMINI: 
                // let actualDistance = distance - (node1.radius + node2.radius);
                // if (actualDistance < 1) actualDistance = 1; // Prevent infinity
                // const repulsionForce = REPULSION / (actualDistance * actualDistance);

                forces[i].x += dirX * repulsionForce;
                forces[i].y += dirY * repulsionForce;
                forces[j].x -= dirX * repulsionForce;
                forces[j].y -= dirY * repulsionForce;

                // --- C. Attraction Force (Connected nodes) ---
                if (adjMatrix[i][j] > 0 || adjMatrix[j][i] > 0) {
                    const idealDistance = SPRING_LENGTH + node1.radius + node2.radius;
                    const attractionForce = (distance - idealDistance) * SPRING_CONSTANT;

                    forces[i].x -= dirX * attractionForce;
                    forces[i].y -= dirY * attractionForce;
                    forces[j].x += dirX * attractionForce;
                    forces[j].y += dirY * attractionForce;
                }
            }
        }

        // 3. Apply forces, update positions, and enforce Boundaries
        for (let i = 0; i < numNodes; i++) {
            const node = layoutNodes[i];

            node.vx = (node.vx + forces[i].x) * DAMPING;
            node.vy = (node.vy + forces[i].y) * DAMPING;

            // Cap maximum velocity to prevent simulation explosion
            node.vx = Math.max(-30, Math.min(30, node.vx));
            node.vy = Math.max(-30, Math.min(30, node.vy));

            node.cx += node.vx;
            node.cy += node.vy;

            // --- D. Bounding Box Enforcement ---
            // Calculate limits based on node dimensions to keep the WHOLE node in the box
            let minX = node.width / 2;
            let maxX = maxWidth - (node.width / 2);
            let minY = node.height / 2;
            let maxY = maxHeight - (node.height / 2);

            // Edge case: if the node is somehow bigger than the box itself, force it to the center
            if (minX > maxX) { minX = centerX; maxX = centerX; }
            if (minY > maxY) { minY = centerY; maxY = centerY; }

            // Bounce off walls
            if (node.cx < minX) {
                node.cx = minX;
                node.vx *= -1; // Bounce back
            } else if (node.cx > maxX) {
                node.cx = maxX;
                node.vx *= -1;
            }

            if (node.cy < minY) {
                node.cy = minY;
                node.vy *= -1;
            } else if (node.cy > maxY) {
                node.cy = maxY;
                node.vy *= -1;
            }
            // TODO: change
            node.x = node.cx
            node.y = node.cy
        }
    }

    // 4. Return the finalized positions (removing physics metadata)
    for (let node of layoutNodes) {
        delete node.radius
        delete node.vx
        delete node.vy
    }

    return layoutNodes
}

function add_and_calculate_position_information(state, svg_element) {
    max_width = svg_element.getBoundingClientRect().width
    max_height = svg_element.getBoundingClientRect().height

    // calculate adjacency matrix
    let adjMatrix = []
    for (let i = 0; i < state.nodes.length; i++) {
        let row = []
        for (let j = 0; j < state.nodes.length; j++) {
            is_connected(state, state.nodes[i], state.nodes[j])
        }
        adjMatrix.push(row)
    }

    // calculate positions and add them to the representation
    let new_node_list = calculateConstrainedForceLayout(state.nodes, adjMatrix, max_width, max_height, {})
    state.nodes = new_node_list

    // add edge positions
    for (let i = 0; i < state.edges.length; i++) {
        let edge = state.edges[i]

        node_1 = state.nodes.find(x => x.id == edge.node_1)
        node_2 = state.nodes.find(x => x.id == edge.node_2)

        edge.x1 = node_1.cx
        edge.y1 = node_1.cy

        // node_2 is factor with is a rectangle
        edge.x2 = node_2.cx + 10
        edge.y2 = node_2.cy + 10
    }

    // add annotation positions
    for (let i = 0; i < state.annotations.length; i++) {
        let annotation = state.annotations[i]

        if (annotation.anchor.startsWith("node")) {
            node_id = parseInt(annotation.anchor.substring(5))
            node = state.nodes.find(x => x.id == node_id)

            // TODO: add position top / ...
            annotation.x = node.cx + (node.width / 2 ) - annotation.label.length * 5
            annotation.y = node.cy + node.height + 8
        }
        // edge
        else {
            // TODO: support edges
            throw Error("not implemented")
        }
    }
}
//#endregion

//#region render_items

function add_node(state, node_id, svg_element) {
    let node_information = state.nodes.find(s => s.id == node_id)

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
    group.setAttribute("id", "node_" + node_information.id)
    // group.setAttribute("id", node_information.id)
    group.setAttribute("transform", `translate(${node_information.x},${node_information.y})`)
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
    let node_information = state.nodes.find(s => s.id == factor_id)

    // group contains rect and rect_hidden used to display hover
    let group = document.createElementNS("http://www.w3.org/2000/svg", "g")
    group.setAttribute("width", node_information.width)
    group.setAttribute("height", node_information.height)
    group.setAttribute("class", "factor draggable")
    group.setAttribute("id", "node_" + node_information.id)
    group.setAttribute("transform", `translate(${node_information.x},${node_information.y})`)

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
    let node_information = state.nodes.find(s => s.id == randvar_id)

    // Create the group element
    let group = document.createElementNS("http://www.w3.org/2000/svg", "g");
    group.setAttribute("class", "rv draggable");
    group.setAttribute("transform", `translate(${node_information.x},${node_information.y})`)
    group.setAttribute("id", "node_" + node_information.id)
    let ellipse_hidden = document.createElementNS("http://www.w3.org/2000/svg", "ellipse");
    ellipse_hidden.setAttribute("class", "hoverEllipse")
    let ellipse = document.createElementNS("http://www.w3.org/2000/svg", "ellipse");
    ellipse.setAttribute("class", "state")

    // text
    let textElement = document.createElementNS("http://www.w3.org/2000/svg", "text");
    textElement.setAttribute("x", 0)
    textElement.setAttribute("y", 0)
    textElement.setAttribute("alignment-baseline", "middle")
    textElement.setAttribute("text-anchor", "middle")
    textElement.innerHTML = node_information.name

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
    group.appendChild(textElement)

    // add to svg and update dom info
    node_information.DOM = group
    layer1 = svg_element.getElementById("layer1")
    svg_element.insertBefore(node_information.DOM, layer1);
}

function update_node(state, node_id, svg_element) {
    node_information = state.nodes.find(s => s.id == node_id)
    node_information.DOM.setAttribute("width", node_information.width)
    node_information.DOM.setAttribute("height", node_information.height)
    node_information.DOM.setAttribute("transform", `translate(${node_information.x},${node_information.y})`)

    // update edges (includes updating annotations, context info)
    state.edges.forEach(element => {
        if (element.node_1 == node_information.id || element.node_2 == node_information.id) {
            update_edge(state, element.node_1, element.node_2, svg_element)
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

    // remove edges (include edge annotations)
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

    node_information.DOM.remove()
    delete node_information.DOM
}

function add_edge(state, node_1_id, node_2_id, svg_element) {
    let edge_information = state.edges.find(s => (s.node_1 == node_1_id && s.node_2 == node_2_id) || (s.node_1 == node_2_id && s.node_2 == node_1_id))

    let path = document.createElementNS("http://www.w3.org/2000/svg", "path");
    path.setAttribute('d', `M ${edge_information.x1} ${edge_information.y1} L ${edge_information.x2} ${edge_information.y2}`);
    path.setAttribute("class", "connection")

    // add to svg and update dom info
    edge_information.DOM = path
    layer2 = svg_element.getElementById("layer2")
    svg_element.insertBefore(edge_information.DOM, layer2);
}

function update_edge(state, node_1_id, node_2_id, svg_element) {
    let edge_information = state.edges.find(s => (s.node_1 == node_1_id && s.node_2 == node_2_id) || (s.node_1 == node_2_id && s.node_2 == node_1_id))

    edge_information.DOM.setAttribute('d', `M ${edge_information.x1} ${edge_information.y1} L ${edge_information.x2} ${edge_information.y2}`);

    // TODO: update edge annotations

    // update context info
}

function remove_edge(state, edge_tuple, svg_element) {
    let edge_information = state.edges.find(s => (s.node_1 == node_1_id && s.node_2 == node_2_id) || (s.node_1 == node_2_id && s.node_2 == node_1_id))
    edge_information.DOM.setAttribute('d', `M ${edge_information.x1} ${edge_information.y1} L ${edge_information.x2} ${edge_information.y2}`);

    // update context info

    edge_information.DOM.remove()
    delete edge_information.DOM
}

function add_annotation(state, annotation_id, svg_element) {
    let annotation_information = state.annotations.find(s => s.id == annotation_id)

    let text_element = document.createElementNS("http://www.w3.org/2000/svg", "text");
    // TODO: Latex support
    text_element.innerHTML = annotation_information.label
    text_element.setAttribute('x', annotation_information.x);
    text_element.setAttribute("y", annotation_information.y)
    text_element.setAttribute("class", "annotation")

    // add to svg and update dom info
    annotation_information.DOM = text_element
    layer3 = svg_element.getElementById("layer3")
    svg_element.insertBefore(annotation_information.DOM, layer3);
}

function remove_annotation(state, annotation_id, svg_element) {
    let annotation = state.annotations.find(s => s.id == annotation_id)
    annotation.DOM.remove()
    delete annotation.DOM
}

function update_annotation(state, annotation_id, svg_element) {
    let annotation_information = state.annotations.find(s => s.id == annotation_id)
    annotation_information.DOM.innerHTML = annotation_information.label
    annotation_information.DOM.setAttribute('x', annotation_information.x);
    annotation_information.DOM.setAttribute("y", annotation_information.y)
}
//#endregion

function getMousePosition(evt, svg_element) {
    var CTM = svg_element.getScreenCTM();
    if (evt.touches) { evt = evt.touches[0]; }
    return {
        x: (evt.clientX - CTM.e) / CTM.a,
        y: (evt.clientY - CTM.f) / CTM.d
    };
}

function updateNodePositionAndSubsequent(state, node_id, new_x, new_y) {
    let node_information = state.nodes.find(s => s.id == node_id)
    node_information.cx = new_x
    node_information.x = new_x
    node_information.y = new_y
    node_information.cy = new_y

    // set edge positions
    for (let i = 0; i < state.edges.length; i++) {
        if (state.edges[i].node_1 == node_id || state.edges[i].node_2 == node_id) {
            let edge = state.edges[i]
            node_1 = state.nodes.find(x => x.id == edge.node_1)
            node_2 = state.nodes.find(x => x.id == edge.node_2)

            edge.x1 = node_1.cx
            edge.y1 = node_1.cy
            // factor
            edge.x2 = node_2.cx + 10
            edge.y2 = node_2.cy + 10
        }
    }

    // set annotation positions
    for (let i = 0; i < state.annotations.length; i++) {
        let annotation = state.annotations[i]

        if (annotation.anchor.startsWith("node") && parseInt(annotation.anchor.substring(5)) == node_id ) {
            
            node = state.nodes.find(x => x.id == node_id)
            
            annotation.x = node.cx + (node.width / 2 ) - annotation.label.length * 5
            annotation.y = node.cy + node.height + 8
        }
        // edge
        else if (annotation.anchor.startsWith("edge")){
            // TODO: support edges
            throw Error("not implemented")
        }
    }
}

function snap(value, grid_snap) {
    return Math.round(value / grid_snap) * grid_snap
}

function makeNodesMovable(state, svg_element) {
    const GRID_SNAP = 10

    svg_element.addEventListener('mousedown', startDrag);
    svg_element.addEventListener('mousemove', drag);
    svg_element.addEventListener('mouseup', endDrag);
    svg_element.addEventListener('mouseleave', endDrag);

    svg_element.addEventListener('touchstart', startDrag);
    svg_element.addEventListener('touchmove', drag);
    svg_element.addEventListener('touchend', endDrag);
    svg_element.addEventListener('touchleave', endDrag);
    svg_element.addEventListener('touchcancel', endDrag);

    var selectedElement, offset, transform;

    function startDrag(evt) {
        // console.log("start drag", evt)
        // always use g for draggable
        const group = evt.target.closest('g');
        if (!group) return;

        if (group.classList.contains('draggable')) {
            selectedElement = group;
            offset = getMousePosition(evt, svg_element);

            // Make sure the first transform on the element is a translate transform
            var transforms = selectedElement.transform.baseVal;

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
            var coord = getMousePosition(evt, svg_element);

            // get node_id
            let node_id = parseInt(selectedElement.id.substring(5))

            // only change translate if necessary (transform matrix e,f is the coolumn for translation)
            let snapped_x = snap(coord.x - offset.x, GRID_SNAP)
            let snapped_y = snap(coord.y - offset.y, GRID_SNAP)
            if ((transform.matrix.e - snapped_x) != 0 || (transform.matrix.f - snapped_y) != 0) {
                updateNodePositionAndSubsequent(state, node_id, snapped_x, snapped_y)

                // update node (this also triggeres updating edges / annotation positions)
                update_node(state, node_id, svg_element)

                // transform.setTranslate(snapped_x, snapped_y);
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

function render_layout(state, svg_element) {
    // add layer anchors
    let layer4 = document.createElementNS("http://www.w3.org/2000/svg", "g")
    layer4.setAttribute("id", "layer4")
    svg_element.appendChild(layer4)
    let layer3 = document.createElementNS("http://www.w3.org/2000/svg", "g")
    layer3.setAttribute("id", "layer3")
    svg_element.appendChild(layer3)
    let layer2 = document.createElementNS("http://www.w3.org/2000/svg", "g")
    layer2.setAttribute("id", "layer2")
    svg_element.appendChild(layer2)
    let layer1 = document.createElementNS("http://www.w3.org/2000/svg", "g")
    layer1.setAttribute("id", "layer1")
    svg_element.appendChild(layer1)

    // add nodes
    state.nodes.forEach(node => {
        add_node(state, node.id, svg_element)
    });

    // add edges
    state.edges.forEach(edge => {
        add_edge(state, edge.node_1, edge.node_2, svg_element)
    });

    // add annotations
    state.annotations.forEach(annotation => {
        add_annotation(state, annotation.id, svg_element)
    });

    makeNodesMovable(state, svg_element)

    // add context info
}

function convert_json_to_state_representation(json) {
    new_node_id = 0
    new_annotation_id = 0
    new_json = {
        nodes: [],
        edges: [],
        annotations: []
    }

    if("rvs" in json) {
        // is a FactorGraph

        // add rvs
        for (let [_, rv] of Object.entries(json.rvs)) {
            let newNode = {}
            newNode["id"] = new_node_id
            newNode["type"] = "randvar"
            newNode["name"] = rv.name
            newNode["width"] = 110
            newNode["height"] = 60
            new_node_id += 1
            new_json.nodes.push(newNode)
        }

        // add factors
        for (let [_, factor] of Object.entries(json.factors)) {
            let newNode = {}
            newNode["id"] = new_node_id
            newNode["type"] = "factor"
            newNode["name"] = factor.name
            newNode["width"] = 30
            newNode["height"] = 30
            new_node_id += 1
            new_json.nodes.push(newNode)

            // add annotation
            let new_annotation = {}
            new_annotation["id"] = new_annotation_id
            new_annotation["type"] = "latex"
            new_annotation["label"] = factor.name
            new_annotation["anchor"] = "node_" + (new_node_id-1)
            new_annotation["position"] = "auto"
            new_annotation_id += 1
            new_json.annotations.push(new_annotation)
        }

        // add edges
        for (const [key, value] of Object.entries(json.factor_edges)) {
            let node_1 = new_json.nodes.find(s => s.name == key && s.type == "factor")

            for (rv of value) {
                let node_2 = new_json.nodes.find(s => s.name == rv && s.type == "randvar")

                let new_edge = {}
                new_edge["node_1"] = node_1.id
                new_edge["node_2"] = node_2.id
                new_json.edges.push(new_edge)
            }
        }

    }else {
        // is a ParfactorGraph
    }
    console.log(new_json)
    return new_json
}