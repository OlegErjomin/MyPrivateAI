/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement dNWithBinary inherits iADsDNWithBinary_import

clauses
    get_IADsDNWithBinary_import() = This.

clauses
    new() :-
        iADsDNWithBinary_import::newComponent(componentClassID).

end implement dNWithBinary
