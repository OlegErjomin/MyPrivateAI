/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsBackLink_import supports comDispInterface

properties
    remoteID : integer.

properties
    objectName : string.

predicates
    iADsBackLink_native : () -> iADsBackLink_native Native.

end interface iADsBackLink_import
