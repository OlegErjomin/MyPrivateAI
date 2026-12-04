/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iPrivateUnknown_import supports comInterface

predicates
    aDSIInitializeObject : (string LpszUserName, string LpszPassword, integer LnReserved).

predicates
    aDSIReleaseObject : ().

predicates
    iPrivateUnknown_native : () -> iPrivateUnknown_native Native.

end interface iPrivateUnknown_import
