/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsOpenDSObject_impl
    open activeds_types

predicates
    iADsOpenDSObject_openDSObject : (string LpszDNName, string LpszUserName, string LpszPassword, integer LnReserved)
     -> iDispatch PpOleDsObj.

end interface iADsOpenDSObject_impl
