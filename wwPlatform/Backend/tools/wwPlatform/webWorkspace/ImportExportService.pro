% Copyright PDC

namespace wwPlatform

implement importExportService
    open wwPlatform, core, importExport, attrQueryService

%=====================================================================================================
% Object Initialization
%=====================================================================================================
constants
    exportTableName = "wwexport".
    exportName = "name".

clauses
    init(_Service, _UserStore) :-
        addDataUpdateListener(exportTableName, { (_, DefaultCode, _, NewValues, _) = validateExportName(DefaultCode, exportName, NewValues) }).

end implement importExportService
