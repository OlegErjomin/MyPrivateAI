% Copyright PDC

interface callPredefined
    open core, genSQL, json

predicates
    getResults : (odbcConnection OdbcConnection, entityModel EntityModel, entity Entity, attributeReferenceParsed* AtrinbuteReferences,
        filterParsed Filter, groupSpecParsed* Groupings, integer Limit) -> tuple{jsonValue* ArrayOfArrays, entityModel::attributetype* TypeList}.

end interface callPredefined
