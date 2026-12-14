% Copyright PDC

interface oAuth

properties
    oAuthProviderAddress : string.

predicates
    validateToken : (string) -> userProfile.

end interface oAuth
