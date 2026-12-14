/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement aDSystemInfo inherits iADsADSystemInfo_import

clauses
    get_IADsADSystemInfo_import() = This.

clauses
    new() :-
        iADsADSystemInfo_import::newComponent(componentClassID).

end implement aDSystemInfo
