/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADs_impl
    open activeds_types

predicates
    iADs_name_get : () -> string Retval.

predicates
    iADs_class_get : () -> string Retval.

predicates
    iADs_guid_get : () -> string Retval.

predicates
    iADs_aDsPath_get : () -> string Retval.

predicates
    iADs_parent_get : () -> string Retval.

predicates
    iADs_schema_get : () -> string Retval.

predicates
    iADs_getInfo : ().

predicates
    iADs_setInfo : ().

predicates
    iADs_get : (string BstrName) -> comDomains::variant PvProp.

predicates
    iADs_put : (string BstrName, comDomains::variant VProp).

predicates
    iADs_getEx : (string BstrName) -> comDomains::variant PvProp.

predicates
    iADs_putEx : (integer LnControlCode, string BstrName, comDomains::variant VProp).

predicates
    iADs_getInfoEx : (comDomains::variant VProperties, integer LnReserved).

end interface iADs_impl
