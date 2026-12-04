/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement aDsSecurityUtility inherits iADsSecurityUtility_import

clauses
    get_IADsSecurityUtility_import() = This.

clauses
    new() :-
        iADsSecurityUtility_import::newComponent(componentClassID).

end implement aDsSecurityUtility
