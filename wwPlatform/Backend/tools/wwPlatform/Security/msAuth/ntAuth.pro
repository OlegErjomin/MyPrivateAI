% Copyright PDC
%
% @short Implements the User Store interface for Windows NT authentication
% @detail The implementation uses Windows API LogonUser function to validate user
% and WinNT Active Directory provider to retrieve user properties
% @end

namespace wwPlatform

implement ntAuth
    open core

resolve
    logonUser externally from "ADVAPI32.DLL",
    convertSidToStringSid externally from "ADVAPI32.DLL"

facts
    domainName : string := erroneous.
    % Windows Domain

/********************************************
    Public Predicates
********************************************/
clauses
    new(_Name, Domain) :-
        domainName := Domain.

clauses
    validateUser(Login, Password) :-
        try
            tuple(Domain, UserName) = getUserNameAndDomain(Login),
            Result = logonUser(UserName, Domain, Password, logon32_logon_interactive, logon32_provider_default, _Token),
            boolean::fromBooleanInt(Result) = true
        catch _ do
            fail
        end try.

clauses
    getUserByProviderKey(SID) = User :-
        Path = string::format("WinNT://%s", domainName),
        DSObject = connect(Path),
        try
            Container = dispatch_Container(DSObject),
            ADSUser = getADUserObjectBySID(Container, SID),
            User = user::new(),
            User:displayName := ADSUser:fullName,
            User:isLockedOut := ADSUser:isAccountLocked,
            User:login := string::format(@"%s\%s", domainName, ADSUser:name)
        finally
            disconnect(DSObject)
        end try.

clauses
    getUserByLogin(Login) = User :-
        tuple(Domain, UserName) = getUserNameAndDomain(Login),
        Path = string::format("WinNT://%s/%s,user", Domain, UserName),
        DSObject = connect(Path),
        try
            ADSUser = dispatch_User(DSObject),
            User = user::new(),
            User:displayName := ADSUser:fullName,
            ADSUser:get("objectSid") = Var,
            Var = comDomains::safeArray(SID),
            PSID = safeArray_api::safeArrayAccessData(SID),
            _ = convertSidToStringSid(PSID, STRSID),
            safeArray_api::safeArrayUnaccessData(SID),
            User:isLockedOut := ADSUser:isAccountLocked,
            User:login := string::format(@"%s\%s", Domain, UserName),
            User:providerKey := STRSID,
            ADSUser:release()
        finally
            succeed
        end try.

constants
    logon32_logon_interactive = 2.
    %    logon32_logon_network           = 3.
    %    logon32_logon_batch             = 4.
    %    logon32_logon_service           = 5.
    %    logon32_logon_unlock            = 7.
    %    logon32_logon_network_cleartext = 8.
    %    logon32_logon_new_credentials   = 9.
    logon32_provider_default = 0.
    %    logon32_provider_winnt35    = 1.
    %    logon32_provider_winnt40    = 2.
    %    logon32_provider_winnt50    = 3.
    %    logon32_provider_virtual    = 4.

