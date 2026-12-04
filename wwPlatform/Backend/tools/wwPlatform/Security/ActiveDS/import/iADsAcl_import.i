/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsAcl_import supports comDispInterface

properties
    protectedAttrName : string.

properties
    subjectName : string.

properties
    privileges : integer.

predicates
    copyAcl : () -> iDispatch PpAcl.

predicates
    iADsAcl_native : () -> iADsAcl_native Native.

end interface iADsAcl_import
