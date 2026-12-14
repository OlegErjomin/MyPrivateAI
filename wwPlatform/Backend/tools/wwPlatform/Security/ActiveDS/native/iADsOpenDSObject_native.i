/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsOpenDSObject_native supports iDispatch

constants
    iid : comDomains::nativeIID = core::nativeGuid(0xDDF2891E, 0x0F9C, 0x11D0, 0x8A, 0xD4, 0x00, 0xC0, 0x4F, 0xD8, 0xD5, 0x03).
    % {DDF2891E-0F9C-11D0-8AD4-00C04FD8D503}

predicates
    openDSObject : (comDomains::bstr LpszDNName, comDomains::bstr LpszUserName, comDomains::bstr LpszPassword, integer LnReserved,
        iDispatch PpOleDsObj [out]) -> core::hResult HResult language stdcall.

end interface iADsOpenDSObject_native
