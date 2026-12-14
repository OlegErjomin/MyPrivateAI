% Copyright PDC

namespace wwPlatform

implement dbimport
    open core, json, pfc\log\, zip_native

%=====================================================================================================
% Validate -ImportWSPath and -ImportWSPath command line parameters
%=====================================================================================================
class predicates
    checkWTImportPath : (odbcConnection ODBCConnection, integer UserID, string* ImportWTPath) -> integer ImportDir.
clauses
    checkWTImportPath(ODBCConnection, UserID, ImportWTPath) = ImportDir :-
        try
            ImportWTPath1 = list::removeAllEq({ (E1, E2) :- E2 = string::trim(E1) }, ImportWTPath, ""),
            ImportDir = dirManager::createPath(ODBCConnection, UserID, wtManager::getDirRoot(ODBCConnection), ImportWTPath1)
        catch _ do
            log::write(log::debug, "Wrong -WTImportPath parameter"),
            exception::raise_definiteUser("")
        end try.

class predicates
    checkWSImportPath : (odbcConnection ODBCConnection, integer UserID, string* ImportWSPath) -> integer ImportDir.
clauses
    checkWSImportPath(ODBCConnection, UserID, ImportWSPath) = ImportDir :-
        try
            ImportWSPath1 = list::removeAllEq({ (E1, E2) :- E2 = string::trim(E1) }, ImportWSPath, ""),
            ImportDir = dirManager::createPath(ODBCConnection, UserID, wsManager::getDirRoot(ODBCConnection), ImportWSPath1)
        catch _ do
            log::write(log::debug, "Wrong -WSImportPath parameter"),
            exception::raise_definiteUser("")
        end try.

class predicates
    checkResImportPath : (odbcConnection ODBCConnection, integer UserID, string* ImportResPath) -> integer ImportDir.
clauses
    checkResImportPath(ODBCConnection, UserID, ImportResPath) = ImportDir :-
        try
            ImportResPath1 = list::removeAllEq({ (E1, E2) :- E2 = string::trim(E1) }, ImportResPath, ""),
            ImportDir = dirManager::createPath(ODBCConnection, UserID, resourceManager::getRootDir(ODBCConnection), ImportResPath1)
        catch _ do
            log::write(log::debug, "Wrong -RESImportPath parameter"),
            exception::raise_definiteUser("")
        end try.

%=====================================================================================================
% -importDB handler
%=====================================================================================================
clauses
    importFileDuringStartup(ODBCConnection, UserStore, UserName, FileName, WSImportPath, WTImportPath, ResourceImportPath, Override, ExceptionHandler) :-
        try
            if UserObj = UserStore:tryGetUserByName(ODBCConnection, UserName) then
                User = UserObj:id,
                log::write(log::info, "Import content from file: '", FileName, "'"),
                ImportWTPath = if WTImportPath >< "" then string::split_delimiter(filename::normalize(WTImportPath), "\\") else [] end if,
                ImportWSPath = if WSImportPath >< "" then string::split_delimiter(filename::normalize(WSImportPath), "\\") else [] end if,
                ImportResPath = if ResourceImportPath >< "" then string::split_delimiter(filename::normalize(ResourceImportPath), "\\") else [] end if,
                WTImportDir = checkWTImportPath(ODBCConnection, User, ImportWTPath),
                WSImportDir = checkWSImportPath(ODBCConnection, User, ImportWSPath),
                ResImportDir = checkResImportPath(ODBCConnection, User, ImportResPath),
                Z = zip_native::zip_open(string8::toUtf8(FileName), 0, _Error),
                if not(memory::isNull(Z)) then
                    _ = zip_native::zip_close(Z),
                    JSONObj = jsonObject::new(),
                    JSONObj:set_boolean("zipFile", true),
                    DataVersion = importExport::getDataVersion(FileName),
                    tuple(_, MsgList) =
                        importExport::importFromFile(ODBCConnection, User, JSONObj, tuple(WSImportDir, WTImportDir, ResImportDir),
                            tuple(false, false, false), Override, DataVersion, true, FileName, jsonObject::new())
                else
                    TXT = file::readString(FileName),
                    if o(JSONObj) = json::fromString(TXT) then
                        DataVersion = JSONObj:get_integer_default("versionAQL", jsonWithAQL::currentDataVersion),
                        tuple(_, MsgList) =
                            importExport::importFromFile(ODBCConnection, User, JSONObj, tuple(WSImportDir, WTImportDir, ResImportDir),
                                tuple(false, false, false), Override, DataVersion, true, FileName, jsonObject::new())
                    else
                        MsgList = []
                    end if
                end if,
                foreach Msg in MsgList do
                    log::write(log::debug, Msg)
                end foreach
            else
                log::write(log::error, "Error. Specify -UserName in command line.")
            end if
        catch TraceId do
            ExceptionHandler(TraceId),
            windowsAPI::exitProcess(1)
        end try.

end implement dbimport
