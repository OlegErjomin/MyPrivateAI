/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsCaseIgnoreList_import supports comDispInterface

properties
    caseIgnoreList : comDomains::variant.

predicates
    iADsCaseIgnoreList_native : () -> iADsCaseIgnoreList_native Native.

end interface iADsCaseIgnoreList_import
