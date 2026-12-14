/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsNameTranslate_import supports comDispInterface

properties
    chaseReferral : integer (i).

predicates
    init : (integer LnSetType, string BstrADsPath).

predicates
    initEx : (integer LnSetType, string BstrADsPath, string BstrUserID, string BstrDomain, string BstrPassword).

predicates
    set : (integer LnSetType, string BstrADsPath).

predicates
    get : (integer LnFormatType) -> string PbstrADsPath.

predicates
    setEx : (integer LnFormatType, comDomains::variant PVar).

predicates
    getEx : (integer LnFormatType) -> comDomains::variant PVar.

predicates
    iADsNameTranslate_native : () -> iADsNameTranslate_native Native.

end interface iADsNameTranslate_import
