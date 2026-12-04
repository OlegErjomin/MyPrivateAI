/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsCaseIgnoreList_impl
    open activeds_types

predicates
    iADsCaseIgnoreList_caseIgnoreList_get : () -> comDomains::variant Retval.

predicates
    iADsCaseIgnoreList_caseIgnoreList_put : (comDomains::variant Retval).

end interface iADsCaseIgnoreList_impl
