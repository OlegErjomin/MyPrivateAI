/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsUser_import inherits iADs_import

facts
    native : iADsUser_native.

clauses
    newComponent(ComponentClassID) :-
        IADsUser_native = uncheckedConvert(iADsUser_native, comCreation::createInstance(ComponentClassID, iADsUser_native::iid)),
        new(IADsUser_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsUser_native, Interface:queryInterface(iADsUser_native::iid)), comMemory::release).

clauses
    new(IADsUser_native) :-
        new(IADsUser_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsUser_import, ::null) :-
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
    badLoginAddress() = PrologRetval :-
        VipHR000 = native:badLoginAddress_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    badLoginCount() = Retval :-
        VipHR000 = native:badLoginCount_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []).

clauses
    lastLogin() = Retval :-
        VipHR000 = native:lastLogin_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []).

clauses
    lastLogoff() = Retval :-
        VipHR000 = native:lastLogoff_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []).

clauses
    lastFailedLogin() = Retval :-
        VipHR000 = native:lastFailedLogin_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []).

clauses
    passwordLastChanged() = Retval :-
        VipHR000 = native:passwordLastChanged_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []).

clauses
    description() = PrologRetval :-
        VipHR000 = native:description_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    description(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:description_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    division() = PrologRetval :-
        VipHR000 = native:division_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    division(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:division_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    department() = PrologRetval :-
        VipHR000 = native:department_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    department(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:department_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    employeeID() = PrologRetval :-
        VipHR000 = native:employeeID_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    employeeID(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:employeeID_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    fullName() = PrologRetval :-
        VipHR000 = native:fullName_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    fullName(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:fullName_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    firstName() = PrologRetval :-
        VipHR000 = native:firstName_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    firstName(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:firstName_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    lastName() = PrologRetval :-
        VipHR000 = native:lastName_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    lastName(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:lastName_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    otherName() = PrologRetval :-
        VipHR000 = native:otherName_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    otherName(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:otherName_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    namePrefix() = PrologRetval :-
        VipHR000 = native:namePrefix_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    namePrefix(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:namePrefix_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    nameSuffix() = PrologRetval :-
        VipHR000 = native:nameSuffix_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    nameSuffix(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:nameSuffix_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    title() = PrologRetval :-
        VipHR000 = native:title_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    title(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:title_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    manager() = PrologRetval :-
        VipHR000 = native:manager_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    manager(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:manager_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    telephoneHome() = PrologRetval :-
        ComRetval = variant::allocateComVariant(),
        VipHR000 = native:telephoneHome_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []),
        PrologRetval = variant::toVariantAndClear(ComRetval, comMemory::release).

clauses
    telephoneHome(PrologRetval) :-
        ComRetval = variant::toCOMVariant(PrologRetval),
        VipHR000 = native:telephoneHome_put(ComRetval),
        variant::clear(ComRetval, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []).

clauses
    telephoneMobile() = PrologRetval :-
        ComRetval = variant::allocateComVariant(),
        VipHR000 = native:telephoneMobile_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []),
        PrologRetval = variant::toVariantAndClear(ComRetval, comMemory::release).

clauses
    telephoneMobile(PrologRetval) :-
        ComRetval = variant::toCOMVariant(PrologRetval),
        VipHR000 = native:telephoneMobile_put(ComRetval),
        variant::clear(ComRetval, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []).

clauses
    telephoneNumber() = PrologRetval :-
        ComRetval = variant::allocateComVariant(),
        VipHR000 = native:telephoneNumber_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []),
        PrologRetval = variant::toVariantAndClear(ComRetval, comMemory::release).

clauses
    telephoneNumber(PrologRetval) :-
        ComRetval = variant::toCOMVariant(PrologRetval),
        VipHR000 = native:telephoneNumber_put(ComRetval),
        variant::clear(ComRetval, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []).

clauses
    telephonePager() = PrologRetval :-
        ComRetval = variant::allocateComVariant(),
        VipHR000 = native:telephonePager_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []),
        PrologRetval = variant::toVariantAndClear(ComRetval, comMemory::release).

clauses
    telephonePager(PrologRetval) :-
        ComRetval = variant::toCOMVariant(PrologRetval),
        VipHR000 = native:telephonePager_put(ComRetval),
        variant::clear(ComRetval, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []).

clauses
    faxNumber() = PrologRetval :-
        ComRetval = variant::allocateComVariant(),
        VipHR000 = native:faxNumber_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []),
        PrologRetval = variant::toVariantAndClear(ComRetval, comMemory::release).

clauses
    faxNumber(PrologRetval) :-
        ComRetval = variant::toCOMVariant(PrologRetval),
        VipHR000 = native:faxNumber_put(ComRetval),
        variant::clear(ComRetval, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []).

clauses
    officeLocations() = PrologRetval :-
        ComRetval = variant::allocateComVariant(),
        VipHR000 = native:officeLocations_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []),
        PrologRetval = variant::toVariantAndClear(ComRetval, comMemory::release).

clauses
    officeLocations(PrologRetval) :-
        ComRetval = variant::toCOMVariant(PrologRetval),
        VipHR000 = native:officeLocations_put(ComRetval),
        variant::clear(ComRetval, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []).

clauses
    postalAddresses() = PrologRetval :-
        ComRetval = variant::allocateComVariant(),
        VipHR000 = native:postalAddresses_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []),
        PrologRetval = variant::toVariantAndClear(ComRetval, comMemory::release).

clauses
    postalAddresses(PrologRetval) :-
        ComRetval = variant::toCOMVariant(PrologRetval),
        VipHR000 = native:postalAddresses_put(ComRetval),
        variant::clear(ComRetval, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []).

clauses
    postalCodes() = PrologRetval :-
        ComRetval = variant::allocateComVariant(),
        VipHR000 = native:postalCodes_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []),
        PrologRetval = variant::toVariantAndClear(ComRetval, comMemory::release).

clauses
    postalCodes(PrologRetval) :-
        ComRetval = variant::toCOMVariant(PrologRetval),
        VipHR000 = native:postalCodes_put(ComRetval),
        variant::clear(ComRetval, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []).

clauses
    seeAlso() = PrologRetval :-
        ComRetval = variant::allocateComVariant(),
        VipHR000 = native:seeAlso_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []),
        PrologRetval = variant::toVariantAndClear(ComRetval, comMemory::release).

clauses
    seeAlso(PrologRetval) :-
        ComRetval = variant::toCOMVariant(PrologRetval),
        VipHR000 = native:seeAlso_put(ComRetval),
        variant::clear(ComRetval, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []).

clauses
    accountDisabled() = PrologRetval :-
        VipHR000 = native:accountDisabled_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []),
        PrologRetval = comConversion::toBoolean(ComRetval).

clauses
    accountDisabled(PrologRetval) :-
        ComRetval = comConversion::toComBoolean(PrologRetval),
        VipHR000 = native:accountDisabled_put(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, [core::namedValue("Retval", core::boolean(PrologRetval))]).

clauses
    accountExpirationDate() = Retval :-
        VipHR000 = native:accountExpirationDate_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []).

clauses
    accountExpirationDate(Retval) :-
        VipHR000 = native:accountExpirationDate_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, [core::namedValue("Retval", core::real(Retval))]).

