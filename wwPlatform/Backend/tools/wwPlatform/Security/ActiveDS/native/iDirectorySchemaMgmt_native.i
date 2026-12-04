/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iDirectorySchemaMgmt_native supports iUnknown
    open activeds_types

constants
    iid : comDomains::nativeIID = core::nativeGuid(0x75DB3B9C, 0xA4D8, 0x11D0, 0xA7, 0x9C, 0x00, 0xC0, 0x4F, 0xD8, 0xD5, 0xA8).
    % {75DB3B9C-A4D8-11D0-A79C-00C04FD8D5A8}

predicates
    enumAttributes : (pString PpszAttrNames, unsigned DwNumAttributes, pComAds_attr_def PpAttrDefinition, memory::pUnsigned PdwNumAttributes)
        -> core::hResult HResult language stdcall.

predicates
    createAttributeDefinition : (string PszAttributeName, comAds_attr_def PAttributeDefinition) -> core::hResult HResult language stdcall.

predicates
    writeAttributeDefinition : (string PszAttributeName, comAds_attr_def PAttributeDefinition) -> core::hResult HResult language stdcall.

predicates
    deleteAttributeDefinition : (string PszAttributeName) -> core::hResult HResult language stdcall.

predicates
    enumClasses : (pString PpszClassNames, unsigned DwNumClasses, pComAds_class_def PpClassDefinition, memory::pUnsigned PdwNumClasses)
        -> core::hResult HResult language stdcall.

predicates
    writeClassDefinition : (string PszClassName, comAds_class_def PClassDefinition) -> core::hResult HResult language stdcall.

predicates
    createClassDefinition : (string PszClassName, comAds_class_def PClassDefinition) -> core::hResult HResult language stdcall.

predicates
    deleteClassDefinition : (string PszClassName) -> core::hResult HResult language stdcall.

end interface iDirectorySchemaMgmt_native
