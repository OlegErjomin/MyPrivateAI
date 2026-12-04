% Copyright PDC

interface oAuthVR
    open core

predicates
    getAccessTokenConvert : (string FingerPrint, string ProviderKey) -> tuple{string AccessToken, integer ExpresIn}.

end interface oAuthVR
