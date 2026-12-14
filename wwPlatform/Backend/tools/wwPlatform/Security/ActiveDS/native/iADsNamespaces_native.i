/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsNamespaces_native supports iADs_native

constants
    iid : comDomains::nativeIID = core::nativeGuid(0x28B96BA0, 0xB330, 0x11CF, 0xA9, 0xAD, 0x00, 0xAA, 0x00, 0x6B, 0xC1, 0x49).
    % {28B96BA0-B330-11CF-A9AD-00AA006BC149}

predicates
    defaultContainer_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    defaultContainer_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

end interface iADsNamespaces_native
