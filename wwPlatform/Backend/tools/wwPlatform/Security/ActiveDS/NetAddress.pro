/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement netAddress inherits iADsNetAddress_import

clauses
    get_IADsNetAddress_import() = This.

clauses
    new() :-
        iADsNetAddress_import::newComponent(componentClassID).

end implement netAddress
