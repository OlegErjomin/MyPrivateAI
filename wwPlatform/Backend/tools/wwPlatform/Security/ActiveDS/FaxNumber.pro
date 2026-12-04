/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement faxNumber inherits iADsFaxNumber_import

clauses
    get_IADsFaxNumber_import() = This.

clauses
    new() :-
        iADsFaxNumber_import::newComponent(componentClassID).

end implement faxNumber
