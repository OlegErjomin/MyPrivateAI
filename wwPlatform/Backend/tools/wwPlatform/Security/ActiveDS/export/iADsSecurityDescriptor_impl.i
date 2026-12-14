/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsSecurityDescriptor_impl
    open activeds_types

predicates
    iADsSecurityDescriptor_revision_get : () -> integer Retval.

predicates
    iADsSecurityDescriptor_revision_put : (integer Retval).

predicates
    iADsSecurityDescriptor_control_get : () -> integer Retval.

predicates
    iADsSecurityDescriptor_control_put : (integer Retval).

predicates
    iADsSecurityDescriptor_owner_get : () -> string Retval.

predicates
    iADsSecurityDescriptor_owner_put : (string Retval).

predicates
    iADsSecurityDescriptor_ownerDefaulted_get : () -> boolean Retval.

predicates
    iADsSecurityDescriptor_ownerDefaulted_put : (boolean Retval).

predicates
    iADsSecurityDescriptor_group_get : () -> string Retval.

predicates
    iADsSecurityDescriptor_group_put : (string Retval).

predicates
    iADsSecurityDescriptor_groupDefaulted_get : () -> boolean Retval.

predicates
    iADsSecurityDescriptor_groupDefaulted_put : (boolean Retval).

predicates
    iADsSecurityDescriptor_discretionaryAcl_get : () -> iDispatch Retval.

predicates
    iADsSecurityDescriptor_discretionaryAcl_put : (iDispatch Retval).

predicates
    iADsSecurityDescriptor_daclDefaulted_get : () -> boolean Retval.

predicates
    iADsSecurityDescriptor_daclDefaulted_put : (boolean Retval).

predicates
    iADsSecurityDescriptor_systemAcl_get : () -> iDispatch Retval.

predicates
    iADsSecurityDescriptor_systemAcl_put : (iDispatch Retval).

predicates
    iADsSecurityDescriptor_saclDefaulted_get : () -> boolean Retval.

predicates
    iADsSecurityDescriptor_saclDefaulted_put : (boolean Retval).

predicates
    iADsSecurityDescriptor_copySecurityDescriptor : () -> iDispatch PpSecurityDescriptor.

end interface iADsSecurityDescriptor_impl
