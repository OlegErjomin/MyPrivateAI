/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement winNTSystemInfo inherits iADsWinNTSystemInfo_import

clauses
    get_IADsWinNTSystemInfo_import() = This.

clauses
    new() :-
        iADsWinNTSystemInfo_import::newComponent(componentClassID).

end implement winNTSystemInfo
