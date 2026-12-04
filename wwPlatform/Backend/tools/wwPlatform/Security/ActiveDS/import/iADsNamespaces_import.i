/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsNamespaces_import supports iADs_import

properties
    defaultContainer : string.

predicates
    iADsNamespaces_native : () -> iADsNamespaces_native Native.

end interface iADsNamespaces_import
