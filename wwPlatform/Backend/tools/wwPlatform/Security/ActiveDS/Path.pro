/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement path inherits iADsPath_import

clauses
    get_IADsPath_import() = This.

clauses
    new() :-
        iADsPath_import::newComponent(componentClassID).

end implement path
