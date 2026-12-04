/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsProperty_import supports iADs_import

properties
    oid : string.

properties
    syntax : string.

properties
    maxRange : integer.

properties
    minRange : integer.

properties
    multiValued : boolean.

predicates
    qualifiers : () -> iADsCollection_import PpQualifiers.

predicates
    iADsProperty_native : () -> iADsProperty_native Native.

end interface iADsProperty_import
