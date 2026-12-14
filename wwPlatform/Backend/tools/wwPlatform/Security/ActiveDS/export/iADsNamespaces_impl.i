/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsNamespaces_impl
    supports iADs_impl
    open activeds_types

predicates
    iADsNamespaces_defaultContainer_get : () -> string Retval.

predicates
    iADsNamespaces_defaultContainer_put : (string Retval).

end interface iADsNamespaces_impl
