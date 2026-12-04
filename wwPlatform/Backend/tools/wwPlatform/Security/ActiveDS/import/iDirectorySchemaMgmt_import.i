/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iDirectorySchemaMgmt_import supports comInterface
    open activeds_types

predicates
    enumAttributes : (pString PpszAttrNames, unsigned DwNumAttributes, pStructads_attr_def PpAttrDefinition, memory::pUnsigned PdwNumAttributes).

predicates
    createAttributeDefinition : (string PszAttributeName, structads_attr_def PAttributeDefinition).

predicates
    writeAttributeDefinition : (string PszAttributeName, structads_attr_def PAttributeDefinition).

predicates
    deleteAttributeDefinition : (string PszAttributeName).

predicates
    enumClasses : (pString PpszClassNames, unsigned DwNumClasses, pStructads_class_def PpClassDefinition, memory::pUnsigned PdwNumClasses).

predicates
    writeClassDefinition : (string PszClassName, structads_class_def PClassDefinition).

predicates
    createClassDefinition : (string PszClassName, structads_class_def PClassDefinition).

predicates
    deleteClassDefinition : (string PszClassName).

predicates
    iDirectorySchemaMgmt_native : () -> iDirectorySchemaMgmt_native Native.

end interface iDirectorySchemaMgmt_import
