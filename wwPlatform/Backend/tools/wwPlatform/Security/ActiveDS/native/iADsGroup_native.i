/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsGroup_native supports iADs_native

constants
    iid : comDomains::nativeIID = core::nativeGuid(0x27636B00, 0x410F, 0x11CF, 0xB1, 0xFF, 0x02, 0x60, 0x8C, 0x9E, 0x75, 0x53).
    % {27636B00-410F-11CF-B1FF-02608C9E7553}

predicates
    description_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    description_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    members : (iADsMembers_native PpMembers [out]) -> core::hResult HResult language stdcall.

predicates
    isMember : (comDomains::bstr BstrMember, comDomains::comBoolean BMember [out]) -> core::hResult HResult language stdcall.

predicates
    add : (comDomains::bstr BstrNewItem) -> core::hResult HResult language stdcall.

predicates
    remove : (comDomains::bstr BstrItemToBeRemoved) -> core::hResult HResult language stdcall.

end interface iADsGroup_native
