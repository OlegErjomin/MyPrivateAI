namespace wwPlatform

class oAuthToken : oAuthToken
    [noDefaultConstructor]

constructors
    newNothing : ().

predicates
    decode : (string OAuthString) -> oAuthToken.

end class oAuthToken
