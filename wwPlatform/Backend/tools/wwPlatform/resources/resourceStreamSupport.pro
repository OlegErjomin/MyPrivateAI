% Copyright PDC

namespace wwPlatform

implement resourceStreamSupport
    open core, http, dbUtils, httpServerApi\, pfc\log\

class facts
    url_path : string := "".
    contentCompressor : contentCompress := erroneous.
    file_path : string := erroneous.
    file_path_uploaded_files : string := erroneous.
    client_path : string := erroneous.

clauses
    init(FilePath, ClientPath) :-
        file_path := contentCompress::getDefaultCompressTempFolder("", some(FilePath)),
        if not(directory::existExactDirectory(file_path)) then
            directory::makeDirectoryPath(file_path)
        end if,
        file_path_uploaded_files := resourceManager::getTempFilePath(FilePath),
        client_path := ClientPath,
        contentCompressor := contentCompress::new(file_path, 0).

clauses
    setBaseUrl(Path) :-
        url_path := Path.

clauses
    resourceMapper(HttpRequest) = resourceMapper_Inner(HttpRequest, Path, WebQueryString) :-
        WebQueryString = HttpRequest:queryString,
        Path = string::toLowerCase(HttpRequest:path).

class predicates
    resourceMapper_Inner : (httpServerApi\request Request, string Path, webQueryString QueryString) -> requestHandler_stream::mapTo MapTo determ.
clauses
    resourceMapper_Inner(Request, Path, WebQueryString) = tuple(Resource, ReturmMimeType, "", true) :-
        _ = WebQueryString:tryGet("thumbnail"),
        !,
        RootURL = string::toLowerCase(url_path),
        string::tryFront(Path, string::length(RootURL), _First, RemainUrl1),
        RemainUrl = string::replaceAll(RemainUrl1, "\"", ""),
        ODBCConnection = dbManagement::getODBCConnection(),
        try
            if resourceManager::resource(ResId, _, _, MimeType, _, _) = resourceManager::tryGetByUrl(ODBCConnection, RemainUrl) then
                ReturmMimeType = if "image/svg+xml" = MimeType then MimeType else "image/jpeg" end if,
                if isImage(MimeType) then
                    Thumbnail = resourceManager::getThumbnail(ODBCConnection, ResId),
                    Resource = requestHandler_stream::binaryData(Thumbnail)
                else
                    Icon = getResourceIcon(MimeType),
                    ReturmMimeType = "image/jpeg",
                    Resource = requestHandler_stream::filename(filename::createPath(client_path, Icon))
                end if
            else
                ReturmMimeType = "image/jpeg",
                Request:status := status_404_notFound,
                Resource = requestHandler_stream::stringData(nullString)
            end if
        finally
            ODBCConnection:disconnect()
        end try.
        % return original resource

    resourceMapper_inner(Request, Path, _QueryString) = tuple(Resource, MIME, "", true) :-
        RootURL = string::toLowerCase(url_path),
        string::tryFront(Path, string::length(RootURL), _First, RemainUrl),
        if "resources/upload" = string::toLowerCase(RemainUrl) then
            Resource = requestHandler_stream::stringData("upload"),
            MIME = "multipart/form-data"
        else
            ODBCConnection = dbManagement::getODBCConnection(),
            try
                if resourceManager::resource(ResId, DirId, _, MIME, DateTime, _) = resourceManager::tryGetByUrl(ODBCConnection, RemainUrl) then
                    UserId = if UID = tryGetUserId(Request, ODBCConnection) then UID else -userStore::group_everyone end if,
                    Resource = getResource(Request, ODBCConnection, ResId, DirId, UserId, MIME, DateTime)
                else
                    Request:status := status_404_notFound,
                    MIME = "",
                    Resource = requestHandler_stream::stringData(nullString)
                end if
            finally
                ODBCConnection:disconnect()
            end try
        end if.

%=====================================================================================================
% Get resource (binary data) from resource ID
%=====================================================================================================
class predicates
    getResource : (httpServerApi\request Request, odbcConnection ODBCConnection, string ResId, integer DirId, integer UserId, string MIME,
        gmtTimeValue DateTime) -> requestHandler_stream::result.
