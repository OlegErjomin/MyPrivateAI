/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement dNWithString inherits iADsDNWithString_import

clauses
    get_IADsDNWithString_import() = This.

clauses
    new() :-
        iADsDNWithString_import::newComponent(componentClassID).

end implement dNWithString
