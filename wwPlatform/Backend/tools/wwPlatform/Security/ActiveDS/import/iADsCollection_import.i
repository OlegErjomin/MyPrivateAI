/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsCollection_import supports comDispInterface

properties
    predicatenewEnum : iUnknown (o).

predicates
    add : (string BstrName, comDomains::variant VItem).

predicates
    remove : (string BstrItemToBeRemoved).

predicates
    getObject : (string BstrName) -> comDomains::variant PvItem.

predicates
    iADsCollection_native : () -> iADsCollection_native Native.

end interface iADsCollection_import
