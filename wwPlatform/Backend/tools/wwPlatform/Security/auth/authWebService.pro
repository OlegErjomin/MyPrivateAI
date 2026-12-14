% Copyright PDC

namespace wwPlatform

implement authWebService
    open core, json, methodContext

class facts
    userStore : userStore := erroneous.

clauses
    init(Service, UserManager) :-
        userStore := UserManager,
        Service:setProc_name("auth_Login", auth_Login),
        Service:setProc_name("auth_LoginTest", auth_LoginTest),
        Service:setProc_name("auth_Logout", auth_Logout),
        Service:setProc_name("auth_GetAccessToken", auth_GetAccessToken),
        Service:setProc_name("auth_Unauthorized", auth_Unauthorized),
        Service:setProc_name("auth_ResetPassword", auth_ResetPassword),
        Service:setProc_name("auth_SetPasswordNewUser", auth_SetPasswordNewUser),
        Service:setProc_name("auth_RecoverPassword", auth_RecoverPassword),
        Service:setProc_name("auth_GetPasswordRequirements", auth_GetPasswordRequirements),
        Service:setProc_name("getThemeDefault", getThemeDefault),
        Service:setProc_Name("getTableCounters", getTableCounters),
        Service:setProc_name("auth_GetOpenIDProviders", auth_GetOpenIDProviders),
        Service:setProc_name("auth_ApproveDevice", auth_ApproveDevice).

%=====================================================================================================
%METHOD: auth_RecoverPassword(Email:string)   // dependent on application strategy send mail with current PW - or with possibility to let user specify new PW
%=====================================================================================================
class predicates
    auth_RecoverPassword : wwMethod.
clauses
    auth_RecoverPassword(Context, ArgMap) = n :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = -1,
        Email = ArgMap:get_string("Email"),
        userStore:recoverPasswordFromEmail(ODBCConnection, Email, CurrentUser).

%=====================================================================================================
%METHOD: auth_Login(login:string, password:string) : {userid:integer, displayName:string, userToken:string, expiresIn:integer}
%=====================================================================================================
class predicates
    auth_Login : wwMethod.
clauses
    auth_Login(Context, Argmap) = o(MethodResult) :-
        ODBCConnection = Context:odbcConnection,
        Login = ArgMap:get_string("login"),
        Password = ArgMap:get_string("password"),
        if tuple(UserID, DisplayName) = userStore:tryValidateUser(Context, ODBCConnection, Login, PassWord) then
            User = userStore:getUserById(ODBCConnection, UserID),
            Fingerprint = ArgMap:get_string_default("fingerprint", ""),
            InternalBrowser = ArgMap:get_boolean_default("internal", false),
            DevName = ArgMap:get_string_default("devname", toString(UserID)),
            SameOrigin = ArgMap:get_boolean_default("sameOrigin", false),
            RememberMe = ArgMap:get_boolean_default("rememberMe", true),
            NewDevice = userStore:isNewDevice(ODBCConnection, Fingerprint, UserID, DevName, InternalBrowser),
            tuple(RefreshToken, RefreshExpiresIn) = sessionStore::createLocalSession(ODBCConnection, UserID, RememberMe),
            tuple(AccessToken, ExpiresIn) = sessionStore::createAccessToken(ODBCConnection, UserID, RefreshToken),
            MethodResult = jsonObject::new(),
            MethodResult:set_integer("userid", UserID),
            MethodResult:set_string("displayName", User:displayName),
            if some(Picture) = User:picture then
                MethodResult:set_string("picture", Picture)
            end if,
            MethodResult:set_string("accessToken", AccessToken),
            MethodResult:set_integer("expiresIn", convert(integer, ExpiresIn)),
            MethodResult:set_boolean("newDevice", NewDevice),
            %if true = SameOrigin then
            httpUtility::uri(Scheme, _Server, _Url_Path, _Query) = httpUtility::uriParse(Context:headers:tryGet(http::header_referer) otherwise ""),
            CookieExpiresIn = if true = RememberMe then RefreshExpiresIn else 0 end if,
            cookie::addAuthCookie(Context,
                [
                    tuple(RefreshToken, CookieExpiresIn, toBoolean(string::hasPrefixIgnoreCase(Scheme, "https", _)), true, SameOrigin,
                        authTokenProperties::authCookieName, authTokenProperties::authCookiePath)
                ])
            %end if
        elseif UserID = userStore:tryGetUserByLogin(ODBCConnection, Login) and "" = userStore:getPassWord(ODBCConnection, UserID, -1, false) then
            serviceexception::userError("Password is reset. Create new password (click on Forgot Password? link)")
        else
            serviceexception::userError("Login Failed: ", Login)
        end if,
        wSHomeDir::createIfNotExist(ODBCConnection, UserID, DisplayName, 0, UserID).

%=====================================================================================================
%METHOD: auth_LoginTest(login:string, password:string) : {userid:integer, displayName:string, refreshToken:string, expiresIn:integer}
%
% For test purposes only. Returns refresh token
%=====================================================================================================
class predicates
    auth_LoginTest : wwMethod.
