/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsPath_impl
    open activeds_types

predicates
    iADsPath_type_get : () -> integer Retval.

predicates
    iADsPath_type_put : (integer Retval).

predicates
    iADsPath_volumeName_get : () -> string Retval.

predicates
    iADsPath_volumeName_put : (string Retval).

predicates
    iADsPath_path_get : () -> string Retval.

predicates
    iADsPath_path_put : (string Retval).

end interface iADsPath_impl
