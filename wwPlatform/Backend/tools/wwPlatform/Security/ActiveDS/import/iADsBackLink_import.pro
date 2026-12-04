/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsBackLink_import inherits comDispInterface

facts
    native : iADsBackLink_native.

clauses
    newComponent(ComponentClassID) :-
        IADsBackLink_native = uncheckedConvert(iADsBackLink_native, comCreation::createInstance(ComponentClassID, iADsBackLink_native::iid)),
        new(IADsBackLink_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsBackLink_native, Interface:queryInterface(iADsBackLink_native::iid)), comMemory::release).

clauses
    new(IADsBackLink_native) :-
        new(IADsBackLink_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsBackLink_import, ::null) :-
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
    remoteID() = Retval :-
        VipHR000 = native:remoteID_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsBackLink_native::iid, native, []).

clauses
    remoteID(Retval) :-
        VipHR000 = native:remoteID_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsBackLink_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    objectName() = PrologRetval :-
        VipHR000 = native:objectName_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsBackLink_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    objectName(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:objectName_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsBackLink_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    iADsBackLink_native() = uncheckedConvert(iADsBackLink_native, getIUnknown()).

end implement iADsBackLink_import
