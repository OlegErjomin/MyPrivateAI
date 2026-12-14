/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement octetList inherits iADsOctetList_import

clauses
    get_IADsOctetList_import() = This.

clauses
    new() :-
        iADsOctetList_import::newComponent(componentClassID).

end implement octetList
