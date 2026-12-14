/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsPathname_import supports comDispInterface

predicates
    set : (string BstrADsPath, integer LnSetType).

predicates
    setDisplayType : (integer LnDisplayType).

predicates
    retrieve : (integer LnFormatType) -> string PbstrADsPath.

predicates
    getNumElements : () -> integer PlnNumPathElements.

predicates
    getElement : (integer LnElementIndex) -> string PbstrElement.

predicates
    addLeafElement : (string BstrLeafElement).

predicates
    removeLeafElement : ().

predicates
    copyPath : () -> iDispatch PpAdsPath.

predicates
    getEscapedElement : (integer LnReserved, string BstrInStr) -> string PbstrOutStr.

properties
    escapedMode : integer.

predicates
    iADsPathname_native : () -> iADsPathname_native Native.

end interface iADsPathname_import
