/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface securityDescriptor supports iADsSecurityDescriptor_import

predicates
    get_IADsSecurityDescriptor_import : () -> iADsSecurityDescriptor_import IADsSecurityDescriptor_import.

end interface securityDescriptor
