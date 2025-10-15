# From Data to a lifted graphical representation

1) mimic_generator
- Tabular Data is given 
- An ER-Schema is given for the Tabular data <br />

- Clusters (row Cluster) are computed for each entitiy (table) with DBScan
    - mappings is original values to numerical values (necessary for clustering)
    - new column cluster in each table to assign each entry to cluster <br />

- empty pfg
    - use full joined data
    - Entity -> LogVar
        - unique clusters become the domain of the logvar
    - Attribute -> PRV (with logvar of entity)
    - RelationShip -> PRV (with logvars of all entities) 
        - domain of PRV is [true, false] <br />
    
    - learn what random variables share / have a factor
        - learn_graph_structure: 
            - learn the the dependecies of random variables (BaysianNetwork)
            - (fit DiscreteBayesNet to data "strcutural learning" with GreedyHillClimbingAlgorithm)
        - All RV that have a dependecy: e.g. [A => C, B]
            - add a factor that has A,B,C as random variables <br />

- add/learn potentials
    - use ground(pfg) to get the factor graph
        - (Note: only for no constraints, no counting random variables)
        - PRV -> use domain of logvars to obtain original random variables
        - ParFactor -> Discrete Factors (inkl. copy potentials)
    - potentials for clusters
        - configuration is a value tuple for a factor e.g. (true, false, true)
        - potential: count how often this configuration is in the data ?
            - count all configurations then normalize by number of rows
        - clusters are used to have a sparser representation of the potential table ??
            - e.g. (0.1, 0.2) and (0.11, 0.2) should be counted as one configuration <br />

- create queries
    - marginal queries for all random variables in the fg <br />

- full join on datatable (thats why reduce rows with clusters ??)
    - just as a implementation detail <br />

2) advanced_color_passing!


## MISC
1) Build the graphical structure
2) learn potentials