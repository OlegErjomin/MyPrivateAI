/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsSecurityDescriptor_import inherits comDispInterface

facts
    native : iADsSecurityDescriptor_native.

clauses
    newComponent(ComponentClassID) :-
        IADsSecurityDescriptor_native =
            uncheckedConvert(iADsSecurityDescriptor_native, comCreation::createInstance(ComponentClassID, iADsSecurityDescriptor_native::iid)),
        new(IADsSecurityDescriptor_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsSecurityDescriptor_native, Interface:queryInterface(iADsSecurityDescriptor_native::iid)), comMemory::release).

clauses
    new(IADsSecurityDescriptor_native) :-
        new(IADsSecurityDescriptor_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsSecurityDescriptor_import, ::null) :-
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
    revision() = Retval :-
        VipHR000 = native:revision_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsSecurityDescriptor_native::iid, native, []).

clauses
    revision(Retval) :-
        VipHR000 = native:revision_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsSecurityDescriptor_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    control() = Retval :-
        VipHR000 = native:control_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsSecurityDescriptor_native::iid, native, []).

clauses
    control(Retval) :-
        VipHR000 = native:control_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsSecurityDescriptor_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    owner() = PrologRetval :-
        VipHR000 = native:owner_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsSecurityDescriptor_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    owner(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:owner_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsSecurityDescriptor_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    ownerDefaulted() = PrologRetval :-
        VipHR000 = native:ownerDefaulted_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsSecurityDescriptor_native::iid, native, []),
        PrologRetval = comConversion::toBoolean(ComRetval).

clauses
    ownerDefaulted(PrologRetval) :-
        ComRetval = comConversion::toComBoolean(PrologRetval),
        VipHR000 = native:ownerDefaulted_put(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsSecurityDescriptor_native::iid, native, [core::namedValue("Retval", core::boolean(PrologRetval))]).

clauses
    group() = PrologRetval :-
        VipHR000 = native:group_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsSecurityDescriptor_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    group(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:group_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsSecurityDescriptor_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    groupDefaulted() = PrologRetval :-
        VipHR000 = native:groupDefaulted_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsSecurityDescriptor_native::iid, native, []),
        PrologRetval = comConversion::toBoolean(ComRetval).

clauses
    groupDefaulted(PrologRetval) :-
        ComRetval = comConversion::toComBoolean(PrologRetval),
        VipHR000 = native:groupDefaulted_put(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsSecurityDescriptor_native::iid, native, [core::namedValue("Retval", core::boolean(PrologRetval))]).

clauses
    discretionaryAcl() = Retval :-
        VipHR000 = native:discretionaryAcl_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsSecurityDescriptor_native::iid, native, []).

clauses
    discretionaryAcl(Retval) :-
        VipHR000 = native:discretionaryAcl_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsSecurityDescriptor_native::iid, native, []).

clauses
    daclDefaulted() = PrologRetval :-
        VipHR000 = native:daclDefaulted_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsSecurityDescriptor_native::iid, native, []),
        PrologRetval = comConversion::toBoolean(ComRetval).

clauses
    daclDefaulted(PrologRetval) :-
        ComRetval = comConversion::toComBoolean(PrologRetval),
        VipHR000 = native:daclDefaulted_put(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsSecurityDescriptor_native::iid, native, [core::namedValue("Retval", core::boolean(PrologRetval))]).

clauses
    systemAcl() = Retval :-
        VipHR000 = native:systemAcl_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsSecurityDescriptor_native::iid, native, []).

clauses
    systemAcl(Retval) :-
        VipHR000 = native:systemAcl_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsSecurityDescriptor_native::iid, native, []).

clauses
    saclDefaulted() = PrologRetval :-
        VipHR000 = native:saclDefaulted_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsSecurityDescriptor_native::iid, native, []),
        PrologRetval = comConversion::toBoolean(ComRetval).

clauses
    saclDefaulted(PrologRetval) :-
        ComRetval = comConversion::toComBoolean(PrologRetval),
        VipHR000 = native:saclDefaulted_put(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsSecurityDescriptor_native::iid, native, [core::namedValue("Retval", core::boolean(PrologRetval))]).

clauses
    copySecurityDescriptor() = PpSecurityDescriptor :-
        VipHR000 = native:copySecurityDescriptor(PpSecurityDescriptor),
        comExceptionCheck::check2(VipHR000, iADsSecurityDescriptor_native::iid, native, []).

clauses
    iADsSecurityDescriptor_native() = uncheckedConvert(iADsSecurityDescriptor_native, getIUnknown()).

end implement iADsSecurityDescriptor_import
