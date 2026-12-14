% Copyright PDC

namespace wwPlatform

implement adAuth
    open core

facts
    ldapServer : string.
    ldapPath : string.
    ldapUser : string.
    ldapPassword : string.

/************************************************************
    Public Methods
************************************************************/
clauses
    new(_Name, LDAPServer, LDAPPath, UserName, Password) :-
        ldapServer := LDAPServer,
        ldapPath := LDAPPath,
        ldapUser := UserName,
        ldapPassword := Password.

clauses
    validateUser(UserName, Password) :-
        CN = getCommonNameByUPN(UserName),
        HR = activeDS::adsGetObject("LDAP:", iADsOpenDSObject_native::iid, PUnknown),
        comExceptionCheck::check2(HR, [namedValue("ADS", core::string("adsGetObject"))]),
        IADS_Unknown = comInterface::new(PUnknown),
        IADS = iADsOpenDSObject_import::newQuery(IADS_Unknown),
        Path = string::format("%sCN=%s,%s", ldapServer, CN, ldapPath),
        try
            % Try to bind user to its own AD record
            IDisp = IADS:openDSObject(Path, UserName, Password, 1),
            uncheckedConvert(pointer, IDisp) <> null
        catch TraceID do
            exceptionDump::dumpToStdOutput(TraceID),
            fail
        finally
            IADS:release()
        end try.

clauses
    getUserByLogin(Login) = User :-
        GUID = getUserGUID(Login),
        GUID1 = string::replaceAll(GUID, "{", ""),
        GUID2 = string::replaceAll(GUID1, "}", ""),
        User = getUserByProviderKey(GUID2).

clauses
    getUserByProviderKey(GUID) = User :-
        Path = getLDAPGUIDPath(GUID),
        DSObject = connect(Path),
        try
            ADSUser = dispatch_User(DSObject),
            User = user::new(),
            User:displayName := ADSUser:fullName,
            User:eMail := ADSUser:emailAddress,
            User:isLockedOut := ADSUser:isAccountLocked,
            comDomains::string(UPN) = ADSUser:get("userPrincipalName"),
            User:providerKey = GUID,
            User:login := UPN
        finally
            disconnect(DSObject)
        end try.

/****************************************************************
    Private predicates
****************************************************************/
predicates
    getLDAPContainerPath : () -> string.
    %@short Returns the full path to the LDAP container
    %@end
clauses
    getLDAPContainerPath() = string::concat(ldapServer, ldapPath).

predicates
    getLDAPGUIDPath : (string GUID) -> string.
    %@short Reurns the path to the object specified by its GUID
    %@end
clauses
    getLDAPGUIDPath(GUID) = string::format("%s<GUID=%s>", ldapServer, GUID).

predicates
    connect : (string Path) -> iDispatch IADSObject.
    %@short Connect to the LDAP AD provider
    %@end

class predicates
    disconnect : (iDispatch IAdsObject).
    %@short Disconnect
    %@end
clauses
    connect(Path) = IDisp :-
        HR = activeDS::adsGetObject("LDAP:", iADsOpenDSObject_native::iid, PUnknown),
        comExceptionCheck::check2(HR, [namedValue("ADS", core::string("adsGetObject"))]),
        IADS_Unknown = comInterface::new(PUnknown),
        IADS = iADsOpenDSObject_import::newQuery(IADS_Unknown),
        IDisp = IADS:openDSObject(Path, ldapUser, ldapPassword, 1).

    disconnect(IDisp) :-
        _ = IDisp:release().

predicates
    getUserGUID : (string LoginName) -> string Guid determ.
    % @short Translates User NT4 name or UPN into GUID
    % @end
