/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsGroup_import supports iADs_import

properties
    description : string.

predicates
    members : () -> iADsMembers_import PpMembers.

predicates
    isMember : (string BstrMember) -> boolean BMember.

predicates
    add : (string BstrNewItem).

predicates
    remove : (string BstrItemToBeRemoved).

predicates
    iADsGroup_native : () -> iADsGroup_native Native.

end interface iADsGroup_import
