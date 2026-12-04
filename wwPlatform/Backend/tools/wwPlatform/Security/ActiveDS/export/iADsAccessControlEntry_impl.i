/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsAccessControlEntry_impl
    open activeds_types

predicates
    iADsAccessControlEntry_accessMask_get : () -> integer Retval.

predicates
    iADsAccessControlEntry_accessMask_put : (integer Retval).

predicates
    iADsAccessControlEntry_aceType_get : () -> integer Retval.

predicates
    iADsAccessControlEntry_aceType_put : (integer Retval).

predicates
    iADsAccessControlEntry_aceFlags_get : () -> integer Retval.

predicates
    iADsAccessControlEntry_aceFlags_put : (integer Retval).

predicates
    iADsAccessControlEntry_flags_get : () -> integer Retval.

predicates
    iADsAccessControlEntry_flags_put : (integer Retval).

predicates
    iADsAccessControlEntry_objectType_get : () -> string Retval.

predicates
    iADsAccessControlEntry_objectType_put : (string Retval).

predicates
    iADsAccessControlEntry_inheritedObjectType_get : () -> string Retval.

predicates
    iADsAccessControlEntry_inheritedObjectType_put : (string Retval).

predicates
    iADsAccessControlEntry_trustee_get : () -> string Retval.

predicates
    iADsAccessControlEntry_trustee_put : (string Retval).

end interface iADsAccessControlEntry_impl
