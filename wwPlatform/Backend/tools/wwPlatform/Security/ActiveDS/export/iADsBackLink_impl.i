/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsBackLink_impl
    open activeds_types

predicates
    iADsBackLink_remoteID_get : () -> integer Retval.

predicates
    iADsBackLink_remoteID_put : (integer Retval).

predicates
    iADsBackLink_objectName_get : () -> string Retval.

predicates
    iADsBackLink_objectName_put : (string Retval).

end interface iADsBackLink_impl
