% Copyright PDC

namespace wwPlatform

implement user
    open core

facts
    id : integer := erroneous.
    displayName : string := erroneous.
    picture : optional{string} := none.
    creationDate : gmtTimeValue := erroneous.
    eMail : string := erroneous.
    login : string := erroneous.
    isOnline : boolean := erroneous.
    isActive : boolean := erroneous.
    isLockedOut : boolean := erroneous.
    lastLoginDate : gmtTimeValue := erroneous.
    lastLockoutDate : gmtTimeValue := erroneous.
    lastPasswordChangeDate : gmtTimeValue := erroneous.
    passwordQuestion : string := erroneous.
    passwordAnswer : string := erroneous.
    providerKey : string := erroneous.
    lastAccessTime : gmtTimeValue := 0.

end implement user
