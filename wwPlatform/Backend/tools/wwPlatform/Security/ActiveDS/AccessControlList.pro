/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement accessControlList inherits iADsAccessControlList_import

clauses
    get_IADsAccessControlList_import() = This.

clauses
    new() :-
        iADsAccessControlList_import::newComponent(componentClassID).

end implement accessControlList