clauses
    getResource(Request, ODBCConnection, ResId, DirId, UserId, MIME, DateTime) = Resource :-
        Success = varM_boolean::new(true),
        try
            dirPermissions::checkFolderViewPermission(ODBCConnection, DirId, UserId)
        catch _ do
            Request:status := status_401_unauthorized,
            Success:setFalse()
        end try,
        if Success:isTrue() then
            Ext = mimeTypes::getExtByMimeType(MIME),
            FileName = string::concat(file_path, ResId),
            FileNameExt = fileName::setExtension(FileName, Ext),
            if file::existExactFile(FileNameExt) and
                file::getFileProperties(FileNameExt, _Attributes, _Size, _CreationTime, _LastAccess, LastChanged) and LastChanged = DateTime
            then
                Data = file::readBinary(FileNameExt),
                Resource = requestHandler_stream::binaryData(Data),
                if not(notCompressable(MIME)) then
                    Request:responseHeaders:set(http::header_contentEncoding, "gzip")
                end if
            else
                tuple(_MIME, Data) = resourceManager::getData(ODBCConnection, ResId, UserId),
                Resource = requestHandler_stream::binaryData(Data),
                file::writeBinary(FileNameExt, Data),
                if not(notCompressable(MIME)) and contentCompressor:tryCompress("", FileNameExt, CompressedFileName) then
                    file::move(CompressedFileName, FileNameExt)
                end if,
                file::setFileTime(FileNameExt, DateTime, DateTime, DateTime)
            end if
        else
            Resource = requestHandler_stream::stringData(nullString)
        end if.

%=====================================================================================================
% List here all not compressable files based on MIME type
%=====================================================================================================
class predicates
    notCompressable : (string MIME) determ.
clauses
    notCompressable("image/jpeg").

%=====================================================================================================
% Get user Id from token
% Try get token from Authorization header first, then from Cookie
%=====================================================================================================
class predicates
    tryGetUserId : (httpServerApi\request Request, odbcConnection ODBCConnection) -> integer UserId determ.
clauses
    tryGetUserId(Request, ODBCConnection) = UserId :-
        Headers = Request:headers,
        if AuthHeader = Headers:tryGet(http::header_authorization) and string::hasPrefix(AuthHeader, "Bearer", Bearer) and
            AccessToken = string::trim(Bearer) and tuple(UserId, _ExpiresIn, true) = sessionStore::tryValidateAccessToken(ODBCConnection, AccessToken)
        then
            succeed
        else
            RefreshToken = cookie::tryGetAuthToken(Request),
            UserID = sessionStore::tryGetUserIdForRefreshToken(ODBCConnection, RefreshToken)
        end if.

clauses
    makeThumbnail(ImageOriginal, "image/svg+xml") = ImageOriginal :-
        !.
    makeThumbnail(ImageOriginal, _) = Thumbnail :-
        Thumbnail = images::makeThumbnail(ImageOriginal).

clauses
    isImage(MimeType) :-
        string::hasPrefixIgnoreCase(MimeType, "image/", _).

class predicates
    getResourceIcon : (string MimeType) -> string.
