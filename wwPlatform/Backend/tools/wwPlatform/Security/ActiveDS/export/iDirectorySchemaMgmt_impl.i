/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iDirectorySchemaMgmt_impl
    open activeds_types

predicates
    iDirectorySchemaMgmt_enumAttributes : (
        pString PpszAttrNames,
        unsigned DwNumAttributes,
        pStructads_attr_def PpAttrDefinition,
        memory::pUnsigned PdwNumAttributes).

predicates
    iDirectorySchemaMgmt_createAttributeDefinition : (string PszAttributeName, structads_attr_def PAttributeDefinition).

predicates
    iDirectorySchemaMgmt_writeAttributeDefinition : (string PszAttributeName, structads_attr_def PAttributeDefinition).

predicates
    iDirectorySchemaMgmt_deleteAttributeDefinition : (string PszAttributeName).

predicates
    iDirectorySchemaMgmt_enumClasses : (
        pString PpszClassNames,
        unsigned DwNumClasses,
        pStructads_class_def PpClassDefinition,
        memory::pUnsigned PdwNumClasses).

predicates
    iDirectorySchemaMgmt_writeClassDefinition : (string PszClassName, structads_class_def PClassDefinition).

predicates
    iDirectorySchemaMgmt_createClassDefinition : (string PszClassName, structads_class_def PClassDefinition).

predicates
    iDirectorySchemaMgmt_deleteClassDefinition : (string PszClassName).

end interface iDirectorySchemaMgmt_impl
