% Copyright (c) PDC A/S

namespace wwPlatform

implement sessionStore
    open core, appSettings, pfc\log, ww_dataModelConstants, bCrypt_api

domains
    sessionRecord =
        session(
            integer SessionID,
            integer UserId,
            integer AuthSourceType,
            optional{string} AuthSourceId,
            optional{string} SamlSessionIndex,
            optional{string} SamlSubject,
            optional{string} OidTokens,
            optional{string} PrevRefreshToken,
            gmtTimeValue IssuedAt,
            gmtTimeValue LastUsedAt,
            gmtTimeValue ExpiresAt,
            gmtTimeValue IdleExpiresAt,
            optional{gmtTimeValue} PrevExpiresA).

constants
    hundredNanosecs = 10 ^ 7.
    % Specification, "Race condition handling": allow a short "previous secret" grace window, so that a
    % refresh already in flight when a concurrent one rotated the secret still succeeds instead of being
    % mistaken for a replay. Long enough to cover a multi-tab race, short enough that a captured secret
    % is worthless almost immediately. Promote to an appSettings entry if a deployment needs to tune it.
    refreshTokenGraceInSeconds = 30.
    refreshTokenGraceInHundredthNanoSecs = refreshTokenGraceInSeconds * hundredNanosecs.

class facts
    baseUrl : string := "".
    access_expireTimeInSeconds : unsigned := 0.
    refresh_expireTimeInSeconds : unsigned := 0.
    refresh_expireTimeInHundredthNanoSecs : unsigned64 := 0.
    idle_TimeoutInSeconds : unsigned := 0.
    idle_TimeoutInSecondsInHundredthNanoSecs : unsigned64 := 0.
    allowAnonymousAccess : boolean := false.
    userstore : userstore := erroneous.
    howOftenToCheckForExpiredSessionsInSQL : unsigned64 := hundredNanosecs * 60 * 60.

class facts
    session_cache : mapM{string RefreshToken, sessionRecord SessionRecord} := mapM_redBlack_cas::new().
%=====================================================================================================
% Initialize
%=====================================================================================================

clauses
    initialize(ODBCConnection, AccessTokenExpireTime, RefreshTokenExpireTime, IdleTimeout, UserStore, BaseUrl) :-
        log::write(log::debug, "Init SessionStore"),
        userstore := UserStore,
        baseUrl := BaseUrl,
        access_expireTimeInSeconds := AccessTokenExpireTime,
        refresh_expireTimeInSeconds := RefreshTokenExpireTime,
        refresh_expireTimeInHundredthNanoSecs := RefreshTokenExpireTime * hundredNanosecs,
        tableDispatcher::addListener(ODBCConnection, ww_dataModelConstants::systable_wwSessionStore, clearCache),
        appSettings::register(ODBCConnection,
            [
                setting("Authentication/UserTokenLifeTime",
                    unsignedInt([default(AccessTokenExpireTime), min(60), max(20 * 60), apply({ (_, Val) :- access_expireTimeInSeconds := Val })]),
                    layout("UserToken", "Sign-in and sessions",
                        help(inlineelem("Security token renewal interval (seconds)", 200, ""),
                            "How often the browser silently renews its short-lived security token. Users never see it happen; a lower value only adds background requests. Must be well below the inactivity timeout. 60 to 1200 seconds; default 900, which is 15 minutes."))),
                setting("Authentication/RefreshTokenLifeTime",
                    unsignedInt(
                        [
                            default(RefreshTokenExpireTime),
                            min(60),
                            max(180 * 24 * 60 * 60),
                            apply(
                                { (_, Val) :-
                                    refresh_expireTimeInSeconds := Val,
                                    refresh_expireTimeInHundredthNanoSecs := Val * hundredNanosecs
                                })
                        ]),
                    layout("UserToken", "Sign-in and sessions",
                        help(inlineelem("Maximum sign-in duration (seconds)", 200, ""),
                            "Hard limit on a single sign-in. When it is reached the user must enter credentials again, even if they have been working the whole time. It is also how long Remember me keeps the browser signed in after it is closed. 60 to 15552000 seconds; default 7776000, which is 90 days."))),
                setting("Authentication/IdleTimeout",
                    unsignedInt(
                        [
                            default(IdleTimeout),
                            min(60),
                            max(30 * 24 * 60 * 60),
                            apply(
                                { (_, Val) :-
                                    idle_TimeoutInSeconds := Val,
                                    idle_TimeoutInSecondsInHundredthNanoSecs := Val * hundredNanosecs
                                })
                        ]),
                    layout("UserToken", "Sign-in and sessions",
                        help(inlineelem("Sign out after inactivity (seconds)", 200, ""),
                            "A user who does not use the site for this long must sign in again. The clock resets each time the browser renews its security token, so keep this well above the renewal interval. Set it at or above the maximum sign-in duration and it has no effect. 60 to 2592000 seconds; default 604800, which is 7 days."))),
                setting("Authentication/AllowAnonymousAccess",
                    bool(
                        [
                            default(false),
                            apply(
                                { (ODBCConnectionOnSet, Val) :-
                                    allowAnonymousAccess := Val,
                                    if Val = false then
                                        onCheckDropAnnonymousAccess(ODBCConnectionOnSet)
                                    end if
                                })
                        ]),
                    layout("authentication", "Authentication",
                        help(onelineelem("Allow access without signing in"),
                            "Issues an anonymous token to the landing page so parts of the site can be used without credentials. Turning it off also drops the anonymous account's access.")))
            ]),
        tableDispatcher::addListener(ODBCConnection, ww_dataModelConstants::systable_wwUsers, clearCache),
        UserStore:addUserDeleteListener(onUserDelete).

