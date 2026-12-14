/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsAccessControlEntry_import inherits comDispInterface

facts
    native : iADsAccessControlEntry_native.

clauses
    newComponent(ComponentClassID) :-
        IADsAccessControlEntry_native =
            uncheckedConvert(iADsAccessControlEntry_native, comCreation::createInstance(ComponentClassID, iADsAccessControlEntry_native::iid)),
        new(IADsAccessControlEntry_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsAccessControlEntry_native, Interface:queryInterface(iADsAccessControlEntry_native::iid)), comMemory::release).

clauses
    new(IADsAccessControlEntry_native) :-
        new(IADsAccessControlEntry_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsAccessControlEntry_import, ::null) :-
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
    accessMask() = Retval :-
        VipHR000 = native:accessMask_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsAccessControlEntry_native::iid, native, []).

clauses
    accessMask(Retval) :-
        VipHR000 = native:accessMask_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsAccessControlEntry_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    aceType() = Retval :-
        VipHR000 = native:aceType_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsAccessControlEntry_native::iid, native, []).

clauses
    aceType(Retval) :-
        VipHR000 = native:aceType_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsAccessControlEntry_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    aceFlags() = Retval :-
        VipHR000 = native:aceFlags_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsAccessControlEntry_native::iid, native, []).

clauses
    aceFlags(Retval) :-
        VipHR000 = native:aceFlags_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsAccessControlEntry_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    flags() = Retval :-
        VipHR000 = native:flags_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsAccessControlEntry_native::iid, native, []).

clauses
    flags(Retval) :-
        VipHR000 = native:flags_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsAccessControlEntry_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    objectType() = PrologRetval :-
        VipHR000 = native:objectType_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsAccessControlEntry_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    objectType(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:objectType_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsAccessControlEntry_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    inheritedObjectType() = PrologRetval :-
        VipHR000 = native:inheritedObjectType_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsAccessControlEntry_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    inheritedObjectType(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:inheritedObjectType_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsAccessControlEntry_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    trustee() = PrologRetval :-
        VipHR000 = native:trustee_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsAccessControlEntry_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    trustee(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:trustee_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsAccessControlEntry_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    iADsAccessControlEntry_native() = uncheckedConvert(iADsAccessControlEntry_native, getIUnknown()).

end implement iADsAccessControlEntry_import
