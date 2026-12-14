/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsContainer_import supports comDispInterface

properties
    count : integer (o).

properties
    predicatenewEnum : iUnknown (o).

properties
    filter : comDomains::variant.

properties
    hints : comDomains::variant.

predicates
    getObject : (string ClassName, string RelativeName) -> iDispatch PpObject.

predicates
    create : (string ClassName, string RelativeName) -> iDispatch PpObject.

predicates
    delete : (string BstrClassName, string BstrRelativeName).

predicates
    copyHere : (string SourceName, string NewName) -> iDispatch PpObject.

predicates
    moveHere : (string SourceName, string NewName) -> iDispatch PpObject.

predicates
    iADsContainer_native : () -> iADsContainer_native Native.

end interface iADsContainer_import