constants
    sql_CreateLocalSession =
        @"INSERT INTO wwSessionStore (userId, authSourceType, refreshToken, issuedAt, lastUsedAt, expiresAt, idleExpiresAt) VALUES (?,0,?,?,?,?,?)".
    sql_CreateSAMLSession =
        @"INSERT INTO wwSessionStore (userId, authSourceType, refreshToken, authSourceId, samlSessionIndex, samlSubject, issuedAt, lastUsedAt, expiresAt, idleExpiresAt) VALUES (?,1,?,?,?,?,?,?,?,?)".
    sql_CreateOIDSession =
        @"INSERT INTO wwSessionStore (userId, authSourceType, refreshToken, authSourceId, oidTokens, issuedAt, lastUsedAt, expiresAt, idleExpiresAt) VALUES (?,2,?,?,?,?,?,?,?)".

clauses
    createLocalSession(ODBCConnection, UserID, RememberMe) = tuple(RefreshToken, ExpiresInSec) :-
        tuple(RefreshToken, RefreshTokenHash) = createRefreshToken(RememberMe),
        ExpiresInSec = refresh_expireTimeInSeconds,
        Now = time::getCurrentGmtTimeValue(),
        tuple(ExpiresAt, IdleExpiresAt) = getExpirations(Now),
        ODBCConnection:timeFormatter := timeFormatter::new_UTC(),
        ODBCConnection:execCommand(sql_CreateLocalSession,
            [integer(UserId), string(RefreshTokenHash), gmtTimeValue(Now), gmtTimeValue(Now), gmtTimeValue(ExpiresAt), gmtTimeValue(IdleExpiresAt)]),
        if Session = tryGetSession(ODBCConnection, RefreshToken) then
            session_cache:set(RefreshTokenHash, Session)
        end if.

clauses
    createSamlSession(OdbcConnection, UserID, EntityID, SessionId, NameIdFormat, NameId) = tuple(RefreshToken, ExpiresInSec) :-
        tuple(RefreshToken, RefreshTokenHash) = createRefreshToken(true),
        ExpiresInSec = refresh_expireTimeInSeconds,
        Now = time::getCurrentGmtTimeValue(),
        tuple(ExpiresAt, IdleExpiresAt) = getExpirations(Now),
        ODBCConnection:timeFormatter := timeFormatter::new_UTC(),
        SamlSubject = jsonObject::new(),
        SamlSubject:set_string("nameIdFormat", NameIdFormat),
        SamlSubject:set_string("nameId", NameId),
        ODBCConnection:execCommand(sql_CreateSAMLSession,
            [
                integer(UserId),
                string(RefreshTokenHash),
                string(EntityID),
                string(SessionID),
                string(SamlSubject:asString()),
                gmtTimeValue(Now),
                gmtTimeValue(Now),
                gmtTimeValue(ExpiresAt),
                gmtTimeValue(IdleExpiresAt)
            ]),
        if Session = tryGetSession(ODBCConnection, RefreshToken) then
            session_cache:set(RefreshTokenHash, Session)
        end if.

clauses
    createOidSession(OdbcConnection, UserID, Issuer, IdToken, OidRefreshTokenOpt) = tuple(RefreshToken, ExpiresInSec) :-
        tuple(RefreshToken, RefreshTokenHash) = createRefreshToken(true),
        ExpiresInSec = refresh_expireTimeInSeconds,
        Now = time::getCurrentGmtTimeValue(),
        tuple(ExpiresAt, IdleExpiresAt) = getExpirations(Now),
        ODBCConnection:timeFormatter := timeFormatter::new_UTC(),
        Json = jsonObject::new(),
        Json:set_string("idToken", IdToken),
        if some(OidRefreshToken) = OidRefreshTokenOpt then
            Json:set_string("refreshToken", OidRefreshToken)
        end if,
        ODBCConnection:execCommand(sql_CreateOIDSession,
            [
                integer(UserId),
                string(RefreshTokenHash),
                string(Issuer),
                string(Json:asString()),
                gmtTimeValue(Now),
                gmtTimeValue(Now),
                gmtTimeValue(ExpiresAt),
                gmtTimeValue(IdleExpiresAt)
            ]),
        if Session = tryGetSession(ODBCConnection, RefreshToken) then
            session_cache:set(RefreshTokenHash, Session)
        end if.

class predicates
    getExpirations : (gmtTimeValue Now) -> tuple{gmtTimeValue ExpiresAt, gmtTimeValue IdleExpiresAt}.
clauses
    getExpirations(Now) = tuple(ExpiresAt, IdleExpiresAt) :-
        ExpiresAt = Now + refresh_expireTimeInHundredthNanoSecs,
        IdleExpiresAt = Now + idle_TimeoutInSecondsInHundredthNanoSecs.

constants
    sql_GetSession = @"SELECT sessionId, userId,authSourceType,authSourceId,samlSessionIndex,samlSubject
            ,oidTokens,prevRefreshToken,issuedAt,lastUsedAt,expiresAt,idleExpiresAt,prevExpiresAt
        FROM wwSessionStore WHERE refreshToken=?".
    sql_GetSessionById = @"SELECT refreshToken, userId,authSourceType,authSourceId,samlSessionIndex,samlSubject
            ,oidTokens, prevRefreshToken,issuedAt,lastUsedAt,expiresAt,idleExpiresAt,prevExpiresAt
        FROM wwSessionStore WHERE sessionId=?".
    % Same column list and order as sql_GetSession, resolved by the preceding secret instead of the
    % current one. Needed because the grace window must be matched in durable storage: session_cache is
    % keyed by the current secret only, is not shared between servers, and does not survive a restart.
    sql_GetSessionByPrevRefreshToken = @"SELECT sessionId, userId,authSourceType,authSourceId,samlSessionIndex,samlSubject
            ,oidTokens,prevRefreshToken,issuedAt,lastUsedAt,expiresAt,idleExpiresAt,prevExpiresAt
        FROM wwSessionStore WHERE prevRefreshToken=?".

