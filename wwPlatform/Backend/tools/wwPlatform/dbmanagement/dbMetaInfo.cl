% Copyright PDC

namespace wwPlatform

class dbMetaInfo
    open core

domains
    sqlObjectType = table; view; function; scalar_function.
    %
    sqlObjectInfoMap = mapM{string LoweredTableObjectName, tuple{sqlObjectType, boolean, string TableObjectName, tableCOlsInfo*}}.
    %
    tableColsInfo = tuple{string ColName, string Type, boolean IsIdentity, boolean IsInput, integer Length, boolean Nullable, integer Order}.
    %
    % -----
    %
    foreignKey = tuple{string LoweredTableName, string LoweredFromCol, string LoweredToTable}.

predicates
    getSQLObjectList : (odbcConnection ODBCConnection) -> tuple{string SQLObject, sqlObjectType}*.
    %
    getSQLObjectInfo : (odbcConnection ODBCConnection, string* Tables) -> sqlObjectInfoMap.
    %
    getPrimaryKeys : (odbcConnection ODBCConnection, string* Tables) -> map{string LoweredTableName, string* LoweredColNames} Result.
    getForeignKeys : (odbcConnection ODBCConnection, string* Tables) -> foreignKey*.
    %
    isSystemVersionedTable : (odbcConnection ODBCConnection, string Table) -> boolean IsSystemVersioned.
    tryGetHistoryTable : (odbcConnection ODBCConnection, string Table) -> string HistoryTable determ.
    getNormalizedTableList : (odbcConnection ODBCConnection, string* TableList) -> string* NormalizedTableList.
    isHistoryTable : (odbcConnection ODBCConnection, string Table) determ.
    %
    tryGetFuncType : (odbcConnection ODBCConnection, string Name) -> string FuncRetType determ.

end class dbMetaInfo
