% Copyright PDC

namespace wwPlatform

class importExport
    open core, json, attrQueryService

%=====================================================================================================
% Register needs for Migrations
%=====================================================================================================
domains
    dataImportListner = predicate{odbcConnection}.

constants
    section_versionInfo = "versioninfo".
    section_themes = "themes".
    section_entityModels = "entityModels".
    section_SQLTests = "SQLTests".
    section_widgetTemplates = "widgetTemplates".
    section_workspaces = "workspaces".
    section_dataPermissions = "dataPermissions".
    section_appSettings = "appSettings".
    section_groupSettings = "groupObjects".
    section_folderPermissions = "folderPermissions".
    section_appPermissions = "appPermissions".
    folder_resources = "Resources\\".
    section_resources = "resources".

constants
    maxEntries = 5000.
    maxEntrySize = 52428800. % 50 MB — one entry / one resource
    maxTotalUncompressed = 104857600. % 100 MB, tune to taste

predicates
    addDataImportListner : (dataImportListner).

predicates
    collectObjects : (odbcConnection ODBCConnection, integer UserID, jsonObject Object, integer HomeDir,
        predicate{odbcConnection ODBCConnection, integer User, integer HomeDir, integer* DirIDList, integer* ObjectIDs,
                setM{tuple{integer OdjID, string Name, string* DirPath, string Data, string GUID}}}
            ExportFunc,
        string KeyName, jsonObject ResultObj).
    collectNames : (jsonValue* ObjArray, string KeyName, string Name, jsonObject ResultObject).
    collectNamesAndDirPath : (jsonValue* ObjArray, string KeyName, jsonObject ResultObject).
    collectUserGroups : (jsonValue* ObjArray, jsonObject ResultObject).
    importFromFile : (odbcConnection ODBCConnection, integer User, jsonObject ImportContent,
        tuple{integer WTImportDir, integer WSImportDir, integer ResImportDir}, tuple{boolean WSDropPath, boolean WTDropPath, boolean ResDropPath},
        boolean Override, integer Version, boolean ImportAll, string PathName, jsonObject WhatToImport, boolean UseImportWSGUID = false)
        -> tuple{boolean Success, string* Results}.
    exportToFile : (string DBConnectionString, string ExportConfigName).
    exportNames : (string DBConnectionString).
    getExportedContent : (odbcConnection ODBCConnection, integer CurrentUser, jsonObject ArgMap, string ExportConfigName, boolean CreateZIP = true)
        -> string ResultStr.
    validateExportName : (function{jsonValue} DefaultCode, string ColName, field* NewFieldList) -> jsonValue Result.
    getDataVersion : (string FileName) -> integer DataVersion.

predicates
    exportMapper : requestHandler_stream::exportMapper.
    importMapper : requestHandler_stream::importMapper.
    setBaseUrl : (string).

predicates
    uploadPostProcessor : requestHandler_stream::postProcessor.

end class importExport
