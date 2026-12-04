/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsTypedName_import inherits comDispInterface

facts
    native : iADsTypedName_native.

clauses
    newComponent(ComponentClassID) :-
        IADsTypedName_native = uncheckedConvert(iADsTypedName_native, comCreation::createInstance(ComponentClassID, iADsTypedName_native::iid)),
        new(IADsTypedName_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsTypedName_native, Interface:queryInterface(iADsTypedName_native::iid)), comMemory::release).

clauses
    new(IADsTypedName_native) :-
        new(IADsTypedName_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsTypedName_import, ::null) :-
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
    objectName() = PrologRetval :-
        VipHR000 = native:objectName_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsTypedName_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    objectName(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:objectName_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsTypedName_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    level() = Retval :-
        VipHR000 = native:level_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsTypedName_native::iid, native, []).

clauses
    level(Retval) :-
        VipHR000 = native:level_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsTypedName_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    interval() = Retval :-
        VipHR000 = native:interval_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsTypedName_native::iid, native, []).

clauses
    interval(Retval) :-
        VipHR000 = native:interval_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsTypedName_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    iADsTypedName_native() = uncheckedConvert(iADsTypedName_native, getIUnknown()).

end implement iADsTypedName_import
