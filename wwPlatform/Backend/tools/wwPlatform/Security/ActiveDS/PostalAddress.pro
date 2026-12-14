/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement postalAddress inherits iADsPostalAddress_import

clauses
    get_IADsPostalAddress_import() = This.

clauses
    new() :-
        iADsPostalAddress_import::newComponent(componentClassID).

end implement postalAddress
