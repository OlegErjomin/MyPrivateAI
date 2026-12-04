/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsContainer_native supports iDispatch

constants
    iid : comDomains::nativeIID = core::nativeGuid(0x001677D0, 0xFD16, 0x11CE, 0xAB, 0xC4, 0x02, 0x60, 0x8C, 0x9E, 0x75, 0x53).
    % {001677D0-FD16-11CE-ABC4-02608C9E7553}

predicates
    count_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    predicatenewEnum_get : (iUnknown Retval [out]) -> core::hResult HResult language stdcall.

predicates
    filter_get : (comDomains::comVariant PVar) -> core::hResult HResult language stdcall.

predicates
    filter_put : (comDomains::comVariant PVar [byVal]) -> core::hResult HResult language stdcall.

predicates
    hints_get : (comDomains::comVariant PvFilter) -> core::hResult HResult language stdcall.

predicates
    hints_put : (comDomains::comVariant PvFilter [byVal]) -> core::hResult HResult language stdcall.

predicates
    getObject : (comDomains::bstr ClassName, comDomains::bstr RelativeName, iDispatch PpObject [out]) -> core::hResult HResult language stdcall.

predicates
    create : (comDomains::bstr ClassName, comDomains::bstr RelativeName, iDispatch PpObject [out]) -> core::hResult HResult language stdcall.

predicates
    delete : (comDomains::bstr BstrClassName, comDomains::bstr BstrRelativeName) -> core::hResult HResult language stdcall.

predicates
    copyHere : (comDomains::bstr SourceName, comDomains::bstr NewName, iDispatch PpObject [out]) -> core::hResult HResult language stdcall.

predicates
    moveHere : (comDomains::bstr SourceName, comDomains::bstr NewName, iDispatch PpObject [out]) -> core::hResult HResult language stdcall.

end interface iADsContainer_native
