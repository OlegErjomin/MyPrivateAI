/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsFileShare_impl
    supports iADs_impl
    open activeds_types

predicates
    iADsFileShare_currentUserCount_get : () -> integer Retval.

predicates
    iADsFileShare_description_get : () -> string Retval.

predicates
    iADsFileShare_description_put : (string Retval).

predicates
    iADsFileShare_hostComputer_get : () -> string Retval.

predicates
    iADsFileShare_hostComputer_put : (string Retval).

predicates
    iADsFileShare_path_get : () -> string Retval.

predicates
    iADsFileShare_path_put : (string Retval).

predicates
    iADsFileShare_maxUserCount_get : () -> integer Retval.

predicates
    iADsFileShare_maxUserCount_put : (integer Retval).

end interface iADsFileShare_impl
