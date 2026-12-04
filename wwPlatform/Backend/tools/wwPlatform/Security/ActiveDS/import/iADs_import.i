/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADs_import supports comDispInterface

properties
    name : string (o).

properties
    class_predicate : string (o).

properties
    guid : string (o).

properties
    aDsPath : string (o).

properties
    parent : string (o).

properties
    schema : string (o).

predicates
    getInfo : ().

predicates
    setInfo : ().

predicates
    get : (string BstrName) -> comDomains::variant PvProp.

predicates
    put : (string BstrName, comDomains::variant VProp).

predicates
    getEx : (string BstrName) -> comDomains::variant PvProp.

predicates
    putEx : (integer LnControlCode, string BstrName, comDomains::variant VProp).

predicates
    getInfoEx : (comDomains::variant VProperties, integer LnReserved).

predicates
    iADs_native : () -> iADs_native Native.

end interface iADs_import
