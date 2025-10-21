# From Data to a lifted graphical representation
- Database ```db``` with the tabular data and a corresponding ER-Schema is given
- this funcionality is implemented in the function ```learn_pfg(db, eps)```:

1) ```construct_fg!(db, eps)```
    1) ```compute_clusters!(db, eps)```
        - a configuration is a set of values for a random variable
            - reminder: rvs are the attributes of entities / relationships
            - a row in a dataframe is a configuration for the columns (rvs)
        - the configurations are clustered with DBScan to reduce the amount of configurations
        - first the tables are converted to numerical values (to work with DBScan)
            - categorical (discrete) data to index and numeric stays the same
            - the mapping gives the original values to the indices
        - for each table a new column cluster is added where the assigned cluster is entered
    2) get a fully joined dataframe ```fj = full_join(db)`
        - is needed for learning the dependencies of RVs (fitting a BaysianNetwork)
        - is needed for Calculating the Empirical Frequency for configurations
        - (thats why reduce rows with clusters ??)
    3) create an empty pfg ```empty_pfg(db, fj)```
        1) create the prvs
            - Entity -> LogVar
                - unique clusters become the domain of the logvar
            - Attribute -> PRV (with logvar of entity)
            - RelationShip -> PRV (with logvars of all entities) 
                - domain of PRV is [true, false] 
        2) create the factors (learn what RVS share a factor)
            - get dependencies of RVS
                - fit DiscreteBayesNet to data "strcutural learning" with GreedyHillClimbingAlgorithm
            - for each dependecy: e.g. [A => C, B] add a factor that has A,B,C as RVS
    4) ```add_potentials(pfg, db, mappings, fj)```((Use Empirical Frequency, Alternative would be Maximum Likelihood Estimation (MLE)))
        - use ground(pfg) to get the factor graph
            - (Note: only for no constraints, no counting random variables)
            - PRV -> use domain of logvars to obtain original random variables
            - ParFactor -> Discrete Factors (inkl. copy potentials)
        - potentials for clusters
            - configuration is a value tuple for a factor e.g. (true, false, true)
            - potential: count how often this configuration is in the data ?
                - count all configurations then normalize by number of rows
            - clusters are used to have a sparser representation of the potential table ??
                - e.g. (0.1, 0.2) and (0.11, 0.2) should be counted as one configuration 
2) ```advanced_color_passing!``` to obtain groups
    1) ```initcolors_ccp!``` 
        - init random variable colors: same color for nodes with same range and same evidence (if existing)
        - init factors: same color for same potentials 
    2) do color passing like stated in the algorithm
        - ```factors_are_eps_equivalent``
            1) check if ranges of rvs are compatible
            2) check if histograms are eps-equivalent
            3) check if a permutation of arguments exists such that the potentials of `f1` and `f2` are equal within a tolerance `epsilon`
        - cache computed histograms (of CRV) and commutative arguments in a factor
3) groups_to_pfg! to obtain pfg from groups
    - ll. 16-19 of Algorithm 1 eps-Advanced-Color Algorithm (Luttermann et. al) (setting the mean potential is done there)