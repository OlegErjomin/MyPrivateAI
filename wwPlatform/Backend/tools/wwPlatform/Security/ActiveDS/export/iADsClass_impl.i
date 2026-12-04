/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsClass_impl
    supports iADs_impl
    open activeds_types

predicates
    iADsClass_primaryInterface_get : () -> string Retval.

predicates
    iADsClass_clsid_get : () -> string Retval.

predicates
    iADsClass_clsid_put : (string Retval).

predicates
    iADsClass_oid_get : () -> string Retval.

predicates
    iADsClass_oid_put : (string Retval).

predicates
    iADsClass_abstract_get : () -> boolean Retval.

predicates
    iADsClass_abstract_put : (boolean Retval).

predicates
    iADsClass_auxiliary_get : () -> boolean Retval.

predicates
    iADsClass_auxiliary_put : (boolean Retval).

predicates
    iADsClass_mandatoryProperties_get : () -> comDomains::variant Retval.

predicates
    iADsClass_mandatoryProperties_put : (comDomains::variant Retval).

predicates
    iADsClass_optionalProperties_get : () -> comDomains::variant Retval.

predicates
    iADsClass_optionalProperties_put : (comDomains::variant Retval).

predicates
    iADsClass_namingProperties_get : () -> comDomains::variant Retval.

predicates
    iADsClass_namingProperties_put : (comDomains::variant Retval).

predicates
    iADsClass_derivedFrom_get : () -> comDomains::variant Retval.

predicates
    iADsClass_derivedFrom_put : (comDomains::variant Retval).

predicates
    iADsClass_auxDerivedFrom_get : () -> comDomains::variant Retval.

predicates
    iADsClass_auxDerivedFrom_put : (comDomains::variant Retval).

predicates
    iADsClass_possibleSuperiors_get : () -> comDomains::variant Retval.

predicates
    iADsClass_possibleSuperiors_put : (comDomains::variant Retval).

predicates
    iADsClass_containment_get : () -> comDomains::variant Retval.

predicates
    iADsClass_containment_put : (comDomains::variant Retval).

predicates
    iADsClass_container_get : () -> boolean Retval.

predicates
    iADsClass_container_put : (boolean Retval).

predicates
    iADsClass_helpFileName_get : () -> string Retval.

predicates
    iADsClass_helpFileName_put : (string Retval).

predicates
    iADsClass_helpFileContext_get : () -> integer Retval.

predicates
    iADsClass_helpFileContext_put : (integer Retval).

predicates
    iADsClass_qualifiers : () -> iADsCollection_native PpQualifiers.

end interface iADsClass_impl
