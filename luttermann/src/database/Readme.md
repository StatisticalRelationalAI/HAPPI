# Database 

## database.jl
- modelling of in-memory database
- tables (dataframes) and primary keys are stored according to shema

## dataframes.jl
- additional functions for the dataframe
- cluster the tabular data (without id, interpreted as points) and store cluster assignement per row in a second column 

## learning.jl

## schema.jl
- contains the modelling of a "schema": Entity-Relationship Model
- Base.show for entites, relationships and attributes (customizes how objects are printed)