class predicates
    tryGetSession : (odbcConnection, string RefreshToken) -> sessionRecord determ.
    tryGetSessionById : (odbcConnection, integer SessionId) -> sessionRecord determ.
    tryGetSessionByPrevRefreshToken : (odbcConnection, string PrevRefreshTokenHash) -> sessionRecord determ.

clauses
    tryGetSession(ODBCConnection, RefreshToken) = Session :-
        RefreshTokenHash = getRefreshTokenHash(RefreshToken),
        if Session = session_cache:tryGet(RefreshTokenHash) then
        else
            ODBCConnection:timeFormatter := timeFormatter::new_UTC(),
            Stmt = ODBCConnection:execDirect(sql_GetSession, [string(RefreshTokenHash)]),
            try
                Stmt:fetch(),
                SessionId = Stmt:getColumnValue_integer(1),
                UserId = Stmt:getColumnValue_integer(2),
                AuthSourceType = Stmt:getColumnValue_integer(3),
                AuthSourceId = if Stmt:isNull(4) then none else some(Stmt:getColumnValue_string(4)) end if,
                SamlSessionIndex = if Stmt:isNull(5) then none else some(Stmt:getColumnValue_string(5)) end if,
                SamlSubject = if Stmt:isNull(6) then none else some(Stmt:getColumnValue_string(6)) end if,
                OidTokens = if Stmt:isNull(7) then none else some(Stmt:getColumnValue_string(7)) end if,
                PrevRefreshToken = if Stmt:isNull(8) then none else some(Stmt:getColumnValue_string(8)) end if,
                IssuedAt = Stmt:getColumnValue_gmtTimeValue(9),
                LastUsedAt = Stmt:getColumnValue_gmtTimeValue(10),
                ExpiresAt = Stmt:getColumnValue_gmtTimeValue(11),
                IdelExpiresAt = Stmt:getColumnValue_gmtTimeValue(12),
                PrevExpiresAt = if Stmt:isNull(13) then none else some(Stmt:getColumnValue_gmtTimeValue(13)) end if,
                Session =
                    session(SessionId, UserId, AuthSourceType, AuthSourceId, SamlSessionIndex, SamlSubject, OidTokens, PrevRefreshToken, IssuedAt,
                        LastUsedAt, ExpiresAt, IdelExpiresAt, PrevExpiresAt),
                session_cache:set(RefreshTokenHash, Session)
            finally
                Stmt:free()
            end try
        end if.

    tryGetSessionById(_OdbcConnection, SessionId) = Session :-
        Session = session_cache:getValue_nd(),
        Session =
            session(SessionId, _Userid, _AuthSourceType, _AuthSourceID, _SamlSessionIndex, _SamlSubject, _OidTokens, _PrevRefreshTokenHash,
                _IssuedAt, _LastUsedAt, _ExpiresAt, _IdleExpiresAt, _PrevExpiresAt),
        !.
    tryGetSessionById(ODBCConnection, SessionId) = Session :-
        ODBCConnection:timeFormatter := timeFormatter::new_UTC(),
        Stmt = ODBCConnection:execDirect(sql_GetSessionById, [integer(SessionId)]),
        try
            Stmt:fetch(),
            RefreshTokenHash = Stmt:getColumnValue_string(1),
            UserId = Stmt:getColumnValue_integer(2),
            AuthSourceType = Stmt:getColumnValue_integer(3),
            AuthSourceId = if Stmt:isNull(4) then none else some(Stmt:getColumnValue_string(4)) end if,
            SamlSessionIndex = if Stmt:isNull(5) then none else some(Stmt:getColumnValue_string(5)) end if,
            SamlSubject = if Stmt:isNull(6) then none else some(Stmt:getColumnValue_string(6)) end if,
            OidTokens = if Stmt:isNull(7) then none else some(Stmt:getColumnValue_string(7)) end if,
            PrevRefreshToken = if Stmt:isNull(8) then none else some(Stmt:getColumnValue_string(8)) end if,
            IssuedAt = Stmt:getColumnValue_gmtTimeValue(9),
            LastUsedAt = Stmt:getColumnValue_gmtTimeValue(10),
            ExpiresAt = Stmt:getColumnValue_gmtTimeValue(11),
            IdelExpiresAt = Stmt:getColumnValue_gmtTimeValue(12),
            PrevExpiresAt = if Stmt:isNull(13) then none else some(Stmt:getColumnValue_gmtTimeValue(13)) end if,
            Session =
                session(SessionId, UserId, AuthSourceType, AuthSourceId, SamlSessionIndex, SamlSubject, OidTokens, PrevRefreshToken, IssuedAt,
                    LastUsedAt, ExpiresAt, IdelExpiresAt, PrevExpiresAt),
            session_cache:set(RefreshTokenHash, Session)
        finally
            Stmt:free()
        end try.

