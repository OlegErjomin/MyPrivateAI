% Copyright PDC

namespace wwPlatform

interface callODBC
    open core, json, aql, dbManagement

predicates
    getResults : (odbcConnection OdbcConnection, string SQL, attribute::attributetype* ColsTypeList, integer* ColSizeList, nullHandling NULLHandling,
        paramValueMap ParamValueMap, paramTypeMap ParamTypeMap, boolean* IsLongFieldList, boolean* ConvertToKeyValuePair, integer SQLTimeOut,
        integer MaxNumberOfRecords, integer UserId, time QueryTime, jsonObject Query, optional{attrQueryService::csvParams} Parameters,
        sqlServerType ServerType, integer QueryID, boolean RaiseException = true)
        -> tuple{jsonValue* ArrayOfArrays, tuple{string ErrorMessage, string ExceptionType, exception::traceId TraceId}}.
    insertSQLStatement : (odbcConnection OdbcConnection, string SQLCommand,
        tuple{string* NewAttributeList, jsonValue* NewValues, attribute::attributetype* NewTypes}).
    insertSQLStatementIdentity : (odbcConnection OdbcConnection, string SQLCommand,
        tuple{string* NewAttributeList, jsonValue* NewValues, attribute::attributetype* NewTypes}, string TableName) -> integer NewIdentityVal.
    updateSQLStatement : (odbcConnection OdbcConnection, string SQLCommand,
        tuple{string* OldAttributeList, jsonValue* OldValues, attribute::attributetype* OldTypes},
        tuple{string* NewAttributeList, jsonValue* NewValues, attribute::attributetype* NewTypes}, dbmanagement::sqlServerType).
    deleteSQLStatement : (odbcConnection OdbcConnection, string SQLCommand,
        tuple{string* NewAttributeList, jsonValue* NewValues, attribute::attributetype* NewTypes}, dbmanagement::sqlServerType ServerType).

end interface callODBC
