/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsAccessControlList_impl
    open activeds_types

predicates
    iADsAccessControlList_aclRevision_get : () -> integer Retval.

predicates
    iADsAccessControlList_aclRevision_put : (integer Retval).

predicates
    iADsAccessControlList_aceCount_get : () -> integer Retval.

predicates
    iADsAccessControlList_aceCount_put : (integer Retval).

predicates
    iADsAccessControlList_addAce : (iDispatch PAccessControlEntry).

predicates
    iADsAccessControlList_removeAce : (iDispatch PAccessControlEntry).

predicates
    iADsAccessControlList_copyAccessList : () -> iDispatch PpAccessControlList.

predicates
    iADsAccessControlList_predicatenewEnum_get : () -> iUnknown Retval.

end interface iADsAccessControlList_impl