clauses
    % Deliberately does not populate session_cache. The cache is keyed by the session's CURRENT secret,
    % and the key here is the preceding one; inserting under it would break that contract.
    tryGetSessionByPrevRefreshToken(ODBCConnection, PrevRefreshTokenHash) = Session :-
        ODBCConnection:timeFormatter := timeFormatter::new_UTC(),
        Stmt = ODBCConnection:execDirect(sql_GetSessionByPrevRefreshToken, [string(PrevRefreshTokenHash)]),
        try
            Stmt:fetch(),
            SessionId = Stmt:getColumnValue_integer(1),
            UserId = Stmt:getColumnValue_integer(2),
            AuthSourceType = Stmt:getColumnValue_integer(3),
            AuthSourceId = if Stmt:isNull(4) then none else some(Stmt:getColumnValue_string(4)) end if,
            SamlSessionIndex = if Stmt:isNull(5) then none else some(Stmt:getColumnValue_string(5)) end if,
            SamlSubject = if Stmt:isNull(6) then none else some(Stmt:getColumnValue_string(6)) end if,
            OidTokens = if Stmt:isNull(7) then none else some(Stmt:getColumnValue_string(7)) end if,
            PrevRefreshToken = if Stmt:isNull(8) then none else some(Stmt:getColumnValue_string(8)) end if,
            IssuedAt = Stmt:getColumnValue_gmtTimeValue(9),
            LastUsedAt = Stmt:getColumnValue_gmtTimeValue(10),
            ExpiresAt = Stmt:getColumnValue_gmtTimeValue(11),
            IdelExpiresAt = Stmt:getColumnValue_gmtTimeValue(12),
            PrevExpiresAt = if Stmt:isNull(13) then none else some(Stmt:getColumnValue_gmtTimeValue(13)) end if,
            Session =
                session(SessionId, UserId, AuthSourceType, AuthSourceId, SamlSessionIndex, SamlSubject, OidTokens, PrevRefreshToken, IssuedAt,
                    LastUsedAt, ExpiresAt, IdelExpiresAt, PrevExpiresAt)
        finally
            Stmt:free()
        end try.

constants
    sql_UpdateLastUsage = "UPDATE wwSessionStore SET lastUsedAt=?, idleExpiresAt=? WHERE refreshToken=?".

clauses
    updateLastUsage(ODBCConnection, RefreshToken) :-
        RefreshTokenHash = getRefreshTokenHash(RefreshToken),
        ODBCConnection:timeFormatter := timeFormatter::new_UTC(),
        if Session = tryGetSession(ODBCConnection, RefreshToken) then
            Session =
                session(SessionId, Userid, AuthSourceType, AuthSouyrceID, SamlSessionIndex, SamlSubject, OidTokens, PrevRefreshToken, IssuedAt,
                    _LastUsedAt, ExpiresAt, _IdleExpiresAt, PrevExpiresAt),
            Now = time::getCurrentGmtTimeValue(),
            NewIdleExpiresAt = Now + idle_TimeoutInSeconds * hundredNanosecs,
            if NewIdleExpiresAt < ExpiresAt then
                SavedIdleExpiresAt = NewIdleExpiresAt
            else
                SavedIdleExpiresAt = ExpiresAt
            end if,
            ODBCConnection:execCommand(sql_UpdateLastUsage, [gmtTimeValue(Now), gmtTimeValue(SavedIdleExpiresAt), string(RefreshTokenHash)]),
            session_cache:set(RefreshTokenHash,
                session(SessionId, UserID, AuthSourceType, AuthSouyrceID, SamlSessionIndex, SamlSubject, OidTokens, PrevRefreshToken, IssuedAt, Now,
                    ExpiresAt, SavedIdleExpiresAt, PrevExpiresAt))
        end if.
%=====================================================================================================
% Access Token
% At login; we always create a new Usertoken, instead of searching for maybe valid existing tokens for the user.
% The reason is that tokens are stored in device chahe; and we don't want to refresh tokens on other devices.
%
% accessToken is self-contained JWT token with payload:
%       { sub: userId, exp: expiration as localTimeValue, iss: issuerBaseUrl}
%=====================================================================================================

clauses
    createAccessToken(ODBCConnection, UserID, RefreshToken) = tuple(UserToken, access_expireTimeInSeconds) :-
        if session(SessionId, _Userid, _AuthSourceType, _AuthSourceID, _SamlSessionIndex, _SamlSubject, _OidTokens, _PrevRefreshToken, _IssuedAt,
                    _LastUsedAt, _ExpiresAt, _IdleExpiresAt, _PrevExpiresAt)
                = tryGetSession(ODBCConnection, RefreshToken)
        then
            SID = toString(SessionId)
        else
            SID = "0"
        end if,
        UserToken = createJWTToken(toString(UserID), SID).

    createAccessTokenForSession(UserID, SessionID) = tuple(UserToken, access_expireTimeInSeconds) :-
        UserToken = createJWTToken(toString(UserID), toString(SessionID)).

constants
    % min len=28
    secret = "7^55()*fiu5(dhdsfewfpwefpijfew98".

class predicates
    createJWTToken : (string UserGUID, string SessionId) -> string Token.
clauses
    createJWTToken(UserGUID, SessionId) = UserToken :-
        Secret = binary::mkBinary(secret),
        Payload = jsonObject::new(),
        Payload:set_string("sub", UserGUID),
        Payload:set_string("iss", baseUrl),
        Payload:set_string("sid", SessionId),
        Expires = time::now(),
        Expires:addDuration(duration::new(0, 0, 0, access_expireTimeInSeconds)),
        % Make exp the same at backend and frontend
        %
        % Windows local time is a 64-bit value representing the number of 100-nanosecond intervals since January 1, 1601 (UTC).
        % The Unix epoch is January 1, 1970 (UTC).
        % The difference between the epochs in 100-nanosecond intervals is 116444736000000000LL.
        %UnixTime = (Expires:getTime() - 116444736000000000) div 10000,
        Payload:set_string("exp", toString(Expires:getTime())),
        UserToken = jwt::create_encrypted_aes_cbc(Secret, Payload).

