/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADs_import inherits comDispInterface

facts
    native : iADs_native.

clauses
    newComponent(ComponentClassID) :-
        IADs_native = uncheckedConvert(iADs_native, comCreation::createInstance(ComponentClassID, iADs_native::iid)),
        new(IADs_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADs_native, Interface:queryInterface(iADs_native::iid)), comMemory::release).

clauses
    new(IADs_native) :-
        new(IADs_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADs_import, ::null) :-
        memory::isNull(Null),
        !.

    newOrNull(Interface, Release) = new(Interface, Release).

clauses
    newOrNull(Interface) = newOrNull(Interface, comMemory::release).

clauses
    new(Native, Release) :-
        native := Native,
        comDispInterface::new(Native, Release).

clauses
    name() = PrologRetval :-
        VipHR000 = native:name_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADs_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    class_predicate() = PrologRetval :-
        VipHR000 = native:class_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADs_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    guid() = PrologRetval :-
        VipHR000 = native:guid_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADs_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    aDsPath() = PrologRetval :-
        VipHR000 = native:aDsPath_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADs_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    parent() = PrologRetval :-
        VipHR000 = native:parent_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADs_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    schema() = PrologRetval :-
        VipHR000 = native:schema_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADs_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    getInfo() :-
        VipHR000 = native:getInfo(),
        comExceptionCheck::check2(VipHR000, iADs_native::iid, native, []).

clauses
    setInfo() :-
        VipHR000 = native:setInfo(),
        comExceptionCheck::check2(VipHR000, iADs_native::iid, native, []).

clauses
    get(PrologBstrName) = PrologPvProp :-
        ComBstrName = basicString::toBstr(PrologBstrName),
        ComPvProp = variant::allocateComVariant(),
        VipHR000 = native:get(ComBstrName, ComPvProp),
        basicString::release(ComBstrName),
        comExceptionCheck::check2(VipHR000, iADs_native::iid, native, [core::namedValue("BstrName", core::string(PrologBstrName))]),
        PrologPvProp = variant::toVariantAndClear(ComPvProp, comMemory::release).

clauses
    put(PrologBstrName, PrologVProp) :-
        ComBstrName = basicString::toBstr(PrologBstrName),
        ComVProp = variant::toCOMVariant(PrologVProp),
        VipHR000 = native:put(ComBstrName, ComVProp),
        basicString::release(ComBstrName),
        variant::clear(ComVProp, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADs_native::iid, native, [core::namedValue("BstrName", core::string(PrologBstrName))]).

clauses
    getEx(PrologBstrName) = PrologPvProp :-
        ComBstrName = basicString::toBstr(PrologBstrName),
        ComPvProp = variant::allocateComVariant(),
        VipHR000 = native:getEx(ComBstrName, ComPvProp),
        basicString::release(ComBstrName),
        comExceptionCheck::check2(VipHR000, iADs_native::iid, native, [core::namedValue("BstrName", core::string(PrologBstrName))]),
        PrologPvProp = variant::toVariantAndClear(ComPvProp, comMemory::release).

clauses
    putEx(LnControlCode, PrologBstrName, PrologVProp) :-
        ComBstrName = basicString::toBstr(PrologBstrName),
        ComVProp = variant::toCOMVariant(PrologVProp),
        VipHR000 = native:putEx(LnControlCode, ComBstrName, ComVProp),
        basicString::release(ComBstrName),
        variant::clear(ComVProp, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADs_native::iid, native,
            [core::namedValue("LnControlCode", core::integer(LnControlCode)), core::namedValue("BstrName", core::string(PrologBstrName))]).

clauses
    getInfoEx(PrologVProperties, LnReserved) :-
        ComVProperties = variant::toCOMVariant(PrologVProperties),
        VipHR000 = native:getInfoEx(ComVProperties, LnReserved),
        variant::clear(ComVProperties, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADs_native::iid, native, [core::namedValue("LnReserved", core::integer(LnReserved))]).

clauses
    iADs_native() = uncheckedConvert(iADs_native, getIUnknown()).

end implement iADs_import
