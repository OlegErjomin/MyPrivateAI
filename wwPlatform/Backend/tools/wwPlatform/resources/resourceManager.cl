% Copyright PDC

namespace wwPlatform

class resourceManager
    open core, zip_native

predicates
    init : (string FilePath, odbcConnection).
    getRootDir : (odbcConnection) -> integer DirId.
    getDirContent : (odbcConnection, integer DirId, integer UserID)
        -> tuple{string ResId, string Name, string MimeType, gmtTimeValue DateUpdated, real Length, string ThumbnailUrl}*.

domains
    resource = resource(string ID, integer DirID, string Name, string MimeType, gmtTimeValue DateUpdated, real DataLength).

predicates
    tryGetByUrl : (odbcConnection, string Url) -> resource determ.
    tryGetResID : (odbcConnection, string Name, integer Dir) -> string ResID determ.
    get : (odbcConnection, string ResId, integer UserId) -> resource.
    getData : (odbcConnection, string ResId, integer UserId) -> tuple{string MimeType, binary Data}.
    getThumbnail : (odbcConnection, string ResId) -> binary Thumbnail.
    updateData : (odbcConnection, string Name, string ResId, integer UserId, string MimeType, binary Data).
    create : (odbcConnection, integer DirId, string Name, integer User) -> resource.
    createFromImported : (odbcConnection, string ResId, integer DirId, string Name, integer User).
    delete : (odbcConnection, string ResId, integer UserId).
    move : (odbcConnection, string ResId, integer NewDir, integer UserId).
    copy : (odbcConnection, string ResId, integer NewDir, integer UserId).
    rename : (odbcConnection, string ResId, integer UserId, string Name).

predicates
    export : (odbcConnection, integer User, integer HomeDir, integer* DirIDList, string* Resources,
        setM{tuple{string ResourceID, string Name, string* DirPath, string Data, string GUID}} Accum).
    import : (odbcConnection, string* Resources, integer UserID, integer ImportDir, boolean DropPath,
        tuple{boolean ImportFromCommandLine, string PathName}, boolean Override) -> setM{tuple{boolean IsError, string Message}} Result.
    importFromZIP : (zip_t Z, mapM{string ObjName, tuple{unsigned64 Idx, unsigned64 Size}}, odbcConnection, string* Resources, integer UserID,
        integer ImportDir, boolean DropPath, tuple{boolean ImportFromCommandLine, string PathName}, boolean Override)
        -> setM{tuple{boolean IsError, string Message}} Result.
    getTempFilePath : (string FilePath) -> string TempFilePath.

end class resourceManager
