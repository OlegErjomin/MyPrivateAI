/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement largeInteger inherits iADsLargeInteger_import

clauses
    get_IADsLargeInteger_import() = This.

clauses
    new() :-
        iADsLargeInteger_import::newComponent(componentClassID).

end implement largeInteger
