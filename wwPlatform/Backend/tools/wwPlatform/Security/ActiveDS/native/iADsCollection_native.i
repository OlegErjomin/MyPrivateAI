/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsCollection_native supports iDispatch

constants
    iid : comDomains::nativeIID = core::nativeGuid(0x72B945E0, 0x253B, 0x11CF, 0xA9, 0x88, 0x00, 0xAA, 0x00, 0x6B, 0xC1, 0x49).
    % {72B945E0-253B-11CF-A988-00AA006BC149}

predicates
    predicatenewEnum_get : (iUnknown PpEnumerator [out]) -> core::hResult HResult language stdcall.

predicates
    add : (comDomains::bstr BstrName, comDomains::comVariant VItem [byVal]) -> core::hResult HResult language stdcall.

predicates
    remove : (comDomains::bstr BstrItemToBeRemoved) -> core::hResult HResult language stdcall.

predicates
    getObject : (comDomains::bstr BstrName, comDomains::comVariant PvItem) -> core::hResult HResult language stdcall.

end interface iADsCollection_native
