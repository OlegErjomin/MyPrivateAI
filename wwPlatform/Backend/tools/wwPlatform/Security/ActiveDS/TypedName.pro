/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement typedName inherits iADsTypedName_import

clauses
    get_IADsTypedName_import() = This.

clauses
    new() :-
        iADsTypedName_import::newComponent(componentClassID).

end implement typedName
