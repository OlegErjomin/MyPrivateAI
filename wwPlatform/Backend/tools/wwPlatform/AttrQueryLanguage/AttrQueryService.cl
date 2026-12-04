% Copyright PDC

namespace wwPlatform

class attrQueryService
    open core, json

predicates
    init : (wwService Service, boolean GenerateParameterizedSQL).
    getSQLForQuery : (odbcConnection ODBCConnection, integer DataSourceID, jsonObject Query)
        -> tuple{string SQL, attribute::attributetype* ColTypeList, integer* ColSizeList, boolean* IsLongFieldList, boolean Dummy,
                setM{integer} UsedParams}.

% Application Specific Action Button concept - must go into a separate module!
domains
    actionButtonListener =
        function{odbcConnection ODBCConnection, integer UserID, integer DataSourceID, jsonObject Parameters, jsonValue ReturnValue}.

predicates
    addActionButtonListener : (string ProcName, actionButtonListener).

% Application Specific Data Edit Listeners concept - must go into a separate module!
domains
    dataInsertListener =
        function{odbcConnection ODBCConnection, function{jsonValue} DefaultCode, field* NewValues, integer CurrentUser, jsonValue Result}.
    dataUpdateListener =
        function{odbcConnection ODBCConnection, function{jsonValue} DefaultCode, field* OldValues, field* NewValues, integer CurrentUser,
            jsonValue Result}.
    dataDeleteListener =
        function{odbcConnection ODBCConnection, function{jsonValue} DefaultCode, field* OldValues, integer CurrentUser, jsonValue Result}.
%
    dataInsertAfterTransactionListener = predicate{odbcConnection ODBCConnection, field* NewValues, integer CurrentUser}.
    dataUpdateAfterTransactionListener = predicate{odbcConnection ODBCConnection, field* OldValues, field* NewValues, integer CurrentUser}.
    dataDeleteAfterTransactionListener = predicate{odbcConnection ODBCConnection, field* OldValues, integer CurrentUser}.

predicates
    addDataInsertListener : (string TableName, dataInsertListener Listener).
    addDataUpdateListener : (string TableName, dataUpdateListener Listener).
    addDataDeleteListener : (string TableName, dataDeleteListener Listener).
%
    addDataInsertAfterTransactionListener : (string TableName, dataInsertAfterTransactionListener Listener).
    addDataUpdateAfterTransactionListener : (string TableName, dataUpdateAfterTransactionListener Listener).
    addDataDeleteAfterTransactionListener : (string TableName, dataDeleteAfterTransactionListener Listener).
%

domains
    exceptionListener =
        function{odbcConnection ODBCConnection, string Message, mapM{string ConstraintName, string ErrorMessage} ErrorMessageMap, string ErrorMessage}.
    errorMessageMap = mapM{string ConstraintName, string ErrorMessage}.

predicates
    addExceptionListener : (exceptionListener Listener, mapM{string ConstraintName, string ErrorMessage} ErrorMessageMap).
    notifyOnException : (odbcConnection ODBCConnection, string Message) -> string ReturnValue.
    onException : (odbcConnection ODBCConnection, string Message, mapM{string ConstraintName, string ErrorMessage} ErrorMessageMap)
        -> string ErrorMessage.

domains
    logSQLListener = predicate{integer UserID, string SQLStatement, string Parameters}.

predicates
    addLogListener : (logSQLListener Listener).

domains
    field = field(string SQLColName, jsonValue Value).

predicates
    getStringFromFieldList : (string SQLColName, field*) -> string.
    getIntegerFromFieldList : (string SQLColName, field*) -> integer.
    getBooleanFromFieldList : (string SQLColName, field*) -> boolean.
    tryGetFieldFromFieldList : (string SQLColName, field*) -> field determ.
    tryGetStringFromFieldList : (string SQLColName, field*) -> string determ.
    tryGetIntegerFromFieldList : (string SQLColName, field*) -> integer determ.
    tryGetBooleanFromFieldList : (string SQLColName, field*) -> boolean determ.

domains
    csvParams = csv(jsonObject Options, string Delimiter, string TZName).

predicates
    getValueSetCommon : (%
        methodContext Context,
        jsonObject ArgumentMap,
        boolean ReturnKeyValuePairForEditing,
        core::optional{odbcConnection DataSource},
        core::optional{csvParams} Parameters)
        -> jsonValue Result.

predicates
    attrQuery_GetValueSetCommonEx : (odbcConnection ODBCConnection, integer UserID, jsonObject ArgumentMap, boolean ReturnKeyValuePairForEditing,
        core::optional{odbcConnection DataSource}, core::optional{csvParams} Parameters) -> jsonValue Result.

end class attrQueryService
