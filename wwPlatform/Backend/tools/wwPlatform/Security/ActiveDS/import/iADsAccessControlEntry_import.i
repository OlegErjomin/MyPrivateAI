/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsAccessControlEntry_import supports comDispInterface

properties
    accessMask : integer.

properties
    aceType : integer.

properties
    aceFlags : integer.

properties
    flags : integer.

properties
    objectType : string.

properties
    inheritedObjectType : string.

properties
    trustee : string.

predicates
    iADsAccessControlEntry_native : () -> iADsAccessControlEntry_native Native.

end interface iADsAccessControlEntry_import
