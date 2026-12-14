/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement securityDescriptor inherits iADsSecurityDescriptor_import

clauses
    get_IADsSecurityDescriptor_import() = This.

clauses
    new() :-
        iADsSecurityDescriptor_import::newComponent(componentClassID).

end implement securityDescriptor
