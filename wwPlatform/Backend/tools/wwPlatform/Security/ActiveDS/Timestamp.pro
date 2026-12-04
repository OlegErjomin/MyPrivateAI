/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement timestamp inherits iADsTimestamp_import

clauses
    get_IADsTimestamp_import() = This.

clauses
    new() :-
        iADsTimestamp_import::newComponent(componentClassID).

end implement timestamp