clauses
    graceLoginsAllowed() = Retval :-
        VipHR000 = native:graceLoginsAllowed_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []).

clauses
    graceLoginsAllowed(Retval) :-
        VipHR000 = native:graceLoginsAllowed_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    graceLoginsRemaining() = Retval :-
        VipHR000 = native:graceLoginsRemaining_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []).

clauses
    graceLoginsRemaining(Retval) :-
        VipHR000 = native:graceLoginsRemaining_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    isAccountLocked() = PrologRetval :-
        VipHR000 = native:isAccountLocked_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []),
        PrologRetval = comConversion::toBoolean(ComRetval).

clauses
    isAccountLocked(PrologRetval) :-
        ComRetval = comConversion::toComBoolean(PrologRetval),
        VipHR000 = native:isAccountLocked_put(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, [core::namedValue("Retval", core::boolean(PrologRetval))]).

clauses
    loginHours() = PrologRetval :-
        ComRetval = variant::allocateComVariant(),
        VipHR000 = native:loginHours_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []),
        PrologRetval = variant::toVariantAndClear(ComRetval, comMemory::release).

clauses
    loginHours(PrologRetval) :-
        ComRetval = variant::toCOMVariant(PrologRetval),
        VipHR000 = native:loginHours_put(ComRetval),
        variant::clear(ComRetval, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []).

clauses
    loginWorkstations() = PrologRetval :-
        ComRetval = variant::allocateComVariant(),
        VipHR000 = native:loginWorkstations_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []),
        PrologRetval = variant::toVariantAndClear(ComRetval, comMemory::release).

clauses
    loginWorkstations(PrologRetval) :-
        ComRetval = variant::toCOMVariant(PrologRetval),
        VipHR000 = native:loginWorkstations_put(ComRetval),
        variant::clear(ComRetval, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []).