%=====================================================================================================
% tryValidateAccessToken
% userToken (accessToke) is self-contained JWT with payload
%   { sub: userId, exp: expirationTime as localTimeValue}
%=====================================================================================================
clauses
    tryValidateAccessToken(ODBCConnection, AccessToken) = tuple(UserID, access_expireTimeInSeconds, NotExpired) :-
        % Get UserID From the UserToken
        AccessToken <> "",
        try
            Payload = jwt::parse_encrypted(binary::mkBinary(secret), AccessToken, _Header)
        catch _ do
            log::write(log::debug, "User token is malformed"),
            fail
        end try,
        % Check User exists and is active
        UserID = toterm(Payload:tryGet_string("sub")),
        try
            User = userstore:getUserById(ODBCConnection, UserID),
            User:isActive = true
        catch _ do
            log::write(log::debug, "User not found or inactive"),
            fail
        end try,
        % Check expiration
        Exp = Payload:tryGet_string("exp"),
        Now = time::now():getTime(),
        NotExpired = toBoolean(toTerm(Exp) > Now),
        % Check that it is issued by this host
        Issuer = Payload:tryGet_string("iss"),
        Issuer = baseUrl,
        SessionID = toTerm(Payload:tryGet_string("sid")),
        session(SessionID, UserID, _AuthSourceType, _AuthSourceID, _SamlSessionIndex, _SamlSubject, _OidTokens, _PrevRefreshToken, _IssuedAt,
                _LastUsedAt, _ExpiresAt, _IdleExpiresAt, _PrevExpiresAt)
            = tryGetSessionById(ODBCConnection, SessionID),
        notifyUserAccess(UserID).

%=====================================================================================================
% tryValidateRefreshToken
% Check ExpiresAt and IdleExpiresAt
% Get OID and SAML Session Parameters
%=====================================================================================================
clauses
    tryValidateRefreshToken(ODBCConnection, RefreshToken) :-
        ODBCConnection:timeFormatter := timeFormatter::new_UTC(),
        session(_SessionId, _Userid, _AuthSourceType, _AuthSourceID, _SamlSessionIndex, _SamlSubject, _OidTokens, _PrevRefreshToken, _IssuedAt,
                _LastUsedAt, ExpiresAt, IdleExpiresAt, _PrevExpiresAt)
            = tryGetSession(ODBCConnection, RefreshToken),
        Now = time::getCurrentGmtTimeValue(),
        Now < ExpiresAt,
        Now < IdleExpiresAt,
        !.
        % Grace window. Previously this scanned session_cache only, which made it unusable as a security
        % decision: the cache is not durable, is not shared between servers, and is dropped wholesale by
        % clearCache. It is now resolved against the database, as the specification requires.
    tryValidateRefreshToken(ODBCConnection, RefreshToken) :-
        ODBCConnection:timeFormatter := timeFormatter::new_UTC(),
        PrevRefreshTokenHash = getRefreshTokenHash(RefreshToken),
        session(_SessionId, _Userid, _AuthSourceType, _AuthSourceID, _SamlSessionIndex, _SamlSubject, _OidTokens, _PrevRefreshToken, _IssuedAt,
                _LastUsedAt, _ExpiresAt, IdleExpiresAt, some(PrevExpiresAt))
            = tryGetSessionByPrevRefreshToken(ODBCConnection, PrevRefreshTokenHash),
        !,
        Now = time::getCurrentGmtTimeValue(),
        Now < PrevExpiresAt,
        Now < IdleExpiresAt.

%=====================================================================================================
% classifyRefreshToken
% Implements "Race condition handling" and "Reuse detection policy" from the session specification.
%
%   current     - the presented secret is the session's live one and the session has not expired.
%   withinGrace - the presented secret is the one rotated away most recently and its window is open.
%                 The caller must issue an access token and must NOT rotate: the concurrent request that
%                 won the race has already installed the successor secret, and rotating again would
%                 discard it and break the winner.
%   replayed    - the presented secret was rotated away and its window has closed. Treated as theft and
%                 the session is revoked here, before returning, so that detection cannot be separated
%                 from the response by a caller that forgets to act on it.
%   unknown     - matches nothing usable, including an expired session. There is nothing to revoke.
%
% A row written before prevExpiresAt was populated has a prevRefreshToken but a NULL prevExpiresAt, so
% the some(...) pattern below fails and it classifies as unknown rather than as a replay. That is the
% intended behaviour across an upgrade: refuse the secret, but do not revoke on missing evidence.
%=====================================================================================================
constants
    sql_delSessionBySessionID : string = "DELETE FROM wwSessionStore WHERE sessionId=?".

class predicates
    deleteSessionBySessionID : (odbcConnection, integer SessionID, string CacheKeyHash).
clauses
    % Deletes by identity, so it is only ever called where a session is known to exist. That matters:
    % the tableUpdated bump makes every other server drop its whole session cache, so it must not be
    % reachable from a path that an unauthenticated caller can trigger with an arbitrary secret.
    % CacheKeyHash may be either the session's current secret hash or the one it was rotated away from -
    % evictCachedSession checks both.
    deleteSessionBySessionID(ODBCConnection, SessionID, CacheKeyHash) :-
        ODBCConnection:execCommand(sql_delSessionBySessionID, [integer(SessionID)]),
        evictCachedSession(CacheKeyHash),
        tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwSessionStore).

