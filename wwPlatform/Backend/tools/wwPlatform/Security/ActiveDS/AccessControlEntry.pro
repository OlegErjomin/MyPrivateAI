/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement accessControlEntry inherits iADsAccessControlEntry_import

clauses
    get_IADsAccessControlEntry_import() = This.

clauses
    new() :-
        iADsAccessControlEntry_import::newComponent(componentClassID).

end implement accessControlEntry
