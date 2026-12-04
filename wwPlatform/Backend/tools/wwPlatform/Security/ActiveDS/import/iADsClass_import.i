/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsClass_import supports iADs_import

properties
    primaryInterface : string (o).

properties
    clsid : string.

properties
    oid : string.

properties
    abstract : boolean.

properties
    auxiliary : boolean.

properties
    mandatoryProperties : comDomains::variant.

properties
    optionalProperties : comDomains::variant.

properties
    namingProperties : comDomains::variant.

properties
    derivedFrom : comDomains::variant.

properties
    auxDerivedFrom : comDomains::variant.

properties
    possibleSuperiors : comDomains::variant.

properties
    containment : comDomains::variant.

properties
    container : boolean.

properties
    helpFileName : string.

properties
    helpFileContext : integer.

predicates
    qualifiers : () -> iADsCollection_import PpQualifiers.

predicates
    iADsClass_native : () -> iADsClass_native Native.

end interface iADsClass_import