clauses
    classifyRefreshToken(ODBCConnection, RefreshToken) = Status :-
        Now = time::getCurrentGmtTimeValue(),
        ODBCConnection:timeFormatter := timeFormatter::new_UTC(),
        PresentedHash = getRefreshTokenHash(RefreshToken),
        if session(SessionID, UserID, _AuthSourceType, _AuthSourceID, _SamlSessionIndex, _SamlSubject, _OidTokens, _PrevRefreshToken, _IssuedAt,
                    _LastUsedAt, ExpiresAt, IdleExpiresAt, _PrevExpiresAt)
                = tryGetSession(ODBCConnection, RefreshToken)
        then
            % Return current id session is not expired
            if Now < ExpiresAt and Now < IdleExpiresAt then
                Status = current(UserID, SessionID)
            else
                % Expired. Remove it here, where the session is known, rather than leaving the caller to
                % issue a delete keyed on a secret that in the other failure cases matches nothing.
                deleteSessionBySessionID(ODBCConnection, SessionID, PresentedHash),
                Status = unknown
            end if
        elseif session(GraceSessionID, GraceUserID, _AuthSourceType2, _AuthSourceID2, _SamlSessionIndex2, _SamlSubject2, _OidTokens2,
                    _PrevRefreshToken2, _IssuedAt2, _LastUsedAt2, _ExpiresAt2, GraceIdleExpiresAt, some(PrevExpiresAt))
                = tryGetSessionByPrevRefreshToken(ODBCConnection, PresentedHash)
        then
            if Now < PrevExpiresAt and Now < GraceIdleExpiresAt then
                Status = withinGrace(GraceUserID, GraceSessionID)
            else
                log::writef(log::error, "Refresh token reuse detected outside the grace window for session %d (user %d). Revoking the session.",
                    GraceSessionID, GraceUserID),
                deleteSessionBySessionID(ODBCConnection, GraceSessionID, PresentedHash),
                Status = replayed
            end if
        else
            Status = unknown
        end if.

clauses
    tryGetUserIdForRefreshToken(ODBCConnection, RefreshToken) = UserID :-
        session(_SessionId, UserID, _AuthSourceType, _AuthSourceID, _SamlSessionIndex, _SamlSubject, _OidTokens, _PrevRefreshToken, _IssuedAt,
                _LastUsedAt, _ExpiresAt, _IdleExpiresAt, _PrevExpiresAt)
            = tryGetSession(ODBCConnection, RefreshToken).

clauses
    tryGetOidSessionParams(ODBCConnection, RefreshToken) = tuple(Provider, IdToken, OidRefreshToken) :-
        session(_SessionId, _Userid, 2, some(Provider), _SamlSessionIndex, _SamlSubject, some(OidTokens), _PrevRefreshToken, _IssuedAt, _LastUsedAt,
                _ExpiresAt, _IdleExpiresAt, _PrevExpiresAt)
            = tryGetSession(ODBCConnection, RefreshToken),
        Json = jsonObject::fromString(OidTokens),
        IdToken = Json:get_string_default("idToken", ""),
        OidRefreshToken = Json:get_string_optional("refreshToken").

clauses
    tryGetSamlSessionParams(ODBCConnection, RefreshToken) = tuple(SamlSessionIndex, NameIdFormat, NameId) :-
        session(_SessionId, _Userid, 1, _Provider, some(SamlSessionIndex), some(SamlSubject), _OidTokens, _PrevRefreshToken, _IssuedAt, _LastUsedAt,
                _ExpiresAt, _IdleExpiresAt, _PrevExpiresAt)
            = tryGetSession(ODBCConnection, RefreshToken),
        Json = jsonObject::fromString(SamlSubject),
        NameIdFormat = Json:get_string_default("nameIdFormat", ""),
        NameId = Json:get_string_default("nameId", "").

%=====================================================================================================
% Used for recording last accesstime for a user
%=====================================================================================================
class facts
    userAccessListener : (listener Listener).

clauses
    addUserAccessListener(Listener) :-
        assert(userAccessListener(Listener)).

class predicates
    notifyUserAccess : (integer UserID).
clauses
    notifyUserAccess(UserID) :-
        foreach userAccessListener(Listener) do
            Listener(UserID)
        end foreach.

/***********************************************************************************************************
   Handle Refresh Token
************************************************************************************************************/
constants
    refreshTokenLength : byteCount = 32.

class predicates
    createRefreshToken : (boolean Persistent) -> tuple{string Token, string TokenHash}.
    getRefreshTokenHash : (string RefreshToken) -> string RefreshTokenHash.
    isPersistentToken : (string RefreshToken) -> boolean.

clauses
    createRefreshToken(Persistent) = tuple(RefreshToken, RefreshTokenHash) :-
        RandomBin = binary::createAtomic(refreshTokenLength),
        bCryptGenRandom(RandomBin),
        % Session-only tokens carry a trailing marker byte. It is covered by the SHA-256 below,
        % so it cannot be flipped by the holder: altering it changes the hash and the lookup fails.
        TokenBin = if true = Persistent then RandomBin else binary::concatAtomic(RandomBin, binary::mkBinary("s")) end if,
        TokenHash = cryptHash::hash(TokenBin, cryptHash::sha256),
        RefreshToken = cryptography::base64_encode(TokenBin),
        RefreshTokenHash = cryptography::base64_encode(TokenHash).

    isPersistentToken(RefreshToken) = toBoolean(binary::getSize(cryptography::base64_decode(RefreshToken)) = refreshTokenLength).

    getRefreshTokenHash(RefreshToken) = RefreshTokenHash :-
        TokenBin = cryptography::base64_decode(RefreshToken),
        TokenHash = cryptHash::hash(TokenBin, cryptHash::sha256),
        RefreshTokenHash = cryptography::base64_encode(TokenHash).

