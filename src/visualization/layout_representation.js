/*
    Example of the layout information
*/

example_json = {
    nodes: [
        {
            id: 0,
            type: "randvar", // factor, parfactor, randvar, par_randvar
            name: "SalA",
            width: 110,
            height: 60
        },
        {
            id: 1,
            type: "randvar",
            name: "SalB",
            width: 110,
            height: 60
        },
        {
            id: 2,
            type: "randvar",
            name: "SalC",
            width: 110,
            height: 60
        },
        {
            id: 3,
            type: "factor",
            name: "phi_1",
            width: 30,
            height: 40
        },
        {
            id: 4,
            type: "factor",
            name: "phi_2",
            width: 30,
            height: 40
        },
    ],
    edges: [
        {
            node_1: 0,
            node_2: 3,
        },
        {
            node_1: 1,
            node_2: 3,
        },
        {
            node_1: 1,
            node_2: 4,
        },
        {
            node_1: 2,
            node_2: 4,
        },
    ],
    annotations: [
        {
            id: 0,
            type: "latex", // text, latex,
            label: "\phi_1",
            anchor: "node_3", // node_1, edge_0_1
            position: "auto", // auto, top, bottom, left, right
        },
        {
            id: 1,
            type: "latex",
            label: "\phi_2",
            anchor: "node_4",
            position: "auto",
        }
    ],
}

//#region render graph
function add_node(svg_node, node_information){
    // factor, parfactor, randvar, par_randvar
    switch (node_information.type) {
        case "factor":
            console.log("Oranges are $0.59 a pound.");
            break;
        case "Mangoes":
        case "Papayas":
            console.log("Mangoes and papayas are $2.79 a pound.");
            // Expected output: "Mangoes and papayas are $2.79 a pound."
            break;
        default:
            console.log(`Sorry, we are out of ${expr}.`);
}
}
function remove_node(svg_node, node_information){

}
function update_node(svg_node, node_information){

}
function update_node_position(svg_node, node_information, new_position) {
    // update node position
    // update edge position
    // update annotatation position
}
function add_edge(svg_node, node_information){

}
function remove_edge(svg_node, node_information){

}
//#endregion


function calculate_positions(width, height,)