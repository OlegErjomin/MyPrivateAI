% Copyright PDC
%
% @short Represents the common User Profile obtained from
% typical oAuth provider like Facebook, Google, etc.
% @end
%

interface userProfile

properties
    login : string.
    %@short User Account Name
    %@end
    displayName : string.
    %@short User Display Name
    %@end
    eMail : string.
    %@short User's e-mail. For most oAuth provider it is the same as account Name
    %@end
    id : string.
    %@short User unique identifier for given oAuth provider.
    % Its format depends on provider and can be either Numeric Value, GUID, arbitrary string, etc.
    %@end
    imageUrl : string.
    %@short Most of oAuth providers support the User Profile image.
    % This field represents the URL of such image
    %@end
    authenticatedBy : string.
    %@short The Authentication Provider. i.e. Google, Facebook, Twitter, etc.
    %@end

predicates
    toJson : () -> jsonObject J.

end interface userProfile
