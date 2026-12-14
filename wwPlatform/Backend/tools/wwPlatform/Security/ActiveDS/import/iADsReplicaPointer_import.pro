/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsReplicaPointer_import inherits comDispInterface

facts
    native : iADsReplicaPointer_native.

clauses
    newComponent(ComponentClassID) :-
        IADsReplicaPointer_native =
            uncheckedConvert(iADsReplicaPointer_native, comCreation::createInstance(ComponentClassID, iADsReplicaPointer_native::iid)),
        new(IADsReplicaPointer_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsReplicaPointer_native, Interface:queryInterface(iADsReplicaPointer_native::iid)), comMemory::release).

clauses
    new(IADsReplicaPointer_native) :-
        new(IADsReplicaPointer_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsReplicaPointer_import, ::null) :-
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
    serverName() = PrologRetval :-
        VipHR000 = native:serverName_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsReplicaPointer_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    serverName(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:serverName_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsReplicaPointer_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    replicaType() = Retval :-
        VipHR000 = native:replicaType_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsReplicaPointer_native::iid, native, []).

clauses
    replicaType(Retval) :-
        VipHR000 = native:replicaType_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsReplicaPointer_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    replicaNumber() = Retval :-
        VipHR000 = native:replicaNumber_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsReplicaPointer_native::iid, native, []).

clauses
    replicaNumber(Retval) :-
        VipHR000 = native:replicaNumber_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsReplicaPointer_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    count() = Retval :-
        VipHR000 = native:count_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsReplicaPointer_native::iid, native, []).

clauses
    count(Retval) :-
        VipHR000 = native:count_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsReplicaPointer_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    replicaAddressHints() = PrologRetval :-
        ComRetval = variant::allocateComVariant(),
        VipHR000 = native:replicaAddressHints_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsReplicaPointer_native::iid, native, []),
        PrologRetval = variant::toVariantAndClear(ComRetval, comMemory::release).

clauses
    replicaAddressHints(PrologRetval) :-
        ComRetval = variant::toCOMVariant(PrologRetval),
        VipHR000 = native:replicaAddressHints_put(ComRetval),
        variant::clear(ComRetval, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADsReplicaPointer_native::iid, native, []).

clauses
    iADsReplicaPointer_native() = uncheckedConvert(iADsReplicaPointer_native, getIUnknown()).

end implement iADsReplicaPointer_import
