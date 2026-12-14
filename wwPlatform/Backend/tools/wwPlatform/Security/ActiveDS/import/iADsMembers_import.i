/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsMembers_import supports comDispInterface

properties
    count : integer (o).

properties
    predicatenewEnum : iUnknown (o).

properties
    filter : comDomains::variant.

predicates
    iADsMembers_native : () -> iADsMembers_native Native.

end interface iADsMembers_import