clauses
    getResourceIcon("application/pdf") = "icons\\pdf.png" :-
        !.

    getResourceIcon("application/x-shockwave-flash") = "icons\\flash.png" :-
        !.

    getResourceIcon("application/vnd.ms-excel") = "icons\\xls.png" :-
        !.

    getResourceIcon("application/vnd.ms-word") = "icons\\doc.png" :-
        !.

    getResourceIcon("application/vnd.ms-powerpoint") = "icons\\ppt.png" :-
        !.

    getResourceIcon("application/vnd.openxmlformats-officedocument.presentationml.presentation") = "icons\\pptx.png" :-
        !.

    getResourceIcon("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet") = "icons\\xlsx.png" :-
        !.

    getResourceIcon("application/vnd.openxmlformats-officedocument.wordprocessingml.document") = "icons\\docx.png" :-
        !.

    getResourceIcon("text/javascript") = "icons\\js.png" :-
        !.

    getResourceIcon("application/x-msaccess") = "icons\\database.png" :-
        !.

    getResourceIcon("application/octet-stream") = "icons\\binary.png" :-
        !.

    getResourceIcon("application/zip") = "icons\\archive.png" :-
        !.

    getResourceIcon("application/gzip") = "icons\\archive.png" :-
        !.

    getResourceIcon("application/x-tar") = "icons\\archive.png" :-
        !.

    getResourceIcon("application/x-rar-compressed") = "icons\\archive.png" :-
        !.

    getResourceIcon("application/x-7z-compressed") = "icons\\archive.png" :-
        !.

    getResourceIcon("text/plain") = "icons\\txt.png" :-
        !.

    getResourceIcon("text/html") = "icons\\html.png" :-
        !.

    getResourceIcon("application/vnd.ms-fontobject") = "icons\\font.png" :-
        !.

    getResourceIcon("application/x-font-sfnt") = "icons\\font.png" :-
        !.

    getResourceIcon("application/x-font-woff") = "icons\\font.png" :-
        !.

    getResourceIcon("image/jpeg") = "icons\\jpeg.png" :-
        !.

    getResourceIcon("image/gif") = "icons\\gif.png" :-
        !.

    getResourceIcon("image/bmp") = "icons\\bmp.png" :-
        !.

    getResourceIcon("image/png") = "icons\\png.png" :-
        !.

    getResourceIcon("image/x-icon") = "icons\\icon.png" :-
        !.

    getResourceIcon(MimeType) = "icons\\video.png" :-
        string::hasPrefix(MimeType, "video/", _),
        !.

    getResourceIcon(MimeType) = "icons\\audio.png" :-
        string::hasPrefix(MimeType, "audio/", _),
        !.

    getResourceIcon(MimeType) = "icons\\image.png" :-
        string::hasPrefix(MimeType, "image/", _),
        !.

    getResourceIcon(_) = "icons\\document.png".

clauses
    uploadPostProcessor(Request, requestHandler_stream::stringData("upload"), core::binary(PostData)) = Resource :-
        ODBCConnection = dbManagement::getODBCConnection(),
        try
            UserId = tryGetUserId(Request, ODBCConnection),
            ResId = processFormData(ODBCConnection, UserId, PostData),
            !,
            Request:status := status_200_ok,
            Json = jsonObject::new(),
            Json:set_string("resid", ResID),
            Resource = requestHandler_stream::stringData(json::asString(json::o(Json)))
        catch _TraceId do
            !,
            Request:status := status_403_forbidden,
            Resource = requestHandler_stream::stringData(nullString)
        finally
            ODBCConnection:disconnect()
        end try.

    uploadPostProcessor(Request, _Input, _PostData) = Resource :-
        Request:status := status_404_notFound,
        log::write(log::warn, "Wrong parameters for Resource upload"),
        Resource = requestHandler_stream::stringData(nullString).

%constants
%    couldNotGetUser = "Could not get user".
%class predicates
%    getUserId : (odbcConnection ODBCConnection, httpServerApi\request Request) -> integer UserId.
%clauses
%    getUserId(ODBCConnection, Request) = UserId :-
%        Headers = Request:headers,
%        if AuthHeader = Headers:tryGet(http::header_authorization) and string::hasPrefix(AuthHeader, "Bearer", Bearer) then
%            AccessToken = string::trim(Bearer),
%            tuple(UserID, _ExpiresIn, true) = sessionStore::tryValidateAccessToken(ODBCConnection, AccessToken)
%            orelse
%            serviceException::userError(couldNotGetUser)
%        else
%            serviceException::userError(couldNotGetUser)
%        end if.
class predicates
    processFormData : (odbcConnection ODBCConnection, integer UserId, binary PostData) -> string ResId determ.
    tryGetFormBoundary : (binary PostData) -> string8 Boundary determ.

