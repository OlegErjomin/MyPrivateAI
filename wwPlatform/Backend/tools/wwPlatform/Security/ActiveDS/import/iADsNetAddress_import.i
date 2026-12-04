/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsNetAddress_import supports comDispInterface

properties
    addressType : integer.

properties
    address : comDomains::variant.

predicates
    iADsNetAddress_native : () -> iADsNetAddress_native Native.

end interface iADsNetAddress_import
