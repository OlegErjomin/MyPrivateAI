% Copyright PDC

namespace wwPlatform

class wsHomeDir

predicates
    init : (odbcConnection, userStore).
    createIfNotExist : (odbcConnection, integer UserID, string Name, integer Owner, integer CurrentUser,
        core::optional{boolean} CreateHomeDir = core::none).
    delete : (odbcConnection, integer UserID, integer CurrentUser).
    get : (odbcConnection, integer UserID) -> integer DirID.
    tryGetUserForHomeDir : (odbcConnection, integer DirID) -> integer UserID determ.

end class wsHomeDir
