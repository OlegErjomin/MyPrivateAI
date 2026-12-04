% Copyright (c) PDC A/S

namespace wwPlatform

class openID
    open core

domains
    getUserIDbyProviderKey = function{odbcConnection, string, integer}.

predicates
    init : (odbcConnection, getUserIDbyProviderKey, string BaseUrl).
    onSignOn : (httpRequest Request, optional{string} IDToken, optional{string} RefreshToken, string AccessToken, string ProviderName)
        -> optional{string} Error.
    onLogout : (httpRequest Request, string IdToken).

%==========================================================
% State utillities
%==========================================================
predicates
    encodeState : (jsonObject State) -> string StateString.
    decodeState : (string StateString) -> jsonObject State.

predicates
    expandState_string : (optional{jsonObject} InitialState, string FieldId, string Query) -> jsonObject State.

end class openID
