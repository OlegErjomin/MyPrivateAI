/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement nameTranslate inherits iADsNameTranslate_import

clauses
    get_IADsNameTranslate_import() = This.

clauses
    new() :-
        iADsNameTranslate_import::newComponent(componentClassID).

end implement nameTranslate
