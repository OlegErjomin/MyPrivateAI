/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsSyntax_impl
    supports iADs_impl
    open activeds_types

predicates
    iADsSyntax_oleAutoDataType_get : () -> integer Retval.

predicates
    iADsSyntax_oleAutoDataType_put : (integer Retval).

end interface iADsSyntax_impl
