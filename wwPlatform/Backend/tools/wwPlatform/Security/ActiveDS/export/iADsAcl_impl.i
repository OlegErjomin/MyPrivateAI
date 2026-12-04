/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsAcl_impl
    open activeds_types

predicates
    iADsAcl_protectedAttrName_get : () -> string Retval.

predicates
    iADsAcl_protectedAttrName_put : (string Retval).

predicates
    iADsAcl_subjectName_get : () -> string Retval.

predicates
    iADsAcl_subjectName_put : (string Retval).

predicates
    iADsAcl_privileges_get : () -> integer Retval.

predicates
    iADsAcl_privileges_put : (integer Retval).

predicates
    iADsAcl_copyAcl : () -> iDispatch PpAcl.

end interface iADsAcl_impl
