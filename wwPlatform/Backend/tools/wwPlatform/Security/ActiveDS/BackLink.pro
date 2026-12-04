/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement backLink inherits iADsBackLink_import

clauses
    get_IADsBackLink_import() = This.

clauses
    new() :-
        iADsBackLink_import::newComponent(componentClassID).

end implement backLink