clauses
    auth_LoginTest(Context, Argmap) = o(MethodResult) :-
        ODBCConnection = Context:odbcConnection,
        Login = ArgMap:get_string("login"),
        Password = ArgMap:get_string("password"),
        if tuple(UserID, DisplayName) = userStore:tryValidateUser(Context, ODBCConnection, Login, PassWord) then
            User = userStore:getUserById(ODBCConnection, UserID),
            tuple(RefreshToken, RefreshExpiresIn) = sessionStore::createLocalSession(ODBCConnection, UserID, true),
            MethodResult = jsonObject::new(),
            MethodResult:set_integer("userid", UserID),
            MethodResult:set_string("displayName", User:displayName),
            if some(Picture) = User:picture then
                MethodResult:set_string("picture", Picture)
            end if,
            MethodResult:set_string("refreshToken", RefreshToken),
            MethodResult:set_integer("expiresIn", convert(integer, RefreshExpiresIn))
        elseif UserID = userStore:tryGetUserByLogin(ODBCConnection, Login) and "" = userStore:getPassWord(ODBCConnection, UserID, -1, false) then
            serviceexception::userError("Password is reset. Create new password (click on Forgot Password? link)")
        else
            serviceexception::userError("Login Failed: ", Login)
        end if,
        wSHomeDir::createIfNotExist(ODBCConnection, UserID, DisplayName, 0, UserID).

%=====================================================================================================
%METHOD: auth_Logout(token:string)   // Terminates the usertoken
%=====================================================================================================
class predicates
    auth_Logout : wwMethod.
clauses
    auth_Logout(Context, _ArgMap) = Ret :-
        ODBCConnection = Context:odbcConnection,
        if RefreshToken = cookie::tryGetAuthToken(Context) and ClientAction = userStore:tryLogoutUser(Context, RefreshToken) then
            % Drop RefreshToken from Cookie immediatelly,
            % otherwise, it will be rotated in auth_GetAccessToken, and session will survive.
            cookie::deleteAuthCookie(Context, RefreshToken),
            sessionStore::deleteSessionByRefreshToken(ODBCConnection, RefreshToken),
            if ClientAction = userStore::redirect(Location) then
                MethodResult = jsonObject::new(),
                MethodResult:set_string("redirect", Location),
                Ret = o(MethodResult)
            else
                Ret = n
            end if
        else
            Ret = n
        end if.

%=====================================================================================================
%METHOD: auth_GetUserToken()   // Returns the usertoken (accessToken) and refreshToken.
%        Works with SameOrigin application only
%=====================================================================================================
class predicates
    auth_GetAccessToken : wwMethod.
clauses
    auth_GetAccessToken(Context, ArgMap) = Ret :-
        if RefreshToken = cookie::tryGetAuthToken(Context) then
            ODBCConnection = Context:odbcConnection,
            % One classification decides the outcome, so the three cases cannot drift apart. See
            % sessionStore::classifyRefreshToken - on replayed it has ALREADY revoked the session.
            Status = sessionStore::classifyRefreshToken(ODBCConnection, RefreshToken),
            if Status = sessionStore::current(UserID, SessionID) then
                MethodResult = jsonObject::new(),
                tuple(AccessToken, _Exp) = sessionStore::createAccessTokenForSession(UserID, SessionID),
                sessionStore::updateLastUsage(ODBCConnection, RefreshToken),
                tuple(NewRefreshToken, ExpiresInSec) = sessionStore::rotateRefreshToken(ODBCConnection, RefreshToken),
                httpUtility::uri(Scheme, _Server, _Url_Path, _Query) =
                    httpUtility::uriParse(Context:headers:tryGet(http::header_referer) otherwise ""),
                SameOrigin = ArgMap:get_boolean_default("sameOrigin", false),
                cookie::addAuthCookie(Context,
                    [
                        tuple(NewRefreshToken, ExpiresInSec, toBoolean(string::hasPrefixIgnoreCase(Scheme, "https", _)), true, SameOrigin,
                            authTokenProperties::authCookieName, authTokenProperties::authCookiePath)
                    ]),
                MethodResult:set_string("accessToken", AccessToken),
                Ret = o(MethodResult)
            elseif Status = sessionStore::withinGrace(GraceUserID, GraceSessionID) then
                % Specification, "Race condition handling": return a valid access token and do not rotate
                % again. The cookie is deliberately left untouched - the request that won the race has
                % already installed the successor secret, and writing here would replace it with this
                % stale one, which would then itself be detected as a replay.
                GraceResult = jsonObject::new(),
                tuple(GraceAccessToken, _GraceExp) = sessionStore::createAccessTokenForSession(GraceUserID, GraceSessionID),
                GraceResult:set_string("accessToken", GraceAccessToken),
                Ret = o(GraceResult)
            elseif Status = sessionStore::replayed then
                % Theft response. The session is already gone; clear the cookie so the client stops
                % presenting a dead secret on every subsequent call.
                Ret = n,
                cookie::deleteAuthCookie(Context, RefreshToken)
            else
                % Unknown, or a session that had expired - classifyRefreshToken has already removed the
                % latter. No delete is issued here on purpose: this branch is reachable with any string
                % at all, and a database write plus a cross-server cache invalidation must not be
                % something an unauthenticated caller can trigger at will.
                Ret = n,
                cookie::deleteAuthCookie(Context, RefreshToken)
            end if
        else
            Ret = n
        end if.

