/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsOctetList_import supports comDispInterface

properties
    octetList : comDomains::variant.

predicates
    iADsOctetList_native : () -> iADsOctetList_native Native.

end interface iADsOctetList_import
