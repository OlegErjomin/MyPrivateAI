/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsProperty_impl
    supports iADs_impl
    open activeds_types

predicates
    iADsProperty_oid_get : () -> string Retval.

predicates
    iADsProperty_oid_put : (string Retval).

predicates
    iADsProperty_syntax_get : () -> string Retval.

predicates
    iADsProperty_syntax_put : (string Retval).

predicates
    iADsProperty_maxRange_get : () -> integer Retval.

predicates
    iADsProperty_maxRange_put : (integer Retval).

predicates
    iADsProperty_minRange_get : () -> integer Retval.

predicates
    iADsProperty_minRange_put : (integer Retval).

predicates
    iADsProperty_multiValued_get : () -> boolean Retval.

predicates
    iADsProperty_multiValued_put : (boolean Retval).

predicates
    iADsProperty_qualifiers : () -> iADsCollection_native PpQualifiers.

end interface iADsProperty_impl