constants
    sql_RotateRefreshToken = "UPDATE wwSessionStore SET refreshToken=? WHERE refreshToken=?".
    % prevExpiresAt must be written here. Without it the column stays NULL, the some(PrevExpiresAt)
    % pattern in the grace-window clause can never match, and the whole grace window is dead code.
    sql_UpdatePrevRefreshToken = "UPDATE wwSessionStore SET prevRefreshToken=refreshToken, prevExpiresAt=? WHERE refreshToken=?".

class predicates
    % execCommand discards the affected-row count, so a statement handle is needed to see it. Raises
    % rather than failing, so that a caller inside dbUtils::transaction rolls back.
    updateExactlyOneRow : (odbcConnection ODBCConnection, string SQL, value* Parameters).
clauses
    updateExactlyOneRow(ODBCConnection, SQL, Parameters) :-
        Stmt = ODBCConnection:execDirect(SQL, Parameters),
        try
            dbUtils::checkOneRowModified(Stmt)
        finally
            Stmt:free()
        end try.

clauses
    rotateRefreshToken(ODBCConnection, RefreshToken) = tuple(NewRefreshToken, ExpiresIn) :-
        tuple(NewRefreshToken, NewRefreshTokenHash) = createRefreshToken(isPersistentToken(RefreshToken)),
        RefreshTokenHash = getRefreshTokenHash(RefreshToken),
        if Session = tryGetSession(ODBCConnection, RefreshToken) then
            Session =
                session(SessionId, Userid, AuthSourceType, AuthSouyrceID, SamlSessionIndex, SamlSubject, OidTokens, _PrevRefreshToken, IssuedAt,
                    LastUsedAt, ExpiresAt, IdleExpiresAt, _PrevExpiresAt),
            Now = time::getCurrentGmtTimeValue(),
            if Now > timeToCheckForOldSessions then
                checkRemoveExpiredSessions(ODBCConnection)
            end if,
            % For RememberMe = false, return EpiresIn =0 to set SessionOnly cookie
            if true = isPersistentToken(RefreshToken) then
                ExpiresIn = convert(unsigned, (ExpiresAt - Now) div hundredNanosecs)
            else
                ExpiresIn = 0
            end if,
            % The secret being replaced stays acceptable until NewPrevExpiresAt. The old record's
            % prevExpiresAt is deliberately discarded rather than carried over: it belongs to the
            % secret rotated away one generation earlier, which must not get a second grace window.
            NewPrevExpiresAt = Now + refreshTokenGraceInHundredthNanoSecs,
            % Both statements must hit exactly one row. Without the row-count check a rotation that
            % matched nothing - the session was deleted between tryGetSession above and here, by a
            % concurrent logout or the expiry sweep - still reported success, and the caller handed the
            % client a secret no row would ever accept.
            dbUtils::transaction(ODBCConnection,
                {  :-
                    updateExactlyOneRow(ODBCConnection, sql_UpdatePrevRefreshToken, [gmtTimeValue(NewPrevExpiresAt), string(RefreshTokenHash)]),
                    updateExactlyOneRow(ODBCConnection, sql_RotateRefreshToken, [string(NewRefreshTokenHash), string(RefreshTokenHash)])
                }),
            % Deliberately after the transaction, not inside it. session_cache is memory, so a rollback
            % cannot undo a write to it: mutating it inside the block would leave the cache pointing at
            % the new secret while a rolled-back database still holds the old one, and tryGetSession
            % consults the cache first. Reached only once the commit has succeeded.
            session_cache:removeKey(RefreshTokenHash),
            session_cache:set(NewRefreshTokenHash,
                session(SessionId, Userid, AuthSourceType, AuthSouyrceID, SamlSessionIndex, SamlSubject, OidTokens, some(RefreshTokenHash), IssuedAt,
                    LastUsedAt, ExpiresAt, IdleExpiresAt, some(NewPrevExpiresAt)))
        else
            ExpiresIn = refresh_expireTimeInSeconds
        end if.

%=====================================================================================================
% delete Session
%
% Every path that deletes a session row MUST also evict the corresponding session_cache entry.
% session_cache is consulted before SQL by both tryGetSession and tryGetSessionById, so a row that is
% gone from the database but still present in the cache continues to satisfy access-token validation.
% Deleting the row alone does not end the session; it only ends it once the cache agrees.
%
% Each path therefore does both halves of the job:
%   evictCachedSession*  - this server's cache, immediately.
%   tableDispatcher::tableUpdated - every other server's cache, at its next service call.
%
% tableUpdated is called ONLY here, on the revocation paths. It is deliberately not called from
% updateLastUsage or rotateRefreshToken, even though both write to wwSessionStore:
%
%   updateLastUsage runs on every single request. Bumping the counter there would make every other
%   server clear its entire session cache continuously, and would turn the single wwDBTableCounters
%   row into a write hotspot serialised across all servers. The staleness it causes is benign - only
%   lastUsedAt and idleExpiresAt drift, which at worst slightly extends an idle timeout.
%
%   rotateRefreshToken is per refresh interval per user, which is still far too frequent: clearCache
%   flushes the whole cache, so at any realistic user count the cache would never survive long enough
%   to be useful. The residual risk is that another server can briefly still accept a pre-rotation
%   refresh token from its cache. That belongs with refresh-token replay detection, not here.
%=====================================================================================================
constants
    sql_delSessionByUserID : string = "DELETE FROM wwSessionStore WHERE userID=?".
    sql_delSessionByRefreshToken : string = "DELETE FROM wwSessionStore WHERE refreshToken=?".

class predicates
    evictCachedSessionsForUser : (integer UserID).
    evictCachedSession : (string RefreshTokenHash).

