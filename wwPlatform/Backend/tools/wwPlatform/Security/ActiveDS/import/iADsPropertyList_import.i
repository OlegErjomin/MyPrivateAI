/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsPropertyList_import supports comDispInterface

properties
    propertyCount : integer (o).

predicates
    next : () -> comDomains::variant PVariant.

predicates
    skip : (integer CElements).

predicates
    reset : ().

predicates
    item : (comDomains::variant VarIndex) -> comDomains::variant PVariant.

predicates
    getPropertyItem : (string BstrName, integer LnADsType) -> comDomains::variant PVariant.

predicates
    putPropertyItem : (comDomains::variant VarData).

predicates
    resetPropertyItem : (comDomains::variant VarEntry).

predicates
    purgePropertyList : ().

predicates
    iADsPropertyList_native : () -> iADsPropertyList_native Native.

end interface iADsPropertyList_import
