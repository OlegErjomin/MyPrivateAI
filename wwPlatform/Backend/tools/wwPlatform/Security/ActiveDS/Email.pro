/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement email inherits iADsEmail_import

clauses
    get_IADsEmail_import() = This.

clauses
    new() :-
        iADsEmail_import::newComponent(componentClassID).

end implement email
