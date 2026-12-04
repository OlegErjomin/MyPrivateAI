% Copyright PDC

namespace wwPlatform

interface msAuth

predicates
    validateUser : (string Login, string Passord) determ.
    %@short Veriﬁes that user with speciﬁed login name
    %and password exists in the data store. It is the
    %core method for login procedures
    % @end

predicates
    getUserByProviderKey : (string Key) -> user determ.
    %@short Retrieves user information for the user
    %identiﬁed by its provider key
    % @end

predicates
    getUserByLogin : (string Login) -> user determ.
    %@short Retrieves user information for the user
    %identiﬁed by its login name
    % @end

end interface msAuth
