/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsOpenDSObject_import supports comDispInterface

predicates
    openDSObject : (string LpszDNName, string LpszUserName, string LpszPassword, integer LnReserved) -> iDispatch PpOleDsObj.

predicates
    iADsOpenDSObject_native : () -> iADsOpenDSObject_native Native.

end interface iADsOpenDSObject_import