clauses
    % Keys are collected before any removal rather than removed while iterating, so the traversal is
    % never invalidated by the mutation.
    evictCachedSessionsForUser(UserID) :-
        Keys =
            [ Key ||
                tuple(Key,
                        session(_SessionID, CachedUserID, _AuthSourceType, _AuthSourceID, _SamlSessionIndex, _SamlSubject, _OidTokens,
                            _PrevRefreshToken, _IssuedAt, _LastUsedAt, _ExpiresAt, _IdleExpiresAt, _PrevExpiresAt))
                    = session_cache:getAll_nd(),
                CachedUserID = UserID
            ],
        session_cache:removeKeyList(Keys).

    % A session is cached under its current refresh token hash, but rotateRefreshToken also records the
    % preceding hash in the record. A logout that presents the pre-rotation token must therefore evict
    % by both, otherwise the entry survives under its rotated key.
    evictCachedSession(RefreshTokenHash) :-
        session_cache:removeKey(RefreshTokenHash),
        Keys =
            [ Key ||
                tuple(Key,
                        session(_SessionID, _UserID, _AuthSourceType, _AuthSourceID, _SamlSessionIndex, _SamlSubject, _OidTokens, PrevRefreshToken,
                            _IssuedAt, _LastUsedAt, _ExpiresAt, _IdleExpiresAt, _PrevExpiresAt))
                    = session_cache:getAll_nd(),
                PrevRefreshToken = some(RefreshTokenHash)
            ],
        session_cache:removeKeyList(Keys).

clauses
    deleteSessionByUserID(ODBCConnection, UserID) :-
        ODBCConnection:execCommand(sql_delSessionByUserID, [integer(UserID)]),
        evictCachedSessionsForUser(UserID),
        tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwSessionStore).

clauses
    deleteSessionByRefreshToken(ODBCConnection, RefreshToken) :-
        RefreshTokenHash = getRefreshTokenHash(RefreshToken),
        ODBCConnection:execCommand(sql_delSessionByRefreshToken, [string(RefreshTokenHash)]),
        evictCachedSession(RefreshTokenHash),
        tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwSessionStore).

%=====================================================================================================
% Handle Anonymous User
%=====================================================================================================
clauses
    tryGetAnonymousUserToken() = AccessToken :-
        ODBCConnection = dbmanagement::getODBCConnection(),
        try
            if allowAnonymousAccess = true and AnonymousUserID = tryGetAnonymousUserID(ODBCConnection) then
                tuple(RefreshToken, _) = createLocalSession(ODBCConnection, AnonymousUserID, true),
                tuple(AccessToken, _Expires) = createAccessToken(ODBCConnection, AnonymousUserID, RefreshToken)
            else
                fail
            end if
        finally
            ODBCConnection:disconnect()
        end try.

class predicates
    onCheckDropAnnonymousAccess : (odbcConnection ODBCConnection).
clauses
    onCheckDropAnnonymousAccess(ODBCConnection) :-
        if AnonymousUserID = tryGetAnonymousUserID(ODBCConnection) then
            deleteSessionByUserID(ODBCConnection, AnonymousUserID)
        end if.

class predicates
    tryGetAnonymousUserID : (odbcConnection ODBCConnection) -> integer UserId determ.
clauses
    tryGetAnonymousUserID(ODBCConnection) = AnonymousUserID :-
        UserAnonymous = userStore:tryGetUserByName(ODBCConnection, "Anonymous"),
        AnonymousUserID = UserAnonymous:id.

%=====================================================================================================
% onUserDelete
%=====================================================================================================
class predicates
    onUserDelete : (odbcConnection, integer User, integer CurrentUser).
clauses
    % Delegates rather than repeating the DELETE, so this path cannot drift out of step with the cache
    % eviction again.
    onUserDelete(ODBCConnection, User, _) :-
        deleteSessionByUserID(ODBCConnection, User).

%=====================================================================================================
% clearCache
%=====================================================================================================
class predicates
    clearCache : (odbcConnection).
clauses
    clearCache(_) :-
        session_cache:clear().

%=====================================================================================================
% checkRemoveAllExpiredTokens
% Clean-up on SQL Server should be performed ex. once a day
%=====================================================================================================
constants
    sql_delOldSessions : string = "DELETE FROM wwSessionStore WHERE lastUsedAt<?".

class facts
    timeToCheckForOldSessions : gmtTimeValue := 0.

class predicates
    checkRemoveExpiredSessions : (odbcConnection).
clauses
    checkRemoveExpiredSessions(ODBCConnection) :-
        Now = time::getCurrentGmtTimeValue(),
        Cutoff = Now - idle_TimeoutInSecondsInHundredthNanoSecs,
        ODBCConnection:execCommand(sql_delOldSessions, [gmtTimeValue(Cutoff)]),
        % Mirror the same cutoff in the cache. Without this, the sweep deletes the rows while the cache
        % keeps serving them, so idle sessions stay usable for as long as the entry survives.
        Keys =
            [ Key ||
                tuple(Key,
                        session(_SessionID, _UserID, _AuthSourceType, _AuthSourceID, _SamlSessionIndex, _SamlSubject, _OidTokens, _PrevRefreshToken,
                            _IssuedAt, LastUsedAt, _ExpiresAt, _IdleExpiresAt, _PrevExpiresAt))
                    = session_cache:getAll_nd(),
                LastUsedAt < Cutoff
            ],
        session_cache:removeKeyList(Keys),
        % Each server runs its own sweep on its own schedule, so without this the rows deleted here stay
        % cached on the others until their sweep happens to run.
        tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwSessionStore),
        timeToCheckForOldSessions := Now + howOftenToCheckForExpiredSessionsInSQL.

end implement sessionStore
