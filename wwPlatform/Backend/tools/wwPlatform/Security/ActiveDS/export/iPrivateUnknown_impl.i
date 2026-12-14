/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iPrivateUnknown_impl
    open activeds_types

predicates
    iPrivateUnknown_aDSIInitializeObject : (string LpszUserName, string LpszPassword, integer LnReserved).

predicates
    iPrivateUnknown_aDSIReleaseObject : ().

end interface iPrivateUnknown_impl
