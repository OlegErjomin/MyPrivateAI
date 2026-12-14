% Copyright PDC

namespace wwPlatform

class dbUtils
    open core

predicates
    transaction : (odbcConnection Con, runnable Action).
    transaction_Serializable : (odbcConnection Con, runnable Action).
    transactionDeterm : (odbcConnection Con, predicate_dt Action) determ.
    transactionFunc : (odbcConnection Con, function{A}) -> A.
    checkOneRowModified : (odbcStatement Stmt).
    checkOneRowModified_Command : (odbcConnection ODBCConnection, dbmanagement::sqlServerType SQLServerType).
    getIdentityValue : (odbcConnection ODBCConnection, string TableName) -> integer NewIdentityVal.
    getCurrentIdentityValue : (odbcConnection ODBCConnection, string TableName) -> integer IdentityVal.
    getColumnValue_integer_optional : (odbcStatement, odbc_native::fieldIndex FieldIndex) -> optional{integer}.
    getColumnValue_string_optional : (odbcStatement, odbc_native::fieldIndex FieldIndex) -> optional{string}.
    getColumnValue_gmtTimeValue_optional : (odbcStatement, odbc_native::fieldIndex FieldIndex) -> optional{gmtTimeValue}.
    getColumnValue_localTimeValue_optional : (odbcStatement, odbc_native::fieldIndex FieldIndex) -> optional{localTimeValue}.
    getColumnValue_time_optional : (odbcStatement, odbc_native::fieldIndex FieldIndex) -> optional{time}.
    getmaxID : (odbcConnection, string TableName, string KeyCol) -> integer MaxID.

end class dbUtils
