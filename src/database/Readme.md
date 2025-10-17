# Database 

## database.jl
- modelling of in-memory database
- tables (dataframes) and primary keys are stored according to shema

## dataframes.jl
- functions related to the clustering of rows and turning the rows into numerical data

## learning.jl
- learn a pfg from a database given a schema
- compute clusters for all enteties in database add them as a column in the database (return is just a mapping of values to float values that are required for DBSCan)

- empty_pfg: learn baysian network strcture from database, convert with dataframe to empty (potentials) parfactor graph
- add_potentials: add potentials to PFG, return the corresponding fg
- learn_pfg!: directly performs all steps to obtain a learned pfg

## schema.jl
- contains the modelling of a "schema": Entity-Relationship Model
- Base.show for entites, relationships and attributes (customizes how objects are printed)