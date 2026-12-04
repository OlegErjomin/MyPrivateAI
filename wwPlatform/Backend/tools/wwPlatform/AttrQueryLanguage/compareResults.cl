% Copyright PDC

namespace wwPlatform

class compareResults
    open core

predicates
    sqlTestExportTestCases : (odbcConnection OdbcConnection, integer* DataSourceIDList) -> json::jsonValue ExportJSON.
    sqlTestImportTestCases : (odbcConnection OdbcConnection, json::jsonValue ImportAsJSON, boolean Override)
        -> setM{tuple{boolean IsError, string Message}} Result.
    sqlTestRun : (string ConnectionString, integer TestNum, boolean SaveToFiles).
    sqlTestUpdate : (string ConnectionString, integer TestNum).
    sqlTestCompareResults : (string ConnectionString, integer TestNum, boolean SaveToFiles).

end class compareResults
