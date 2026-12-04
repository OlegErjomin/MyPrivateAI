/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsWinNTSystemInfo_impl
    open activeds_types

predicates
    iADsWinNTSystemInfo_userName_get : () -> string Retval.

predicates
    iADsWinNTSystemInfo_computerName_get : () -> string Retval.

predicates
    iADsWinNTSystemInfo_domainName_get : () -> string Retval.

predicates
    iADsWinNTSystemInfo_pdc_get : () -> string Retval.

end interface iADsWinNTSystemInfo_impl
