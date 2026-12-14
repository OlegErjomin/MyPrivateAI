/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsO_impl
    supports iADs_impl
    open activeds_types

predicates
    iADsO_description_get : () -> string Retval.

predicates
    iADsO_description_put : (string Retval).

predicates
    iADsO_localityName_get : () -> string Retval.

predicates
    iADsO_localityName_put : (string Retval).

predicates
    iADsO_postalAddress_get : () -> string Retval.

predicates
    iADsO_postalAddress_put : (string Retval).

predicates
    iADsO_telephoneNumber_get : () -> string Retval.

predicates
    iADsO_telephoneNumber_put : (string Retval).

predicates
    iADsO_faxNumber_get : () -> string Retval.

predicates
    iADsO_faxNumber_put : (string Retval).

predicates
    iADsO_seeAlso_get : () -> comDomains::variant Retval.

predicates
    iADsO_seeAlso_put : (comDomains::variant Retval).

end interface iADsO_impl