%=====================================================================================================
%METHOD: auth_Unauthorized()   // Drops user token from the cookie. Works with SameOrigin application only
%=====================================================================================================
class predicates
    auth_Unauthorized : wwMethod.
clauses
    auth_Unauthorized(Context, _ArgMap) = n :-
        cookie::deleteAuthCookie(Context, "").

%=====================================================================================================
%METHOD: auth_ResetPassword(Email:string, Token:string, NewPassWord:string)
%=====================================================================================================
class predicates
    auth_ResetPassword : wwMethod.
clauses
    auth_ResetPassword(Context, ArgMap) = n :-
        ODBCConnection = Context:odbcConnection,
        Email = ArgMap:get_string("Email"),
        Token = ArgMap:get_string("Token"),
        NewPassword = ArgMap:get_string("NewPassword"),
        userStore:resetPassword(ODBCConnection, Email, Token, NewPassword).

%=====================================================================================================
%METHOD: auth_SetPasswordNewUser(Email:string, Token:string, NewPassWord:string)
%=====================================================================================================
class predicates
    auth_SetPasswordNewUser : wwMethod.
clauses
    auth_SetPasswordNewUser(Context, ArgMap) = n :-
        ODBCConnection = Context:odbcConnection,
        Email = ArgMap:get_string("Email"),
        Token = ArgMap:get_string("Token"),
        NewPassword = ArgMap:get_string("NewPassword"),
        userStore:setPasswordNewUser(ODBCConnection, Email, Token, NewPassword).

%=====================================================================================================
%METHOD: auth_GetPasswordRequirements() -> {pwdLen: number, mustHaveMixedLetterCase: bool, mustConatinLettersAndDigits: bool
%=====================================================================================================
class predicates
    auth_GetPasswordRequirements : wwMethod.
clauses
    auth_GetPasswordRequirements(_Context, _ArgMap) = o(Settings) :-
        Settings = jsonObject::new(),
        Settings:set_integer("minLength", toTerm(appSettings::getKeyValue("Authentication/PWMinLength"))),
        Settings:set_boolean("mustHaveMixedLetterCase", toTerm(appSettings::getKeyValue("Authentication/PWMustHaveMixedLetterCase"))),
        Settings:set_boolean("mustContainLettersAndDigits", toTerm(appSettings::getKeyValue("Authentication/PWMustHaveNumbersAndLetters"))).

%=====================================================================================================
%METHOD: getThemeDefault
% Called unauthorised
%=====================================================================================================
class predicates
    getThemeDefault : wwMethod.
clauses
    getThemeDefault(_Context, _ArgMap) = s(appSettings::getKeyValue("theme/default")).

%=====================================================================================================
%METHOD: geetTableCounters() -> {table: string, counter:number}*
% Called unauthorised
%=====================================================================================================
class predicates
    getTableCounters : wwMethod.
clauses
    getTableCounters(Context, _ArgMap) = a(JSONObjects) :-
        TableCounters = tableDispatcher::getTableCounters(Context:odbcConnection),
        JSONObjects =
            [ o(JsonTC) ||
                tuple(TableName, Counter) in TableCounters,
                JsonTC = jsonObject::new(),
                JsonTC:set_string("table", TableName),
                JsonTC:set_integer("counter", Counter)
            ].

%=====================================================================================================
%METHOD: auth_ApproveDevice("fingerprint":string, "token":string)
%=====================================================================================================
class predicates
    auth_ApproveDevice : wwMethod.
clauses
    auth_ApproveDevice(Context, ArgMap) = n :-
        ODBCConnection = Context:odbcConnection,
        Fingerprint = ArgMap:get_string("fingerprint"),
        Token = ArgMap:get_string("token"),
        dbUtils::transaction(ODBCConnection, {  :- userStore:approveDevice(ODBCConnection, Fingerprint, Token) }).

%=====================================================================================================================
%METHOD: auth_GetOpenIDProviders() -> {providers: [{name: string, icon: string, description: string, config: {...}}]}
%=====================================================================================================================
class predicates
    auth_GetOpenIDProviders : wwMethod.
clauses
    auth_GetOpenIDProviders(_Context, _ArgMap) = RetVal :-
        try
            if Config = userStore:tryGetOpenIDConfig() then
                RetVal = Config
            else
                RetVal = n
            end if
        catch _ do
            RetVal = n
        end try.

end implement authWebService
