/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsAcl_import inherits comDispInterface

facts
    native : iADsAcl_native.

clauses
    newComponent(ComponentClassID) :-
        IADsAcl_native = uncheckedConvert(iADsAcl_native, comCreation::createInstance(ComponentClassID, iADsAcl_native::iid)),
        new(IADsAcl_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsAcl_native, Interface:queryInterface(iADsAcl_native::iid)), comMemory::release).

clauses
    new(IADsAcl_native) :-
        new(IADsAcl_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsAcl_import, ::null) :-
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
    protectedAttrName() = PrologRetval :-
        VipHR000 = native:protectedAttrName_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsAcl_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    protectedAttrName(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:protectedAttrName_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsAcl_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    subjectName() = PrologRetval :-
        VipHR000 = native:subjectName_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsAcl_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    subjectName(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:subjectName_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsAcl_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    privileges() = Retval :-
        VipHR000 = native:privileges_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsAcl_native::iid, native, []).

clauses
    privileges(Retval) :-
        VipHR000 = native:privileges_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsAcl_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    copyAcl() = PpAcl :-
        VipHR000 = native:copyAcl(PpAcl),
        comExceptionCheck::check2(VipHR000, iADsAcl_native::iid, native, []).

clauses
    iADsAcl_native() = uncheckedConvert(iADsAcl_native, getIUnknown()).

end implement iADsAcl_import
