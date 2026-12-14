/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement pathname inherits iADsPathname_import

clauses
    get_IADsPathname_import() = This.

clauses
    new() :-
        iADsPathname_import::newComponent(componentClassID).

end implement pathname
