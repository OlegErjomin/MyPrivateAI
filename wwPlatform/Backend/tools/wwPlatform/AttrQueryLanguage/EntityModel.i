% Copyright PDC

namespace wwPlatform

interface entityModel
    open core, entity, attribute, json

properties
    datasourceID : integer.

domains
    entityMap = mapM{string EntityName, entity EntityObject}.

domains
    entityNamesMap = mapM{string LowerCaseEntityName, string EntityName}.

% Predicates used by GenSQL, Operations on an entity model
predicates
    getEntity : (string EntityName) -> entity.
    tryGetEntity : (string EntityName) -> entity determ.
    tryGetEntityByLowerCase : (string EntityName) -> entity determ.
    getAttribute : (string EntityName, string AttributeName) -> attribute.
    tryGetAttribute : (string EntityName, string AttributeName) -> attribute determ.
    tryGetEntityFromReference : (string* EntityReference) -> entity determ.
    getSQLTableName : (string EntityName) -> string SQLTableName.
    getSQLColName : (string EntityName, string AttributeName) -> string SQLColName.
    getAttribType : (odbcConnection ODBCConnection, string EntityName, string AttributeName) -> tuple{attributetype, integer Size}.
    getExpression : (string EntityName, string AttributeName) -> string Expression.
    tryGetKeyAttribute : (string EntityName) -> tuple{string KeyAttribute, string KeySQLCol} determ.
    getKeyAttribute : (string EntityName) -> tuple{string KeyAttribute, string KeySQLCol}.
    hasIdentityCol : (string EntityName) determ.
    tryGetDefaultAttribute : (string EntityName) -> string DefaultAttribute determ.
    getDefaultAttribute : (string EntityName) -> string DefaultAttribute.
    isEntityRef : (string EntityName, string AttributeName) determ.
    isSimpleAttributeRef : (string EntityName, string AttributeName) determ.
    hasAttribute : (string EntityName, string AttributeName) determ.
    tryGetReferEntity : (string EntityName, string AttributeName) -> tuple{string DestEntity, join* JoinList} determ.
    getPeriodAttributes_nd : (string EntityName, string AttributeName [out], periodAttributeType [out]) nondeterm.
    getPeriodAttributes_nd : (string EntityName, string AttributeName [out], periodAttributeType [in]) nondeterm.
    isEntity : (string Attribute) determ.
    get_ReferEntities_nd : (string FromEntity, attributetype Type [out], string AttributeName [out], string ReferEntity [out]) nondeterm.
    getSQLColForSortOnValues : (string EntityName) -> string SQLColForSortOnValues.
    isFunction : (string EntityName) determ.
    isVirtual : (string EntityName) determ.
    getAttrRefFromExpr : (jsonObject Expr) -> string** AttrRefList.

%Utility predicates
predicates
    getTypeAsString : (attributetype) -> string.
    getEntityModelAsJSON : (boolean SkipEnumerateDays = false) -> jsonObject.
    getEntityList : (odbcConnection ODBCConnection)
        -> tuple{string Entity, string Description, string Label, string SQLTable, integer NoOfRows, integer EntityType}*.
    getAttrTypeFromSQL : (string SQLType, dbmanagement::sqlServerType, boolean BigIntAsInt = true) -> attributetype AttrType.
    getAQLTypeFromSQL : (string SQLType, dbmanagement::sqlServerType, boolean BigIntAsInt = true) -> string AQLType.

predicates
    getEntityModelForFrontend : () -> jsonObject.

domains
    entityDefForGUI =
        entityDefForGUI(
            string EntityName,
            string Description,
            string SQLTable,
            string DefaultAttrib,
            string IdCol,
            string Label,
            attrDefForGUI* Attributedefs,
            string SQLColForSortOnValues,
            integer EntityType,
            boolean IsFunc,
            boolean IsScalarFunc,
            boolean IsVirtual,
            boolean IsEditableVirtualEntity,
            boolean AllowToAnalyzeView).
    attrDefForGUI =
        attrDefForGUI(
            string AttribName,
            string Description,
            string Label,
            string AQLType,
            suggestionsForGUI,
            string ReferEntity,
            join*,
            string SQLCol,
            string Expression,
            string SQLType,
            integer SQLLength,
            boolean Nullable,
            boolean Include,
            string PeriodType,
            boolean IsInput,
            integer Order).
    suggestionsForGUI = suggestionsForGUI(string SuggestAttribName, string SuggestAQLType, string SuggestReferEntity, string* SuggestAQLTypeList).
    entityDefFromGUI =
        entityDefFromGUI(
            string EntityName,
            string Description,
            string SQLTable,
            string DefaultAttrib,
            string IdCol,
            string Label,
            boolean IsFunc,
            boolean IsScalarFunc,
            boolean IsVirtual,
            boolean IsEditableVirtualEntity,
            attrDefFromGUI* Attributedefs,
            string Description2,
            string SQLColForSortOnValues,
            boolean AllowToAnalyzeView).
    attrDefFromGUI =
        attrDefFromGUI(
            string AttribName,
            string AQLType,
            string ReferEntity,
            join*,
            string SQLCol,
            string Expression,
            string Description,
            string Label,
            string PeriodType,
            boolean IsInput,
            boolean IsNullable,
            integer Order).

