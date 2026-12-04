/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsClass_import inherits iADs_import

facts
    native : iADsClass_native.

clauses
    newComponent(ComponentClassID) :-
        IADsClass_native = uncheckedConvert(iADsClass_native, comCreation::createInstance(ComponentClassID, iADsClass_native::iid)),
        new(IADsClass_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsClass_native, Interface:queryInterface(iADsClass_native::iid)), comMemory::release).

clauses
    new(IADsClass_native) :-
        new(IADsClass_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsClass_import, ::null) :-
        memory::isNull(Null),
        !.

    newOrNull(Interface, Release) = new(Interface, Release).

clauses
    newOrNull(Interface) = newOrNull(Interface, comMemory::release).

clauses
    new(Native, Release) :-
        native := Native,
        iADs_import::new(Native, Release).

clauses
    primaryInterface() = PrologRetval :-
        VipHR000 = native:primaryInterface_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsClass_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    clsid() = PrologRetval :-
        VipHR000 = native:clsid_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsClass_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    clsid(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:clsid_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsClass_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    oid() = PrologRetval :-
        VipHR000 = native:oid_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsClass_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    oid(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:oid_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsClass_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    abstract() = PrologRetval :-
        VipHR000 = native:abstract_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsClass_native::iid, native, []),
        PrologRetval = comConversion::toBoolean(ComRetval).

clauses
    abstract(PrologRetval) :-
        ComRetval = comConversion::toComBoolean(PrologRetval),
        VipHR000 = native:abstract_put(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsClass_native::iid, native, [core::namedValue("Retval", core::boolean(PrologRetval))]).

clauses
    auxiliary() = PrologRetval :-
        VipHR000 = native:auxiliary_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsClass_native::iid, native, []),
        PrologRetval = comConversion::toBoolean(ComRetval).

clauses
    auxiliary(PrologRetval) :-
        ComRetval = comConversion::toComBoolean(PrologRetval),
        VipHR000 = native:auxiliary_put(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsClass_native::iid, native, [core::namedValue("Retval", core::boolean(PrologRetval))]).

clauses
    mandatoryProperties() = PrologRetval :-
        ComRetval = variant::allocateComVariant(),
        VipHR000 = native:mandatoryProperties_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsClass_native::iid, native, []),
        PrologRetval = variant::toVariantAndClear(ComRetval, comMemory::release).

clauses
    mandatoryProperties(PrologRetval) :-
        ComRetval = variant::toCOMVariant(PrologRetval),
        VipHR000 = native:mandatoryProperties_put(ComRetval),
        variant::clear(ComRetval, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADsClass_native::iid, native, []).

clauses
    optionalProperties() = PrologRetval :-
        ComRetval = variant::allocateComVariant(),
        VipHR000 = native:optionalProperties_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsClass_native::iid, native, []),
        PrologRetval = variant::toVariantAndClear(ComRetval, comMemory::release).

clauses
    optionalProperties(PrologRetval) :-
        ComRetval = variant::toCOMVariant(PrologRetval),
        VipHR000 = native:optionalProperties_put(ComRetval),
        variant::clear(ComRetval, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADsClass_native::iid, native, []).

clauses
    namingProperties() = PrologRetval :-
        ComRetval = variant::allocateComVariant(),
        VipHR000 = native:namingProperties_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsClass_native::iid, native, []),
        PrologRetval = variant::toVariantAndClear(ComRetval, comMemory::release).

clauses
    namingProperties(PrologRetval) :-
        ComRetval = variant::toCOMVariant(PrologRetval),
        VipHR000 = native:namingProperties_put(ComRetval),
        variant::clear(ComRetval, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADsClass_native::iid, native, []).

clauses
    derivedFrom() = PrologRetval :-
        ComRetval = variant::allocateComVariant(),
        VipHR000 = native:derivedFrom_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsClass_native::iid, native, []),
        PrologRetval = variant::toVariantAndClear(ComRetval, comMemory::release).

clauses
    derivedFrom(PrologRetval) :-
        ComRetval = variant::toCOMVariant(PrologRetval),
        VipHR000 = native:derivedFrom_put(ComRetval),
        variant::clear(ComRetval, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADsClass_native::iid, native, []).

clauses
    auxDerivedFrom() = PrologRetval :-
        ComRetval = variant::allocateComVariant(),
        VipHR000 = native:auxDerivedFrom_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsClass_native::iid, native, []),
        PrologRetval = variant::toVariantAndClear(ComRetval, comMemory::release).

clauses
    auxDerivedFrom(PrologRetval) :-
        ComRetval = variant::toCOMVariant(PrologRetval),
        VipHR000 = native:auxDerivedFrom_put(ComRetval),
        variant::clear(ComRetval, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADsClass_native::iid, native, []).

clauses
    possibleSuperiors() = PrologRetval :-
        ComRetval = variant::allocateComVariant(),
        VipHR000 = native:possibleSuperiors_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsClass_native::iid, native, []),
        PrologRetval = variant::toVariantAndClear(ComRetval, comMemory::release).

clauses
    possibleSuperiors(PrologRetval) :-
        ComRetval = variant::toCOMVariant(PrologRetval),
        VipHR000 = native:possibleSuperiors_put(ComRetval),
        variant::clear(ComRetval, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADsClass_native::iid, native, []).

clauses
    containment() = PrologRetval :-
        ComRetval = variant::allocateComVariant(),
        VipHR000 = native:containment_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsClass_native::iid, native, []),
        PrologRetval = variant::toVariantAndClear(ComRetval, comMemory::release).

clauses
    containment(PrologRetval) :-
        ComRetval = variant::toCOMVariant(PrologRetval),
        VipHR000 = native:containment_put(ComRetval),
        variant::clear(ComRetval, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADsClass_native::iid, native, []).

clauses
    container() = PrologRetval :-
        VipHR000 = native:container_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsClass_native::iid, native, []),
        PrologRetval = comConversion::toBoolean(ComRetval).

clauses
    container(PrologRetval) :-
        ComRetval = comConversion::toComBoolean(PrologRetval),
        VipHR000 = native:container_put(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsClass_native::iid, native, [core::namedValue("Retval", core::boolean(PrologRetval))]).

clauses
    helpFileName() = PrologRetval :-
        VipHR000 = native:helpFileName_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsClass_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    helpFileName(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:helpFileName_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsClass_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    helpFileContext() = Retval :-
        VipHR000 = native:helpFileContext_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsClass_native::iid, native, []).

clauses
    helpFileContext(Retval) :-
        VipHR000 = native:helpFileContext_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsClass_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    qualifiers() = PrologPpQualifiers :-
        VipHR000 = native:qualifiers(ComPpQualifiers),
        comExceptionCheck::check2(VipHR000, iADsClass_native::iid, native, []),
        PrologPpQualifiers = iADsCollection_import::newOrNull(ComPpQualifiers, comMemory::release).

clauses
    iADsClass_native() = uncheckedConvert(iADsClass_native, getIUnknown()).

end implement iADsClass_import
