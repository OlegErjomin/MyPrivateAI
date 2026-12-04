/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iDirectoryObject_import supports comInterface
    open activeds_types

predicates
    getObjectInformation : (structads_object_info PpObjInfo [out]).

predicates
    getObjectAttributes : (pString PAttributeNames, unsigned DwNumberAttributes, structads_attr_info PpAttributeEntries [out],
        unsigned PdwNumAttributesReturned [out]).

predicates
    setObjectAttributes : (structads_attr_info PAttributeEntries, unsigned DwNumAttributes, unsigned PdwNumAttributesModified [out]).

predicates
    createDSObject : (string PszRDNName, structads_attr_info PAttributeEntries, unsigned DwNumAttributes, iDispatch PpObject [out]).

predicates
    deleteDSObject : (string PszRDNName).

predicates
    iDirectoryObject_native : () -> iDirectoryObject_native Native.

end interface iDirectoryObject_import
