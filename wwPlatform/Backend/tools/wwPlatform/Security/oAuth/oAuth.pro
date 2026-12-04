% Copyright PDC

implement oAuth
    open core

facts
    oAuthProviderAddress : string.

clauses
    new(OAuthProvider) :-
        oAuthProviderAddress := OAuthProvider.

clauses
    validateToken(_accessToken) = _ :-
        exception::raise_error("Calling method of abstract class is invalid").

end implement oAuth
