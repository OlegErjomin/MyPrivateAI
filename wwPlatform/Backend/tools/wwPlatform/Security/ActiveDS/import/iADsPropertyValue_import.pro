/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsPropertyValue_import inherits comDispInterface

facts
    native : iADsPropertyValue_native.

clauses
    newComponent(ComponentClassID) :-
        IADsPropertyValue_native =
            uncheckedConvert(iADsPropertyValue_native, comCreation::createInstance(ComponentClassID, iADsPropertyValue_native::iid)),
        new(IADsPropertyValue_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsPropertyValue_native, Interface:queryInterface(iADsPropertyValue_native::iid)), comMemory::release).

clauses
    new(IADsPropertyValue_native) :-
        new(IADsPropertyValue_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsPropertyValue_import, ::null) :-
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
    clear() :-
        VipHR000 = native:clear(),
        comExceptionCheck::check2(VipHR000, iADsPropertyValue_native::iid, native, []).

clauses
    aDsType() = Retval :-
        VipHR000 = native:aDsType_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsPropertyValue_native::iid, native, []).

clauses
    aDsType(Retval) :-
        VipHR000 = native:aDsType_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsPropertyValue_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    dNString() = PrologRetval :-
        VipHR000 = native:dNString_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsPropertyValue_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    dNString(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:dNString_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsPropertyValue_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    caseExactString() = PrologRetval :-
        VipHR000 = native:caseExactString_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsPropertyValue_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    caseExactString(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:caseExactString_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsPropertyValue_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    caseIgnoreString() = PrologRetval :-
        VipHR000 = native:caseIgnoreString_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsPropertyValue_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    caseIgnoreString(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:caseIgnoreString_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsPropertyValue_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    printableString() = PrologRetval :-
        VipHR000 = native:printableString_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsPropertyValue_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    printableString(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:printableString_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsPropertyValue_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    numericString() = PrologRetval :-
        VipHR000 = native:numericString_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsPropertyValue_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    numericString(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:numericString_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsPropertyValue_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    boolean() = Retval :-
        VipHR000 = native:boolean_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsPropertyValue_native::iid, native, []).

clauses
    boolean(Retval) :-
        VipHR000 = native:boolean_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsPropertyValue_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    integer() = Retval :-
        VipHR000 = native:integer_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsPropertyValue_native::iid, native, []).

clauses
    integer(Retval) :-
        VipHR000 = native:integer_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsPropertyValue_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    octetString() = PrologRetval :-
        ComRetval = variant::allocateComVariant(),
        VipHR000 = native:octetString_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsPropertyValue_native::iid, native, []),
        PrologRetval = variant::toVariantAndClear(ComRetval, comMemory::release).

clauses
    octetString(PrologRetval) :-
        ComRetval = variant::toCOMVariant(PrologRetval),
        VipHR000 = native:octetString_put(ComRetval),
        variant::clear(ComRetval, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADsPropertyValue_native::iid, native, []).

clauses
    securityDescriptor() = Retval :-
        VipHR000 = native:securityDescriptor_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsPropertyValue_native::iid, native, []).

clauses
    securityDescriptor(Retval) :-
        VipHR000 = native:securityDescriptor_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsPropertyValue_native::iid, native, []).

clauses
    largeInteger() = Retval :-
        VipHR000 = native:largeInteger_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsPropertyValue_native::iid, native, []).

clauses
    largeInteger(Retval) :-
        VipHR000 = native:largeInteger_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsPropertyValue_native::iid, native, []).

clauses
    uTCTime() = Retval :-
        VipHR000 = native:uTCTime_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsPropertyValue_native::iid, native, []).

clauses
    uTCTime(Retval) :-
        VipHR000 = native:uTCTime_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsPropertyValue_native::iid, native, [core::namedValue("Retval", core::real(Retval))]).

clauses
    iADsPropertyValue_native() = uncheckedConvert(iADsPropertyValue_native, getIUnknown()).

end implement iADsPropertyValue_import
