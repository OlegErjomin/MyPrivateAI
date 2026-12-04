% Copyright PDC

namespace wwPlatform

class dbimport
    open core

predicates
    importFileDuringStartup : (odbcConnection, userStore UserStore, string UserName, string FileName, string WSImportPath, string WTImportPath,
        string ResourceImportPath, boolean Override, predicate{exception::traceId TraceId} ExceptionHandler).

end class dbimport