clauses
    getUserNameAndDomain(Login) = tuple(Domain, UserName) :-
        [Domain, UserName] = string::split(Login, @"\"),
        !.

    getUserNameAndDomain(Login) = tuple(Domain, UserName) :-
        [Domain, UserName] = string::split(Login, "//"),
        !.

    getUserNameAndDomain(Login) = tuple(Domain, UserName) :-
        _Pos = string::searchChar(Login, '@'),
        try
            NT4_LOGON_NAME = activeDS::translateName(activeDS::ads_NAME_TYPE_USER_PRINCIPAL_NAME, activeDS::ads_NAME_TYPE_NT4, Login),
            [Domain, UserName] = string::split(NT4_LOGON_NAME, @"\"),
            !
        catch _Ex do
            fail
        end try.

    getUserNameAndDomain(Login) = tuple("", Login).

class predicates
    getADUserObjectBySID : (iADsContainer_import Container, string SID) -> iADsUser_import User determ.
    %@short Retrieve the User object from the AD container by its SID
    %@end
    enum_SIDs_1 : (comDomains::comVariant VariantFilter, iEnumVariant_native EnumInterface, string SID) -> iADsUser_import User determ.
    %@short Enumerates objects in the container using iEnumVariant interface
    %@end
    getUserObjectFromEnumVariant : (comDomains::comVariant VariantResult, iEnumVariant_native EnumInterface, string SID) -> iADsUser_import User
        determ.
    %@short Math next object from the enumerator, and return it if SID is matched
    %@end

clauses
    getADUserObjectBySID(Container, SID) = User :-
        IUnknownNewEnum = Container:predicateNewEnum,
        HR1 = IUnknownNewEnum:queryInterface(iEnumVARIANT_native::iid, IUnknownEnumVariant),
        comExceptionCheck::check2(HR1, [namedValue("iid", core::string("iEnumVARIANT_native::iid"))]),
        string::listToArray(["user"], ClassArray, ClassArrayCnt),
        ComVariant = variant::allocateComVariant(),
        HR2 = aDsBuildVarArrayStr(ClassArray, ClassArrayCnt, ComVariant),
        comExceptionCheck::check2(HR2, [namedValue("aDsBuildVarArrayStr", core::string("user"))]),
        Container:filter := variant::toVariant(ComVariant),
        IEnumVARIANTNative = uncheckedConvert(iEnumVARIANT_native, IUnknownEnumVariant),
        _ = IUnknownEnumVariant:release(),
        User = enum_SIDs_1(ComVariant, IEnumVARIANTNative, SID).

    enum_SIDs_1(ComVariant, IEnumVARIANTNative, SID) = User :-
        HResult = IEnumVARIANTNative:next(1, ComVariant, Fetched),
        comExceptionCheck::check2(HResult, [namedValue("IEnumVARIANTNative:next::Fetched", core::unsigned(Fetched))]),
        Fetched > 0,
        !,
        User = getUserObjectFromEnumVariant(ComVariant, IEnumVARIANTNative, SID).

    enum_SIDs_1(ComVariant, IEnumVARIANTNative, _SID) = _ :-
        _ = IEnumVARIANTNative:release(),
        variant::clear(ComVariant, comMemory::release),
        fail.

    getUserObjectFromEnumVariant(ComVariant, _IEnumVARIANTNative, SIDToMatch) = User :-
        comDomains::iDispatch(Disp) = variant::toVariant(ComVariant),
        User = dispatch_User(Disp),
        User:get("objectSid") = comDomains::safeArray(SID),
        PSID = safeArray_api::safeArrayAccessData(SID),
        _ = convertSidToStringSid(PSID, STRSID),
        safeArray_api::safeArrayUnaccessData(SID),
        PSID = safeArray_api::safeArrayAccessData(SID),
        STRSID = SIDToMatch,
        !.

    getUserObjectFromEnumVariant(ComVariant, IEnumVARIANTNative, SID) = User :-
        User = enum_SIDs_1(ComVariant, IEnumVARIANTNative, SID).

class predicates
    connect : (string Path) -> iDispatch IADSObject.
    %@short Connect to the WinNT AD provider
    %@end
    disconnect : (iDispatch IAdsObject).
    %@short Disconnect
    %@end

clauses
    connect(Path) = IDisp :-
        HR = activeDS::adsGetObject("WinNT:", iADsOpenDSObject_native::iid, PUnknown),
        comExceptionCheck::check2(HR, [namedValue("WinNT", core::string("adsGetObject"))]),
        IADS_Unknown = comInterface::new(PUnknown),
        IADS = iADsOpenDSObject_import::newQuery(IADS_Unknown),
        IDisp = IADS:openDSObject(Path, "", "", 1).

    disconnect(IDisp) :-
        _ = IDisp:release().

class predicates
    dispatch_User : (iDispatch) -> iADsUser_import User.
    %@short Cast IDispatch object to User object
    %@end
    dispatch_Container : (iDispatch) -> iADsContainer_import Container.
    %@short Cast IDispatch object to Container object
    %@end

clauses
    dispatch_User(Disp) = User :-
        Result = Disp:queryInterface(iADsUser_native::iid, Unknown),
        comExceptionCheck::check2(Result, [namedValue("iid", core::string("iADsUser_native::iid"))]),
        _ = Disp:release(),
        UserNative = uncheckedConvert(iADsUser_native, Unknown),
        User = iADsUser_import::new(UserNative).

    dispatch_Container(Disp) = Container :-
        Result = Disp:queryInterface(iADsContainer_native::iid, Unknown),
        comExceptionCheck::check2(Result, [namedValue("iid", core::string("iADsContainer_native::iid"))]),
        _ = Disp:release(),
        ContainerNative = uncheckedConvert(iADsContainer_native, Unknown),
        Container = iADsContainer_import::new(ContainerNative).

clauses
    convertSidStringToHex(SIDstr) = HexStr :-
        RC = convertStringSidToSid(SIDstr, PBinSid),
        if b_false = RC then
            GRE = exception::getLastError(),
            exception::raise_nativeCallException("ConvertStringSidToSid", GRE, [namedValue("SID", string(SIDstr))])
        end if,
        Len = getLengthSid(PBinSid),
        BinSidStr = toString(binary::createAtomicFromPointer(PBinSid, Len)),
        memory_api::localFree(PBinSid),
        X1 = string::subString(BinSidStr, 2, Len * 3 - 1),
        X2 = string::replaceAll(X1, ",", ""),
        HexStr = string::concat("0x", X2).

/********************************************
    Native imported functions
********************************************/
class predicates
    logonUser : (string UserName, string Domain, string Password, unsigned LogonType, unsigned LogonProvider, handle Token [out]) -> booleanInt Result
        language apicall.
    aDsBuildVarArrayStr : (pointer ArrayOfStrings, unsigned NumOfElem, comDomains::comVariant) -> core::hResult Hresult language apicall.
    convertSidToStringSid : (pointer PSID, string StringSID [out]) -> booleanInt Result language apicall.
    convertStringSidToSid : (string StringSID, pointer PSID [out]) -> booleanInt Result language apicall.
    getLengthSid : (pointer PSID) -> byteCount Length language apicall.

%getTokenInformation : (handle Token, unsigned TokenInfoClass, pointer PTokenInfo, byteCount TokenInfoLen, byteCount ReturnLen [out]) -> booleanInt Result language apicall.
end implement ntAuth
