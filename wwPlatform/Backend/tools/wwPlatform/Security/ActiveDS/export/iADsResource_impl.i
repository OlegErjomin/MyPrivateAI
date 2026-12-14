/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsResource_impl
    supports iADs_impl
    open activeds_types

predicates
    iADsResource_user_get : () -> string Retval.

predicates
    iADsResource_userPath_get : () -> string Retval.

predicates
    iADsResource_path_get : () -> string Retval.

predicates
    iADsResource_lockCount_get : () -> integer Retval.

end interface iADsResource_impl
