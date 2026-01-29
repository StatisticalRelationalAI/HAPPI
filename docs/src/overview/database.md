# API Overview
## Schema

| Function | Short description | Return | MISC |
|:---------|:------------------|:-------|:-----|
|**Attribute**||||
|[`Attribute(name)`](@ref Attribute(name::AbstractString))| |[`Attribute`](@ref)||
|[`Attribute(name, range)`](@ref Attribute(name::AbstractString, range::Vector))| |[`Attribute`](@ref)||
|[`name(attribute)`](@ref name(attribute::Attribute))| |`AbstractString`||
|[`range(attribute)`](@ref hACP.range(attribute::Attribute))| |`Vector{Any}`||
|**Relationship**||||
|`Cardinality`| Enum with values `OneToOne`, `OneToMany`, `ManyToOne`, `ManyToMany` | `Cardinality`||
|`Relationship(name, entities, cardinality)`| `entities` is a `Tuple{Entity, Entity}` | [`Relationship`](@ref)||
|[`name(relationship)`](@ref name(relationship::Relationship))| |`AbstractString`||
|[`entities(relationship)`](@ref entities(relationship::Relationship))| |`Tuple{Entity, Entity}`||
|[`cardinality(relationship)`](@ref cardinality(relationship::Relationship))| |`Cardinality`||
|**Entity**||||
|[`Entity(name)`](@ref Entity(name::AbstractString))| |[`Entity`](@ref)||
|[`add_attribute!(entity, attribute)`](@ref add_attribute!(entity::Entity, attribute::Attribute))| |[`Entity`](@ref)||
|[`name(entity)`](@ref name(entity::Entity))| |`AbstractString`||
|[`attributes(entity)`](@ref attributes(entity::Entity))| |`Base.ValueIterator`||
|**Schema**||||
|`Schema()`| empty Schema with no entities and relationships | [`Schema`](@ref)||
|[`add_entity!(schema, entity)`](@ref add_entity!(schema::Schema, entity::Entity))| |[`Schema`](@ref)||
|[`get_entity(schema, name)`](@ref get_entity(schema::Schema, name::AbstractString))| |[`Entity`](@ref)||
|[`has_entity(schema, name)`](@ref has_entity(schema::Schema, name::AbstractString))| |`bool`||
|[`entities(schema)`](@ref entities(schema::Schema))| |`Base.ValueIterator`||
|[`add_relationship!(schema, relation)`](@ref add_relationship!(schema::Schema, relation::Relationship))| |[`Schema`](@ref)||
|[`get_relationship!(schema, name)`](@ref get_relationship(schema::Schema, name::AbstractString))| |[`Relationship`](@ref)||
|[`has_relationship!(schema, name)`](@ref has_relationship(schema::Schema, name::AbstractString))| |`bool`||
|[`relationships(schema)`](@ref relationships(schema::Schema))| |`Base.ValueIterator`||

## Database
| Function | Short description | Return | MISC |
|:---------|:------------------|:-------|:-----|
|[`DataBase(schema)`](@ref DataBase(schema::Schema))| Create empty database based on the given `schema`|[`DataBase`](@ref)||
|[`schema(db)`](@ref schema(db::DataBase))| get `schema` of database |[`Schema`](@ref)||
|[`tables(db)`](@ref tables(db::DataBase))| iterate tables (`DataFrame`) |`Base.ValueIterator`||
|[`table_names(db)`](@ref table_names(db::DataBase))| |`Base.KeySet`||
|[`add_table!(db, name, df)`](@ref add_table!(db::DataBase, name::AbstractString, df::DataFrame))| Add a table (`DataFrame` df) given a `name` to the database `db` |[`DataBase`](@ref)||
|[`get_table(db, table)`](@ref get_table(db::DataBase, table::AbstractString))| Get a table by its name (`table` which is an `AbstractString`) from a database `db` |`DataFrame`||
|[`has_table(db, table)`](@ref has_table(db::DataBase, table::AbstractString))| Checks if a table exists with name (`table` which is an `AbstractString`) |`bool`||
|[`get_ids(db, table)`](@ref get_ids(db::DataBase, table::AbstractString))| `table` is an `AbstractString` |`Vector{Symbol}`||
|[`set_ids!(db, table, ids)`](@ref set_ids!(db::DataBase, table::AbstractString, ids::Vector{Symbol}))| `table` is an `AbstractString`, `ids` is a `Vector{Symbol}` |`Nothing`||