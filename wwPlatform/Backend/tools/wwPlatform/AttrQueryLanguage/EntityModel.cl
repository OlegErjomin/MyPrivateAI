% Copyright PDC

namespace wwPlatform

class entityModel : entityModel
    open core

constructors
    newByString : (integer DataSourceId, string ModelAsString).
    newByJSON : (integer DataSourceId, jsonObject ModelAsJSON).

domains
    appSpecificAddPredefinedEntity =
        function_dt{
            tuple{string EntityName, string EntityKeyAttr, string EntityDefaultAttr, mapM{string AttributeName, attribute Atrtibute} Attributes,
                    string EntityDescription, boolean IsEditableVirtualEntity, predefinedEntityCallBack CallBack}}.

predicates
    addPredefinedEntityEx : (entityMap, string EntityName, string EntityKeyAttrName, string InternalEntityName, string DefaultAttribute,
        string EntityLabel, mapM{string AttributeName, attribute Atrtibute} Attributes, string Description, string AttribForSortOnValues,
        boolean IsFunc, boolean IsEditableVirtualEntity, predefinedEntityCallBack CallBack).

predicates
    init : (odbcConnection ODBCConnection, appSpecificAddPredefinedEntity*).

predicates
    diff : (string ConnectionString, string EMFileBase, string DataSourceNameOrEMFileNew, boolean UseDataSourceName).
    addDiff : (string ConnectionString, string EMFileBase, string DataSourceName, boolean Override).

end class entityModel
