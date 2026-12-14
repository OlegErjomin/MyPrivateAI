% Copyright (c) PDC A/S

namespace wwPlatform

implement openID
    open core, pfc\log, appSettings

class facts
    getUserIdByProviderKey : getUserIDbyProviderKey := erroneous.
    base_url : string := erroneous.
    redirect_uri : string := "" [used].

clauses
    init(ODBCConnection, GetUserIDFunc, BaseUrl) :-
        base_url := BaseUrl,
        getUserIDByProviderKey := GetUserIDFunc,
        appSettings::register(ODBCConnection,
            [
                setting("Authentication/REDIRECT_URI", str([default(""), maxlength(1024), apply({ (_, Val) :- redirect_uri := Val })]),
                    layout("authentication", "Authentication",
                        help(twolineelem("OpenID Connect redirect path"),
                            "Path the identity provider returns the user to after sign-in. Used only for providers whose own configuration does not carry a redirect URI, and it must match one registered with the provider.")))
            ]).

clauses
    onSignOn(Request, IDTokenOpt, OidRefreshToken, _AccessToken, ProviderName) = Error :-
        % FED-01. Validation happens here, at the point the local account is resolved, so no caller can
        % reach getUserIdByProviderKey with claims that were never verified. validateIdToken checks the
        % RSA signature against the provider's JWKS and then iss/aud/exp, and raises on any failure.
        %
        % This previously read oAuthToken::decode(IDToken) - which runs jsonObject::fromString over what
        % is a raw JWT, not JSON - and then decodeIdToken, whose validator always succeeded. So the path
        % both threw on well-formed input and trusted whatever it managed to parse.
        if some(IDToken) = IDTokenOpt and IdTokenPayload = openIDConnect::validateIdToken(ProviderName, IDToken) and
            some(EMail) = IdTokenPayload:email
        then
            ODBCConnection = dbManagement::getODBCConnection(),
            try
                UserID = getUserIdByProviderKey(ODBCConnection, Email),
                if RefreshToken = cookie::tryGetAuthToken(Request) and
                    UserID = sessionStore::tryGetUserIdForRefreshToken(ODBCConnection, RefreshToken)
                then
                else
                    %SessionID = if some(Nonce) = IDToken:nonce then Nonce else "<NOT SET>" end if,
                    tuple(Token, ExpiresIn) = sessionStore::createOidSession(ODBCConnection, UserID, ProviderName, IDToken, OidRefreshToken),
                    % Add token cookie
                    httpUtility::uri(Scheme, _Server, _Url_Path, _Query) = httpUtility::uriParse(base_Url),
                    cookie::addAuthCookie(Request,
                        [
                            tuple(Token, ExpiresIn, toBoolean(string::hasPrefixIgnoreCase(Scheme, "https", _)), true, true,
                                authTokenProperties::authCookieName, authTokenProperties::authCookiePath)
                        ])
                end if,
                Error = none
            catch TraceId do
                if exception::isDefiniteUserError(TraceId) and ErrorMessage = exceptionDump::tryGetUserMessage(TraceId) then
                    Message = ErrorMessage
                else
                    Message = "Authentication Failed"
                end if,
                Error = some(Message)
            finally
                ODBCConnection:disconnect()
            end try
        else
            Message = "There is no NameID assertion in IDToken payload",
            log::write(log::warn, Message),
            Error = some(Message)
            %exception::raise_definiteUser(Message)
        end if.

    onLogout(Request, RefreshToken) :-
        %internalUserStore:removeKey(RefreshToken),
        ODBCConnection = dbManagement::getODBCConnection(),
        try
            sessionStore::deleteSessionByRefreshToken(ODBCConnection, RefreshToken)
        finally
            ODBCConnection:disconnect()
        end try,
        % Remove token cookie
        cookie::deleteAuthCookie(Request, RefreshToken).

% Check that the token is alredy known by userStore.
% It is needed to refresh SAML session after program restart
/*
clauses
    tryGetSessionObject(Token) = internalUserStore:tryGet(Token).

clauses
    tryGetIdTokenByProviderKey(Key) = IDToken :-
        IDToken =
            list::tryGetMemberEq(
                { (Test, T) :-
                    T:email = some(Email),
                    string::toLowerCase(Test) = string::toLowerCase(EMail)
                },
                Key, [ Token || tuple(_Nonce, Token, _RefreshToken, _AccessToken, _ProviderName) = internalUserStore:getValue_nd() ]).

*/
%==========================================================
% State handling
%==========================================================
clauses
    encodeState(Obj) = Obj:asBase64Uri().

clauses
    decodeState(String) = jsonObject::fromBase64(String).

clauses
    expandState_string(InitialState, FieldName, StringValue) = Obj :-
        Obj = InitialState:isSome() otherwise jsonObject::new(),
        Obj:set_string(FieldName, StringValue).

end implement openID
