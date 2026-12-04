% Copyright PDC

namespace wwPlatform

class jsonWithAQL
    open core, json

constants
    currentDataVersion : integer = 15.

%=====================================================================================================
% perform Entity and Attribute Renamings
%=====================================================================================================
domains
    errorType = error_InvalidAttrRef; error_NotExistingWS; error_NotExistingTheme; error_UnknownDataSource.
    validationErrorCallBack = (tuple{errorType ErrorType, string ErrorObj}) procedure.

predicates
    validate : (odbcConnection ODBCConnection, jsonValue JSON, validationErrorCallBack ErrorCallBack, string ObjectType, string* NestedWidgets,
        string ObjectName, string WidgetName = "").

predicates
    validate : (odbcConnection ODBCConnection, jsonValue JSON, validationErrorCallBack ErrorCallBack, string ObjectType, string ObjectName).

predicates
    isValidAttributeReference : (entityModel, string*) determ.

%=====================================================================================================
% perform Entity and Attribute Renamings
%=====================================================================================================
domains
    notifyUpdateCallback = () procedure.

predicates
    rename : (odbcConnection, jsonValue JSON, notifyUpdateCallback, tuple{entityModel EMOld, entityModel EMNew}, integer DataSourceId,
        string OldEntityName, string NewEntityName, entityModel::attributeRenameList, string ObjectType).

predicates
    renameToNewDataSource : (odbcConnection, jsonValue JSON, notifyUpdateCallback, tuple{entityModel EMOld, entityModel EMNew}, integer DataSourceId).

predicates
    replaceDataSourceID : (odbcConnection, jsonValue WSObject, integer SrcDS, integer DestDS).

%=====================================================================================================
% Called from DataPermissions
%=====================================================================================================
predicates
    tryRenameAttribute : (entityModel, string OldAttributeReference, string OldEntityName, string NewEntityName, entityModel::attributeRenameList)
        -> string NewAttributeReference determ.

%=====================================================================================================
% Rename entities/attributes in expression syntax tree
%=====================================================================================================
predicates
    renameAttrInSyntaxTree : (jsonObject Object, entityModel, string OldEntityName, string NewEntityName, entityModel::attributeRenameList,
        notifyUpdateCallback).

predicates
    tryRenameAttributeEx : (entityModel, string* OldAttributeReferenceList, string OldEntityName, string NewEntityName,
        entityModel::attributeRenameList) -> string* NewAttributeReference determ.

%=====================================================================================================
% Convert to/from Name/ID during Import and export
%=====================================================================================================
predicates
    convertForExport : (odbcConnection, jsonValue, string ObjectType, integer ObjectDir).
    getChildWorkspaces : (odbcConnection, jsonValue) -> integer* WSIDs.
    getChildWorkspacesAsNames : (odbcConnection, jsonValue, string* ParentWSPath) -> tuple{string WSName, string* Path}*.
    getDataSources : (odbcConnection, jsonValue) -> integer* DSIDs.
    getThemes : (odbcConnection, jsonValue) -> string* ThemeNames.

predicates
    convertForImport : (odbcConnection, jsonValue, string ObjectType, integer ImportDir, string ObjectName,
        setM{tuple{boolean IsError, string Message}} Messages, boolean ReturnError = true, varM_boolean IsError = varM_boolean::new(false)).

%=====================================================================================================
% Register needs for Migrations
%=====================================================================================================
domains
    dataMigrateListner = predicate{odbcConnection, integer UserID, integer NewVersionID}.

predicates
    addDataMigrateListner : (dataMigrateListner).

%=====================================================================================================
% Invoke datamigration after other Initialization has been done
%=====================================================================================================
predicates
    checkDataMigration : (odbcConnection, boolean UpgradeFlagIsSet).

%=====================================================================================================
% Invoke datamigration after Import
%=====================================================================================================
predicates
    checkDataMigrationAfterImport : (odbcConnection, integer Version).

%=====================================================================================================
% Migrate JSON structures to new version
%=====================================================================================================
predicates
    dataMigrate : (odbcConnection, integer NewVersionID, jsonvalue, notifyUpdateCallback, string ObjectType, string ObjectName).

%=====================================================================================================
% Used for experiments
%=====================================================================================================
predicates
    init : ().
    terminate : ().

end class jsonWithAQL
