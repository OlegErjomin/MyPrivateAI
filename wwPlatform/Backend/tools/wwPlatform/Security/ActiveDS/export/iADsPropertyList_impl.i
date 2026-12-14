/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsPropertyList_impl
    open activeds_types

predicates
    iADsPropertyList_propertyCount_get : () -> integer PlCount.

predicates
    iADsPropertyList_next : () -> comDomains::variant PVariant.

predicates
    iADsPropertyList_skip : (integer CElements).

predicates
    iADsPropertyList_reset : ().

predicates
    iADsPropertyList_item : (comDomains::variant VarIndex) -> comDomains::variant PVariant.

predicates
    iADsPropertyList_getPropertyItem : (string BstrName, integer LnADsType) -> comDomains::variant PVariant.

predicates
    iADsPropertyList_putPropertyItem : (comDomains::variant VarData).

predicates
    iADsPropertyList_resetPropertyItem : (comDomains::variant VarEntry).

predicates
    iADsPropertyList_purgePropertyList : ().

end interface iADsPropertyList_impl
