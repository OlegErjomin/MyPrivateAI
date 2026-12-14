/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement propertyEntry inherits iADsPropertyEntry_import

clauses
    get_IADsPropertyEntry_import() = This.

clauses
    new() :-
        iADsPropertyEntry_import::newComponent(componentClassID).

end implement propertyEntry
