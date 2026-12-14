/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsAccessControlList_import supports comDispInterface

properties
    aclRevision : integer.

properties
    aceCount : integer.

predicates
    addAce : (iDispatch PAccessControlEntry).

predicates
    removeAce : (iDispatch PAccessControlEntry).

predicates
    copyAccessList : () -> iDispatch PpAccessControlList.

properties
    predicatenewEnum : iUnknown (o).

predicates
    iADsAccessControlList_native : () -> iADsAccessControlList_native Native.

end interface iADsAccessControlList_import
