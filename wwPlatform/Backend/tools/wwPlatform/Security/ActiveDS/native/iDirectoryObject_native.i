/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iDirectoryObject_native supports iUnknown
    open activeds_types

constants
    iid : comDomains::nativeIID = core::nativeGuid(0xE798DE2C, 0x22E4, 0x11D0, 0x84, 0xFE, 0x00, 0xC0, 0x4F, 0xD8, 0xD5, 0x03).
    % {E798DE2C-22E4-11D0-84FE-00C04FD8D503}

predicates
    getObjectInformation : (comAds_object_info PpObjInfo [out]) -> core::hResult HResult language stdcall.

predicates
    getObjectAttributes : (pString PAttributeNames, unsigned DwNumberAttributes, comAds_attr_info PpAttributeEntries [out],
        unsigned PdwNumAttributesReturned [out]) -> core::hResult HResult language stdcall.

predicates
    setObjectAttributes : (comAds_attr_info PAttributeEntries, unsigned DwNumAttributes, unsigned PdwNumAttributesModified [out])
        -> core::hResult HResult language stdcall.

predicates
    createDSObject : (string PszRDNName, comAds_attr_info PAttributeEntries, unsigned DwNumAttributes, iDispatch PpObject [out])
        -> core::hResult HResult language stdcall.

predicates
    deleteDSObject : (string PszRDNName) -> core::hResult HResult language stdcall.

end interface iDirectoryObject_native
