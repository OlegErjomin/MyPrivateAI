/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsWinNTSystemInfo_import : iADsWinNTSystemInfo_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsWinNTSystemInfo_native Interface).

predicates
    newOrNull : (iADsWinNTSystemInfo_native Interface) -> iADsWinNTSystemInfo_import Value.

constructors
    new : (iADsWinNTSystemInfo_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsWinNTSystemInfo_native Interface, comMemory::memoryFlag Release) -> iADsWinNTSystemInfo_import Value.

end class iADsWinNTSystemInfo_import
