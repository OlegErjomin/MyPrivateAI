/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsNameTranslate_impl
    open activeds_types

predicates
    iADsNameTranslate_chaseReferral_put : (integer Value).

predicates
    iADsNameTranslate_init : (integer LnSetType, string BstrADsPath).

predicates
    iADsNameTranslate_initEx : (integer LnSetType, string BstrADsPath, string BstrUserID, string BstrDomain, string BstrPassword).

predicates
    iADsNameTranslate_set : (integer LnSetType, string BstrADsPath).

predicates
    iADsNameTranslate_get : (integer LnFormatType) -> string PbstrADsPath.

predicates
    iADsNameTranslate_setEx : (integer LnFormatType, comDomains::variant PVar).

predicates
    iADsNameTranslate_getEx : (integer LnFormatType) -> comDomains::variant PVar.

end interface iADsNameTranslate_impl
