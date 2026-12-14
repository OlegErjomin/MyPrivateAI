/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsGroup_impl
    supports iADs_impl
    open activeds_types

predicates
    iADsGroup_description_get : () -> string Retval.

predicates
    iADsGroup_description_put : (string Retval).

predicates
    iADsGroup_members : () -> iADsMembers_native PpMembers.

predicates
    iADsGroup_isMember : (string BstrMember) -> boolean BMember.

predicates
    iADsGroup_add : (string BstrNewItem).

predicates
    iADsGroup_remove : (string BstrItemToBeRemoved).

end interface iADsGroup_impl
