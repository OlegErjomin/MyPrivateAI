/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsSyntax_import supports iADs_import

properties
    oleAutoDataType : integer.

predicates
    iADsSyntax_native : () -> iADsSyntax_native Native.

end interface iADsSyntax_import