clauses
    getUserGuid(LoginName) = GUID :-
        _Pos = string::searchChar(LoginName, '@'),
        !,
        try
            GUID =
                activeDS::translateName(activeDS::ads_NAME_TYPE_USER_PRINCIPAL_NAME, activeDS::ads_NAME_TYPE_GUID, LoginName, ldapUser, ldapPassword)
        catch _Ex do
            fail
        end try.

    getUserGuid(LoginName) = GUID :-
        _Pos = string::searchChar(LoginName, '\\'),
        !,
        try
            GUID = activeDS::translateName(activeDS::ads_NAME_TYPE_NT4, activeDS::ads_NAME_TYPE_GUID, LoginName, ldapUser, ldapPassword)
        catch _Ex do
            fail
        end try.

    getUserGuid(LoginName) = GUID :-
        _Pos = string::searchChar(LoginName, '/'),
        LoginName2 = string::replaceAll(LoginName, "/", @"\"),
        !,
        try
            GUID = activeDS::translateName(activeDS::ads_NAME_TYPE_NT4, activeDS::ads_NAME_TYPE_GUID, LoginName2, ldapUser, ldapPassword)
        catch _Ex do
            fail
        end try.

predicates
    getCommonNameByUPN : (string UPN) -> string CN determ.
    %@short Enumerates the container and tries to find the user with specified UPN
    % return Common Name (CN)
    %@end
clauses
    getCommonNameByUPN(UPN) = CN :-
        Path = getLDAPContainerPath(),
        DSObject = connect(Path),
        try
            Container = dispatch_Container(DSObject),
            ADUser = getADUserObjectByUPN(Container, UPN),
            comDomains::string(CN) = ADUser:get("cn")
        catch _ do
            fail
        finally
            disconnect(DSObject)
        end try.

class predicates
    getADUserObjectByUPN : (iADsContainer_import Container, string UPN) -> iADsUser_import User determ.
    %@short Retrieve the User object from the AD container by its SID
    %@end
    enum_UPNs_1 : (comDomains::comVariant VariantFilter, iEnumVariant_native EnumInterface, string UPN) -> iADsUser_import User determ.
    %@short Enumerates objects in the container using iEnumVariant interface
    %@end
    getUserObjectFromEnumVariant : (comDomains::comVariant VariantResult, iEnumVariant_native EnumInterface, string UPN) -> iADsUser_import User
        determ.
    %@short Math next object from the enumerator, and return it if SID is matched
    %@end

clauses
    getADUserObjectByUPN(Container, UPN) = User :-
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
        User = enum_UPNs_1(ComVariant, IEnumVARIANTNative, UPN).

    enum_UPNs_1(ComVariant, IEnumVARIANTNative, UPN) = User :-
        HResult = IEnumVARIANTNative:next(1, ComVariant, Fetched),
        comExceptionCheck::check2(HResult, [namedValue("IEnumVARIANTNative:next::Fetched", core::unsigned(Fetched))]),
        Fetched > 0,
        !,
        User = getUserObjectFromEnumVariant(ComVariant, IEnumVARIANTNative, UPN).

    enum_UPNs_1(ComVariant, IEnumVARIANTNative, _UPN) = _ :-
        _ = IEnumVARIANTNative:release(),
        variant::clear(ComVariant, comMemory::release),
        fail.

    getUserObjectFromEnumVariant(ComVariant, _IEnumVARIANTNative, UPNToMatch) = User :-
        comDomains::iDispatch(Disp) = variant::toVariant(ComVariant),
        User = dispatch_User(Disp),
        User:get("userPrincipalName") = comDomains::string(UPN),
        UPN = UPNToMatch,
        !.

    getUserObjectFromEnumVariant(ComVariant, IEnumVARIANTNative, UPN) = User :-
        User = enum_UPNs_1(ComVariant, IEnumVARIANTNative, UPN).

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

/***************************************************************
    Externally resolved native function
***************************************************************/
class predicates
    aDsBuildVarArrayStr : (pointer ArrayOfStrings, unsigned NumOfElem, comDomains::comVariant) -> core::hResult Hresult language apicall.

end implement adAuth