predicates
    getEntityForFrontEndEditing : (odbcConnection, string EntityName) -> jsonObject.
    getDefaultsForNewEntityForEditor : (odbcConnection, string SQLTableOrFunc) -> jsonObject.

predicates
    createNewEntity : (odbcConnection ODBCConnection, integer DataSourceId, jsonObject, integer User) -> string ValidationResults.
    updateEntity : (odbcConnection ODBCConnection, integer DataSourceId, jsonObject, integer User) -> string ValidationResults.
    deleteEntity : (odbcConnection ODBCConnection, string Entity, integer User) -> string ValidationResults.
    deleteMultipleEntities : (odbcConnection ODBCConnection, string* EntityList, integer User) -> string ValidationResults.
    addMultiTables : (odbcConnection ODBCConnection, integer DataSourceId, odbcConnection DataSourceConnection, string* TableList, integer User)
        -> string ValidationResults.

predicates
    updateWrongPathsFromGUI : (odbcConnection OdbcConnection, string* NotAllowedPaths, integer User).
    updateCorrectPathsFromGUI : (odbcConnection OdbcConnection, string* CorrectPaths, integer User).
    getPaths : () -> tuple{string* NotAllowedPaths, string* CorrectPaths}.

domains
    attributeRenameList = tuple{string Old, string New}*.

predicates
    validate : (odbcConnection ODBCConnection) -> string ValidateResult.
    analyze : (odbcConnection ODBCConnection) -> boolean SaveNeeded.
    clearAnalysisInformation : ().
    prepareForGenSQL : ().

domains
    predefinedEntityCallBack = (odbcConnection, aql::aqlQuery, aql::paramValueMap) -> tuple{jsonValue* ListOfValues, attributetype* ValueTypes} multi.

predicates
    addPredefinedEntity : (string EntityName, string KeyAttribute, string DefaultAttribute, string EntityLabel,
        mapM{string AttributeName, attribute Atrtibute} Attributes, string Description, string AttribForSortOnValues, boolean IsFunc,
        boolean IsEditableVirtualEntity, predefinedEntityCallBack CallBack).

domains
    reachableEntities =
        mapM{string EntityName,
            tuple{boolean ReferentialIntegrity, boolean TargetRowDoesAlwaysExists, real EstimatedNoOfRowsForLink, integer PathLength, ref*}}.
    ref =
        ref(
            string EntityName,
            string AttributeName,
            entity ReferEntity,
            boolean ReferentialIntegrity,
            boolean TargetRowDoesAlwaysExists,
            real EstimatedNoOfRowsForLink).

predicates
    tryFindCommonRoot : (string* EntityRef) -> string CommonRoot determ.
    findCommonRoot : (string* EntityRef) -> string CommonRoot.

predicates
    tryMakeFullPathToRoot : (string CommonRoot, string* AttrRef) -> string* AttrRefFull determ.
    makeFullPathToRoot : (string CommonRoot, string* AttrRef) -> string* AttrRefFull.

predicates
    getfacts : () -> tuple{integer DataSourceId, entityMap, mapM{string OriginEntity, reachableEntities ReachableEntities}}.
    getEntityNamesMap : () -> entityNamesMap EntityNamesMap.

predicates
    clearLocalDBMetainfoCache : ().

predicates
    getColsInSQLObject : (odbcConnection, string SQLTable) -> dbMetaInfo::tableColsInfo*.

%=====================================================================================================
% Small utility predicates for handling of Attribute Refferences Paths
%=====================================================================================================
predicates
    tryGetReferredEntityNameFromEntityPath : (string* EntityRef) -> string EntityName determ.

predicates
    getReferredEntityNameFromEntityPath : (string* EntityRef) -> string EntityName.

predicates
    tryGetAttributeFromPath : (string* AttributeRef) -> attribute determ.

predicates
    getAttributeFromPath : (string* AttributeRef) -> attribute.

predicates
    saveEntityModel : (odbcConnection, integer User).

end interface entityModel
