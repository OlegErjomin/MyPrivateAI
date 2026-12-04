% Copyright PDC

namespace wwPlatform

implement samlAuth
    open core, appSettings, pfc\log

class facts
    defaultDomain : string := "".
    defaultContainer : string := "".
    allowImportUsersFromAD : boolean := true.

class facts
    nameIdTransform : nameIdTransform := erroneous.
    getUserIdByProviderKey : getUserIDbyProviderKey := erroneous.

class facts
    internalUserStore : mapM{string Token, tuple{string SessionID, tuple{string NameIDFormat, string NameID}}} :=
        mapM_redBlack_cas{string, tuple{string, tuple{string, string}}}::new().

clauses
    init(ODBCConnection, NameIdTransform, GetUserIDFunc) :-
        nameIdTransform := NameIdTransform,
        getUserIdByProviderKey := GetUserIDFunc,
        appSettings::register(ODBCConnection,
            [
                setting("Authentication/AD_ALLOW_IMPORT_USERS", bool([default(false), apply({ (_, Val) :- allowImportUsersFromAD := Val })]),
                    layout("authentication", "Authentication",
                        help(onelineelem("Allow importing users from Active Directory"),
                            "Lets an administrator look up and import accounts from Active Directory instead of creating them by hand. Needs the domain and container below."))),
                setting("Authentication/AD_DEFAULT_DOMAIN", str([default(""), maxlength(255), apply({ (_, Val) :- defaultDomain := Val })]),
                    layout("authentication", "Authentication",
                        help(inlineelem("Active Directory domain", 200, ""),
                            "Domain searched when importing users, for example pdc.xx. Leave empty if user import is not used."))),
                setting("Authentication/AD_DEFAULT_CONTAINER", str([default(""), maxlength(255), apply({ (_, Val) :- defaultContainer := Val })]),
                    layout("authentication", "Authentication",
                        help(inlineelem("Active Directory container", 200, ""),
                            "Organisational unit the import starts from, for example OU=Employees,OU=PDC. Leave empty to search the whole domain.")))
            ]).

clauses
    onSignOn(Request, Assertions, EntityID) :-
        if [NameIDFormat, NameID | _] = Assertions:tryGet("NameID") then
            ProviderKey = nameIdTransform(NameID),
            LoggedinSubject = tuple(NameIDFormat, NameID),
            ODBCConnection = dbManagement::getODBCConnection(),
            try
                UserID = getUserIdByProviderKey(ODBCConnection, ProviderKey),
                SessionID = if [H | _] = Assertions:tryGet("SessionID") then H else "<NOT SET>" end if,
                tuple(Token, ExpiresIn) = sessionStore::createSamlSession(ODBCConnection, UserID, EntityID, SessionID, NameIDFormat, NameID),
                internalUserStore:set(Token, tuple(SessionID, LoggedinSubject)),
                % Add token cookie. SAML always use HTTPS, so the Cookie must be Secure
                cookie::addAuthCookie(Request,
                    [tuple(Token, ExpiresIn, true, true, true, authTokenProperties::authCookieName, authTokenProperties::authCookiePath)])
            finally
                ODBCConnection:disconnect()
            end try
        else
            AssertionDumpList =
                [ A ||
                    Key = Assertions:getKey_nd(),
                    A = string::format("%=%", Key, Assertions:get_default(Key, ["<undefined>"]))
                ],
            Message = string::format("There is no NameID assertion in SignOn Request:\n%", string::concatWithDelimiter(AssertionDumpList, "\n")),
            log::write(log::warn, Message),
            exception::raise_definiteUser(Message)
        end if.

% Check that the token is alredy known by userStore.
% It is needed to refresh SAML session after program restart
clauses
    tryGetSessionObject(Token) = internalUserStore:tryGet(Token).

class facts
    logoutRequests : (string RequetsID, string Token).

clauses
    onLogout(Request, Assertions) :-
        if RequestIDs = Assertions:tryGet("inResponseTo") then
            ODBCConnection = dbManagement::getODBCConnection(),
            try
                foreach RequestID = list::getMember_nd(RequestIDs) do
                    if logoutRequests(RequestID, Token) then
                        cookie::deleteAuthCookie(Request, Token),
                        sessionStore::deleteSessionByRefreshToken(ODBCConnection, Token)
                    end if
                end foreach
            finally
                ODBCConnection:disconnect()
            end try
        end if.

    assertLogoutRequest(RequestID, Token) :-
        if not(logoutRequests(RequestID, _)) then
            assert(logoutRequests(RequestID, Token))
        end if.

end implement samlAuth
