/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement hold inherits iADsHold_import

clauses
    get_IADsHold_import() = This.

clauses
    new() :-
        iADsHold_import::newComponent(componentClassID).

end implement hold
