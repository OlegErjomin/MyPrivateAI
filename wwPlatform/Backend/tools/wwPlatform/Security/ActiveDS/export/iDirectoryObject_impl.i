/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iDirectoryObject_impl
    open activeds_types

predicates
    iDirectoryObject_getObjectInformation : (structads_object_info PpObjInfo [out]).

predicates
    iDirectoryObject_getObjectAttributes : (
        pString PAttributeNames,
        unsigned DwNumberAttributes,
        structads_attr_info PpAttributeEntries [out],
        unsigned PdwNumAttributesReturned [out]).

predicates
    iDirectoryObject_setObjectAttributes : (
        structads_attr_info PAttributeEntries,
        unsigned DwNumAttributes,
        unsigned PdwNumAttributesModified [out]).

predicates
    iDirectoryObject_createDSObject : (
        string PszRDNName,
        structads_attr_info PAttributeEntries,
        unsigned DwNumAttributes,
        iDispatch PpObject [out]).

predicates
    iDirectoryObject_deleteDSObject : (string PszRDNName).

end interface iDirectoryObject_impl
