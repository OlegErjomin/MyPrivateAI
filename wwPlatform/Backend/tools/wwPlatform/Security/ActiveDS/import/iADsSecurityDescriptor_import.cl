/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsSecurityDescriptor_import : iADsSecurityDescriptor_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsSecurityDescriptor_native Interface).

predicates
    newOrNull : (iADsSecurityDescriptor_native Interface) -> iADsSecurityDescriptor_import Value.

constructors
    new : (iADsSecurityDescriptor_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsSecurityDescriptor_native Interface, comMemory::memoryFlag Release) -> iADsSecurityDescriptor_import Value.

end class iADsSecurityDescriptor_import
