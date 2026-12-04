/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsProperty_import inherits iADs_import

facts
    native : iADsProperty_native.

clauses
    newComponent(ComponentClassID) :-
        IADsProperty_native = uncheckedConvert(iADsProperty_native, comCreation::createInstance(ComponentClassID, iADsProperty_native::iid)),
        new(IADsProperty_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsProperty_native, Interface:queryInterface(iADsProperty_native::iid)), comMemory::release).

clauses
    new(IADsProperty_native) :-
        new(IADsProperty_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsProperty_import, ::null) :-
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
    oid() = PrologRetval :-
        VipHR000 = native:oid_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsProperty_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    oid(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:oid_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsProperty_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    syntax() = PrologRetval :-
        VipHR000 = native:syntax_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsProperty_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    syntax(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:syntax_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsProperty_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    maxRange() = Retval :-
        VipHR000 = native:maxRange_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsProperty_native::iid, native, []).

clauses
    maxRange(Retval) :-
        VipHR000 = native:maxRange_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsProperty_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    minRange() = Retval :-
        VipHR000 = native:minRange_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsProperty_native::iid, native, []).

clauses
    minRange(Retval) :-
        VipHR000 = native:minRange_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsProperty_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    multiValued() = PrologRetval :-
        VipHR000 = native:multiValued_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsProperty_native::iid, native, []),
        PrologRetval = comConversion::toBoolean(ComRetval).

clauses
    multiValued(PrologRetval) :-
        ComRetval = comConversion::toComBoolean(PrologRetval),
        VipHR000 = native:multiValued_put(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsProperty_native::iid, native, [core::namedValue("Retval", core::boolean(PrologRetval))]).

clauses
    qualifiers() = PrologPpQualifiers :-
        VipHR000 = native:qualifiers(ComPpQualifiers),
        comExceptionCheck::check2(VipHR000, iADsProperty_native::iid, native, []),
        PrologPpQualifiers = iADsCollection_import::newOrNull(ComPpQualifiers, comMemory::release).

clauses
    iADsProperty_native() = uncheckedConvert(iADsProperty_native, getIUnknown()).

end implement iADsProperty_import
