/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsPathname_impl
    open activeds_types

predicates
    iADsPathname_set : (string BstrADsPath, integer LnSetType).

predicates
    iADsPathname_setDisplayType : (integer LnDisplayType).

predicates
    iADsPathname_retrieve : (integer LnFormatType) -> string PbstrADsPath.

predicates
    iADsPathname_getNumElements : () -> integer PlnNumPathElements.

predicates
    iADsPathname_getElement : (integer LnElementIndex) -> string PbstrElement.

predicates
    iADsPathname_addLeafElement : (string BstrLeafElement).

predicates
    iADsPathname_removeLeafElement : ().

predicates
    iADsPathname_copyPath : () -> iDispatch PpAdsPath.

predicates
    iADsPathname_getEscapedElement : (integer LnReserved, string BstrInStr) -> string PbstrOutStr.

predicates
    iADsPathname_escapedMode_get : () -> integer Retval.

predicates
    iADsPathname_escapedMode_put : (integer Retval).

end interface iADsPathname_impl
