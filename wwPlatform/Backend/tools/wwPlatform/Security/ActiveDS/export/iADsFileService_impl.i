/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsFileService_impl
    supports iADsService_impl
    open activeds_types

predicates
    iADsFileService_description_get : () -> string Retval.

predicates
    iADsFileService_description_put : (string Retval).

predicates
    iADsFileService_maxUserCount_get : () -> integer Retval.

predicates
    iADsFileService_maxUserCount_put : (integer Retval).

end interface iADsFileService_impl
