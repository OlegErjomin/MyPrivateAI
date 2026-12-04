/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement caseIgnoreList inherits iADsCaseIgnoreList_import

clauses
    get_IADsCaseIgnoreList_import() = This.

clauses
    new() :-
        iADsCaseIgnoreList_import::newComponent(componentClassID).

end implement caseIgnoreList