clauses
    maxLogins() = Retval :-
        VipHR000 = native:maxLogins_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []).

clauses
    maxLogins(Retval) :-
        VipHR000 = native:maxLogins_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    maxStorage() = Retval :-
        VipHR000 = native:maxStorage_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []).

clauses
    maxStorage(Retval) :-
        VipHR000 = native:maxStorage_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    passwordExpirationDate() = Retval :-
        VipHR000 = native:passwordExpirationDate_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []).

clauses
    passwordExpirationDate(Retval) :-
        VipHR000 = native:passwordExpirationDate_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, [core::namedValue("Retval", core::real(Retval))]).

clauses
    passwordMinimumLength() = Retval :-
        VipHR000 = native:passwordMinimumLength_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []).

clauses
    passwordMinimumLength(Retval) :-
        VipHR000 = native:passwordMinimumLength_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    passwordRequired() = PrologRetval :-
        VipHR000 = native:passwordRequired_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []),
        PrologRetval = comConversion::toBoolean(ComRetval).

clauses
    passwordRequired(PrologRetval) :-
        ComRetval = comConversion::toComBoolean(PrologRetval),
        VipHR000 = native:passwordRequired_put(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, [core::namedValue("Retval", core::boolean(PrologRetval))]).

clauses
    requireUniquePassword() = PrologRetval :-
        VipHR000 = native:requireUniquePassword_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []),
        PrologRetval = comConversion::toBoolean(ComRetval).

clauses
    requireUniquePassword(PrologRetval) :-
        ComRetval = comConversion::toComBoolean(PrologRetval),
        VipHR000 = native:requireUniquePassword_put(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, [core::namedValue("Retval", core::boolean(PrologRetval))]).

clauses
    emailAddress() = PrologRetval :-
        VipHR000 = native:emailAddress_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    emailAddress(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:emailAddress_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    homeDirectory() = PrologRetval :-
        VipHR000 = native:homeDirectory_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    homeDirectory(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:homeDirectory_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    languages() = PrologRetval :-
        ComRetval = variant::allocateComVariant(),
        VipHR000 = native:languages_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []),
        PrologRetval = variant::toVariantAndClear(ComRetval, comMemory::release).

clauses
    languages(PrologRetval) :-
        ComRetval = variant::toCOMVariant(PrologRetval),
        VipHR000 = native:languages_put(ComRetval),
        variant::clear(ComRetval, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []).

clauses
    profile() = PrologRetval :-
        VipHR000 = native:profile_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    profile(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:profile_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    loginScript() = PrologRetval :-
        VipHR000 = native:loginScript_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    loginScript(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:loginScript_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    picture() = PrologRetval :-
        ComRetval = variant::allocateComVariant(),
        VipHR000 = native:picture_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []),
        PrologRetval = variant::toVariantAndClear(ComRetval, comMemory::release).

clauses
    picture(PrologRetval) :-
        ComRetval = variant::toCOMVariant(PrologRetval),
        VipHR000 = native:picture_put(ComRetval),
        variant::clear(ComRetval, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []).

clauses
    homePage() = PrologRetval :-
        VipHR000 = native:homePage_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    homePage(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:homePage_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    groups() = PrologPpGroups :-
        VipHR000 = native:groups(ComPpGroups),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, []),
        PrologPpGroups = iADsMembers_import::newOrNull(ComPpGroups, comMemory::release).

clauses
    setPassword(PrologNewPassword) :-
        ComNewPassword = basicString::toBstr(PrologNewPassword),
        VipHR000 = native:setPassword(ComNewPassword),
        basicString::release(ComNewPassword),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native, [core::namedValue("newPassword", core::string(PrologNewPassword))]).

clauses
    changePassword(PrologBstrOldPassword, PrologBstrNewPassword) :-
        ComBstrOldPassword = basicString::toBstr(PrologBstrOldPassword),
        ComBstrNewPassword = basicString::toBstr(PrologBstrNewPassword),
        VipHR000 = native:changePassword(ComBstrOldPassword, ComBstrNewPassword),
        basicString::release(ComBstrOldPassword),
        basicString::release(ComBstrNewPassword),
        comExceptionCheck::check2(VipHR000, iADsUser_native::iid, native,
            [
                core::namedValue("BstrOldPassword", core::string(PrologBstrOldPassword)),
                core::namedValue("BstrNewPassword", core::string(PrologBstrNewPassword))
            ]).

clauses
    iADsUser_native() = uncheckedConvert(iADsUser_native, getIUnknown()).

end implement iADsUser_import
