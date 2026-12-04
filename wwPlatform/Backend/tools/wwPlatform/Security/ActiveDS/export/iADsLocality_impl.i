/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsLocality_impl
    supports iADs_impl
    open activeds_types

predicates
    iADsLocality_description_get : () -> string Retval.

predicates
    iADsLocality_description_put : (string Retval).

predicates
    iADsLocality_localityName_get : () -> string Retval.

predicates
    iADsLocality_localityName_put : (string Retval).

predicates
    iADsLocality_postalAddress_get : () -> string Retval.

predicates
    iADsLocality_postalAddress_put : (string Retval).

predicates
    iADsLocality_seeAlso_get : () -> comDomains::variant Retval.

predicates
    iADsLocality_seeAlso_put : (comDomains::variant Retval).

end interface iADsLocality_impl
