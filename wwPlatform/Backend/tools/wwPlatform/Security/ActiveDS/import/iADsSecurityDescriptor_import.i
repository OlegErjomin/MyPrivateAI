/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsSecurityDescriptor_import supports comDispInterface

properties
    revision : integer.

properties
    control : integer.

properties
    owner : string.

properties
    ownerDefaulted : boolean.

properties
    group : string.

properties
    groupDefaulted : boolean.

properties
    discretionaryAcl : iDispatch.

properties
    daclDefaulted : boolean.

properties
    systemAcl : iDispatch.

properties
    saclDefaulted : boolean.

predicates
    copySecurityDescriptor : () -> iDispatch PpSecurityDescriptor.

predicates
    iADsSecurityDescriptor_native : () -> iADsSecurityDescriptor_native Native.

end interface iADsSecurityDescriptor_import