clauses
    processFormData(ODBCConnection, UserId, PostData) = ResId :-
        FormBoundary = tryGetFormBoundary(PostData),
        ParmList = postString2ParmList(FormBoundary, PostData),
        Operation = tryGetStringFromParmList("operation", ParmList),
        MimeType = tryGetStringFromParmList("Content-Type", ParmList),
        FileName = tryGetStringFromParmList("fileInput", ParmList),
        Name = if N = tryGetStringFromparmList("name", ParmList) then N else FileName end if,
        Data = tryGetBinaryFromParmList(FileName, ParmList),
        if "save" = Operation then
            SaveToFileName = tryGetStringFromParmList("file", ParmList),
            FullFileName = string::concat(file_path_uploaded_files, SaveToFileName),
            file::writeBinary(FullFileName, Data),
            ResId = ""
        else
            appPermissions::checkPermission(ODBCConnection, UserID, appPermissions::permission_EditResources),
            if "create" = Operation then
                DirId = tryGetIntegerFromParmList("dirid", ParmList),
                ResId =
                    transactionFunc(ODBCConnection,
                        {  = ResId :-
                            if ResID = resourceManager::tryGetResID(ODBCConnection, Name, DirId) then
                                resourceManager::updateData(ODBCConnection, Name, ResId, UserID, MimeType, Data)
                            else
                                resourceManager::resource(ResId, _, _, _, _, _) = resourceManager::create(ODBCConnection, DirId, Name, UserId),
                                resourceManager::updateData(ODBCConnection, Name, ResId, UserId, MimeType, Data)
                            end if
                        })
            else
                ResId = tryGetStringFromParmList("resid", ParmList),
                transaction(ODBCConnection, {  :- resourceManager::updateData(ODBCConnection, Name, ResId, UserId, MimeType, Data) })
            end if
        end if.

    % See the comment on the same predicate in CustomerPortal's attachmentStreamSupport: allocHeap left
    % the terminating byte undefined and the block was never freed.  This copy carries further than
    % that one - /resources/upload is the resource upload path for every application, not one of them.
    tryGetFormBoundary(PostData) = Boundary :-
        Pos = binary::search(PostData, $[0xD, 0xA]),
        Boundary = string8::copyFromBuffer(convert(pointer, PostData), Pos).

class predicates
    tryGetIntegerFromParmList : (string ParameterName, namedValue* Parameters) -> integer Val determ.
    tryGetStringFromParmList : (string ParameterName, namedValue* Parameters) -> string Val determ.
    tryGetBinaryFromParmList : (string ParameterName, namedValue* Parameters) -> binary Val determ.

clauses
    tryGetIntegerFromParmList(ParmName, ParmList) = toterm(SVal) :-
        string(SVal) = namedValue::tryMapLookUp(ParmList, ParmName),
        SVal >< "".

    tryGetStringFromParmList(ParmName, ParmList) = Val :-
        string(Val) = namedValue::tryMapLookUp(ParmList, ParmName),
        !.

    tryGetBinaryFromParmList(ParmName, ParmList) = Val :-
        binary(Val) = namedValue::tryMapLookUp(ParmList, ParmName),
        !.

class predicates
    postString2ParmList : (string8 Boundary, binary BinaryData) -> namedValue* ParmList.
clauses
    postString2ParmList(Boundary, Binary) = ParmList :-
        Len = string8::length(Boundary),
        BinSize = binary::getSize(Binary),
        BinList = binary2MP_list(convert(pointer, Binary), BinSize, uncheckedConvert(pointer, Boundary), Len, []),
        ParmList = binList2ParmList(BinList, []).

domains
    memoryPiece = mp(pointer Address, byteCount Size).

class predicates
    binary2MP_list : (pointer Binary, byteCount Size, pointer Boundary, byteCount BoundaryLen, memoryPiece* Temp) -> memoryPiece* List.
clauses
    binary2MP_list(Binary, BinSize, Boundary, Len, Temp) = List :-
        Pos = memory::search(Binary, BinSize, Boundary, Len),
        !,
        NextOffset = Pos + Len + crlf_size,
        List = binary2MP_list(memory::pointerAdd(Binary, NextOffset), BinSize - NextOffset, Boundary, Len, [mp(Binary, Pos) | Temp]).

    binary2MP_list(_Binary, _BinSize, _, _, List) = List.

class predicates
    binList2ParmList : (memoryPiece* PostString, namedValue* Temp) -> namedValue* ParmList.
clauses
    binList2ParmList([MemPart | Tail], Temp) = ParmList :-
        NewTemp = extractParameters(MemPart, Temp),
        ParmList = binList2ParmList(Tail, NewTemp).

    binList2ParmList([], ParmList) = ParmList.

domains
    pCRLF = align 1 pCRLF(char8 CR, char8 LF).

constants
    crlf : pCRLF = pCRLF(0xD, 0xA).
    crlf_size = 2.

class predicates
    getLine : (memoryPiece MP1, string Line [out], charCount Length [out], memoryPiece MP0 [out]).
