/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement propertyValue inherits iADsPropertyValue_import

clauses
    get_IADsPropertyValue_import() = This.

clauses
    new() :-
        iADsPropertyValue_import::newComponent(componentClassID).

end implement propertyValue
