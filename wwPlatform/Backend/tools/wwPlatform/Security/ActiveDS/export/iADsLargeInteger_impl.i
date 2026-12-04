/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsLargeInteger_impl
    open activeds_types

predicates
    iADsLargeInteger_highPart_get : () -> integer Retval.

predicates
    iADsLargeInteger_highPart_put : (integer Retval).

predicates
    iADsLargeInteger_lowPart_get : () -> integer Retval.

predicates
    iADsLargeInteger_lowPart_put : (integer Retval).

end interface iADsLargeInteger_impl
