/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsNameTranslate_import inherits comDispInterface

facts
    native : iADsNameTranslate_native.

clauses
    newComponent(ComponentClassID) :-
        IADsNameTranslate_native =
            uncheckedConvert(iADsNameTranslate_native, comCreation::createInstance(ComponentClassID, iADsNameTranslate_native::iid)),
        new(IADsNameTranslate_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsNameTranslate_native, Interface:queryInterface(iADsNameTranslate_native::iid)), comMemory::release).

clauses
    new(IADsNameTranslate_native) :-
        new(IADsNameTranslate_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsNameTranslate_import, ::null) :-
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
    chaseReferral(Value) :-
        VipHR000 = native:chaseReferral_put(Value),
        comExceptionCheck::check2(VipHR000, iADsNameTranslate_native::iid, native, [core::namedValue("Value", core::integer(Value))]).

clauses
    init(LnSetType, PrologBstrADsPath) :-
        ComBstrADsPath = basicString::toBstr(PrologBstrADsPath),
        VipHR000 = native:init(LnSetType, ComBstrADsPath),
        basicString::release(ComBstrADsPath),
        comExceptionCheck::check2(VipHR000, iADsNameTranslate_native::iid, native,
            [core::namedValue("LnSetType", core::integer(LnSetType)), core::namedValue("BstrADsPath", core::string(PrologBstrADsPath))]).

clauses
    initEx(LnSetType, PrologBstrADsPath, PrologBstrUserID, PrologBstrDomain, PrologBstrPassword) :-
        ComBstrADsPath = basicString::toBstr(PrologBstrADsPath),
        ComBstrUserID = basicString::toBstr(PrologBstrUserID),
        ComBstrDomain = basicString::toBstr(PrologBstrDomain),
        ComBstrPassword = basicString::toBstr(PrologBstrPassword),
        VipHR000 = native:initEx(LnSetType, ComBstrADsPath, ComBstrUserID, ComBstrDomain, ComBstrPassword),
        basicString::release(ComBstrADsPath),
        basicString::release(ComBstrUserID),
        basicString::release(ComBstrDomain),
        basicString::release(ComBstrPassword),
        comExceptionCheck::check2(VipHR000, iADsNameTranslate_native::iid, native,
            [
                core::namedValue("LnSetType", core::integer(LnSetType)),
                core::namedValue("BstrADsPath", core::string(PrologBstrADsPath)),
                core::namedValue("BstrUserID", core::string(PrologBstrUserID)),
                core::namedValue("BstrDomain", core::string(PrologBstrDomain)),
                core::namedValue("BstrPassword", core::string(PrologBstrPassword))
            ]).

clauses
    set(LnSetType, PrologBstrADsPath) :-
        ComBstrADsPath = basicString::toBstr(PrologBstrADsPath),
        VipHR000 = native:set(LnSetType, ComBstrADsPath),
        basicString::release(ComBstrADsPath),
        comExceptionCheck::check2(VipHR000, iADsNameTranslate_native::iid, native,
            [core::namedValue("LnSetType", core::integer(LnSetType)), core::namedValue("BstrADsPath", core::string(PrologBstrADsPath))]).

clauses
    get(LnFormatType) = PrologPbstrADsPath :-
        VipHR000 = native:get(LnFormatType, ComPbstrADsPath),
        comExceptionCheck::check2(VipHR000, iADsNameTranslate_native::iid, native, [core::namedValue("LnFormatType", core::integer(LnFormatType))]),
        PrologPbstrADsPath = basicString::toString(ComPbstrADsPath),
        basicString::release(ComPbstrADsPath).

clauses
    setEx(LnFormatType, PrologPVar) :-
        ComPVar = variant::toCOMVariant(PrologPVar),
        VipHR000 = native:setEx(LnFormatType, ComPVar),
        variant::clear(ComPVar, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADsNameTranslate_native::iid, native, [core::namedValue("LnFormatType", core::integer(LnFormatType))]).

clauses
    getEx(LnFormatType) = PrologPVar :-
        ComPVar = variant::allocateComVariant(),
        VipHR000 = native:getEx(LnFormatType, ComPVar),
        comExceptionCheck::check2(VipHR000, iADsNameTranslate_native::iid, native, [core::namedValue("LnFormatType", core::integer(LnFormatType))]),
        PrologPVar = variant::toVariantAndClear(ComPVar, comMemory::release).

clauses
    iADsNameTranslate_native() = uncheckedConvert(iADsNameTranslate_native, getIUnknown()).

end implement iADsNameTranslate_import
