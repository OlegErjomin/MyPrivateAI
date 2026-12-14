/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsCollection_impl
    open activeds_types

predicates
    iADsCollection_predicatenewEnum_get : () -> iUnknown PpEnumerator.

predicates
    iADsCollection_add : (string BstrName, comDomains::variant VItem).

predicates
    iADsCollection_remove : (string BstrItemToBeRemoved).

predicates
    iADsCollection_getObject : (string BstrName) -> comDomains::variant PvItem.

end interface iADsCollection_impl
