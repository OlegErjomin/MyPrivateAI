% Copyright PDC
%
% @short
%     Interface:  User
%
%     Purpose: Interface user - representation of a User
%
% @end
%

namespace wwPlatform

interface user
    open core

properties
    id : integer.
    displayName : string.
    picture : optional{string}.
    creationDate : gmtTimeValue.
    eMail : string.
    login : string.
    isOnline : boolean.
    isActive : boolean.
    isLockedOut : boolean.
    lastLoginDate : gmtTimeValue.
    lastLockoutDate : gmtTimeValue.
    lastPasswordChangeDate : gmtTimeValue.
    passwordQuestion : string.
    passwordAnswer : string.
    providerKey : string.
    lastAccessTime : gmtTimeValue.

end interface user