clauses
    getLine(mp(Pointer, Size), Line, Pos, mp(NextLine, RestSize)) :-
        Pos = convert(charCount, memory::search(Pointer, Size, uncheckedConvert(pointer, crlf), crlf_size)),
        !,
        Line = mapToUnicodeString(Pointer, Pos),
        NextLinePos = Pos + crlf_size,
        NextLine = memory::pointerAdd(Pointer, NextLinePos),
        RestSize = Size - NextLinePos.

    getLine(MP, "", 0, MP).

constants
    contentDisposition = "Content-Disposition: form-data; name=\"".
    contentDisposition_len = 38.
    %string::length(contentDisposition)

class predicates
    extractParameters : (memoryPiece MP, namedValue* Temp) -> namedValue* Temp.
clauses
    extractParameters(MemPart, Temp) = NewTemp :-
        getLine(MemPart, Line, Length, NextMP),
        Length > contentDisposition_len,
        string::front(Line, contentDisposition_len, ContDesp, NameRest),
        ContDesp = contentDisposition,
        Pos = string::searchChar(NameRest, '\"', string::caseSensitive()),
        !,
        string::front(NameRest, Pos, Name, Rest),
        NewTemp = getValue(Rest, Name, Temp, NextMP).

    extractParameters(_, Temp) = Temp.

constants
    filenameEqualQuote = @[filename="].
    filenameEqualQuote_len = 10.

class predicates
    getValue : (string Rest, string Name, namedValue* Temp, memoryPiece MP) -> namedValue* ParmList.
clauses
    getValue(RestLine, Name, Temp, MemPart) = ParmList :-
        Pos = string::search(RestLine, filenameEqualQuote, string::caseSensitive()),
        !,
        string::front(RestLine, Pos + filenameEqualQuote_len, _FN, FilenameRest),
        Filename = getFilename(FilenameRest),
        getLine(MemPart, ContentTypeLine, Length, NextMP),
        Type = getContentType(ContentTypeLine, Length),
        mp(Pointer, Size) = fastForwardCRLF(NextMP),
        Contents = binary::createAtomicFromPointer(Pointer, Size - 2),
        %CRLF--
        ParmList = [namedValue("Content-Type", string(Type)), namedValue(Name, string(Filename)), namedValue(Filename, binary(Contents)) | Temp].

    getValue(_, Name, Temp, MP) = [namedValue(Name, string(Value)) | Temp] :-
        mp(Pointer, Size) = fastForwardCRLF(MP),
        Value = mapToUnicodeString(Pointer, Size - 2),
        %'CRLF--'
        fileSystem_api::crlf_lf(Value).
        %if needed

class predicates
    fastForwardCRLF : (memoryPiece MP) -> memoryPiece Next.
clauses
    fastForwardCRLF(mp(Pointer, Size)) = mp(NextPos, Size - crlf_size) :-
        crlf = uncheckedConvert(pCRLF, Pointer),
        !,
        NextPos = memory::pointerAdd(Pointer, crlf_size).

    fastForwardCRLF(_) = _ :-
        exception::raise_error("wrong header format or not supported").

class predicates
    getFilename : (string LineRest) -> string Name.
clauses
    getFilename(LineRest) = Name :-
        Length = string::length(LineRest),
        string::front(LineRest, Length - 1, Name, LastChar),
        LastChar = @["],
        !.

    getFilename(Name) = Name.

constants
    contentType = "Content-Type: ".
    contentType_len = 14.

class predicates
    getContentType : (string Line, charCount Length) -> string Type.
clauses
    getContentType(Line, Length) = Type :-
        Length > contentType_len,
        string::front(Line, contentType_len, ContentType, Type),
        ContentType = contentType,
        !.

    getContentType(Line, _) = _ :-
        exception::raise_errorf("no type for file: '%s'", Line).

class predicates
    mapToUnicodeString : (pointer AnsiString, charCount Length) -> string Unicode.
clauses
    mapToUnicodeString(Ansi, Length) = Unicode :-
        Unicode = memory::allocString(Length, memory::contextType_cgi),
        string8_api::toWideChar(core::utf8, uncheckedConvert(string8, Ansi), convert(byteCount, Length), Unicode, Length).

end implement resourceStreamSupport
