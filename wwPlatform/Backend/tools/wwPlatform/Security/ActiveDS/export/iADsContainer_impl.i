/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsContainer_impl
    open activeds_types

predicates
    iADsContainer_count_get : () -> integer Retval.

predicates
    iADsContainer_predicatenewEnum_get : () -> iUnknown Retval.

predicates
    iADsContainer_filter_get : () -> comDomains::variant PVar.

predicates
    iADsContainer_filter_put : (comDomains::variant PVar).

predicates
    iADsContainer_hints_get : () -> comDomains::variant PvFilter.

predicates
    iADsContainer_hints_put : (comDomains::variant PvFilter).

predicates
    iADsContainer_getObject : (string ClassName, string RelativeName) -> iDispatch PpObject.

predicates
    iADsContainer_create : (string ClassName, string RelativeName) -> iDispatch PpObject.

predicates
    iADsContainer_delete : (string BstrClassName, string BstrRelativeName).

predicates
    iADsContainer_copyHere : (string SourceName, string NewName) -> iDispatch PpObject.

predicates
    iADsContainer_moveHere : (string SourceName, string NewName) -> iDispatch PpObject.

end interface iADsContainer_impl
