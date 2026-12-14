/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsOU_impl
    supports iADs_impl
    open activeds_types

predicates
    iADsOU_description_get : () -> string Retval.

predicates
    iADsOU_description_put : (string Retval).

predicates
    iADsOU_localityName_get : () -> string Retval.

predicates
    iADsOU_localityName_put : (string Retval).

predicates
    iADsOU_postalAddress_get : () -> string Retval.

predicates
    iADsOU_postalAddress_put : (string Retval).

predicates
    iADsOU_telephoneNumber_get : () -> string Retval.

predicates
    iADsOU_telephoneNumber_put : (string Retval).

predicates
    iADsOU_faxNumber_get : () -> string Retval.

predicates
    iADsOU_faxNumber_put : (string Retval).

predicates
    iADsOU_seeAlso_get : () -> comDomains::variant Retval.

predicates
    iADsOU_seeAlso_put : (comDomains::variant Retval).

predicates
    iADsOU_businessCategory_get : () -> string Retval.

predicates
    iADsOU_businessCategory_put : (string Retval).

end interface iADsOU_impl
