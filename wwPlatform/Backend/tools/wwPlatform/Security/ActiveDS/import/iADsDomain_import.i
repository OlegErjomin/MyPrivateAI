/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsDomain_import supports iADs_import

properties
    isWorkgroup : boolean (o).

properties
    minPasswordLength : integer.

properties
    minPasswordAge : integer.

properties
    maxPasswordAge : integer.

properties
    maxBadPasswordsAllowed : integer.

properties
    passwordHistoryLength : integer.

properties
    passwordAttributes : integer.

properties
    autoUnlockInterval : integer.

properties
    lockoutObservationInterval : integer.

predicates
    iADsDomain_native : () -> iADsDomain_native Native.

end interface iADsDomain_import
