% Copyright PDC

namespace wwPlatform

implement requestHandler_stream
    open core, http, httpServerApi\, pfc\log\

facts
    resourceMapper : resourceMapper.
    authorizer : requestHandler::authorizer := {  :- succeed }.
    postProcessor : postProcessor := { (_Request, Input, _PostData) = Input }.
    customHttpHeaders : tuple{string Name, string Value}* := [].

clauses
    new(ResourceMapper) :-
        resourceMapper := ResourceMapper.

% @end
clauses
    handleRequest(Request) :-
        ResponseHeaders = Request:responseHeaders,
        ResponseHeaders:set(header_contentType, "text/plain"),
        % default
        setDefaultResponseHeaders(ResponseHeaders),
        % add custom headers
        foreach tuple(Name, Value) in customHttpHeaders do
            ResponseHeaders:set(Name, Value)
        end foreach,
        if "OPTIONS" = Request:method then
            Request:response_string_async(nullString)
        elseif "POST" = Request:method and tuple(RequestedResource, ContentType, CharSet, KnownResource) = safeResourceMapper(Request) then
            ResourceBeforeProcessing = processPostGet(Request, ResponseHeaders, RequestedResource, ContentType, CharSet, KnownResource),
            if string::hasPrefixIgnoreCase(ContentType, "multipart/form-data", _) then
                BinaryBody = Request:readBodyBinary_async(),
                Resource = postProcessor(Request, ResourceBeforeProcessing, core::binary(BinaryBody)),
                write_resource_async(Request, Resource)
            else
                Body = Request:readBody_async(),
                if RequestedResource = stringData("getscreenshot") then
                    ScreenShot = getScreenshot(Body),
                    Resource = binaryData(ScreenShot)
                else
                    Resource = postProcessor(Request, ResourceBeforeProcessing, core::string(Body))
                end if,
                write_resource_async(Request, Resource)
            end if
        elseif "GET" = Request:method and tuple(RequestedResource, ContentType, CharSet, KnownResource) = safeResourceMapper(Request) then
            Resource = processPostGet(Request, ResponseHeaders, RequestedResource, ContentType, CharSet, KnownResource),
            write_resource_async(Request, Resource)
        else
            Request:status := status_405_methodNotAllowed,
            Resource = stringData(nullString),
            write_resource_async(Request, Resource)
        end if.

class predicates
    setDefaultResponseHeaders : (http::headers Headers).
clauses
    setDefaultResponseHeaders(Headers) :-
        Headers:set(header_accessControlAllowOrigin, "*"),
        Headers:set(header_accessControlAllowMethods, "GET, POST"),
        Headers:set(header_accessControlAllowHeaders, "origin, content-type, Authorization").

class predicates
    setContentType : (http::headers Headers, string ContentType, string CharSet).
clauses
    setContentType(Headers, ContentType, CharSet) :-
        CT = if "" <> CharSet then string::format("%; charset=%", ContentType, CharSet) else ContentType end if,
        Headers:set(header_contentType, CT).

class predicates
    getErrorMessage : (unsigned16 Status, string Message) -> string ErrorMessage.
clauses
    getErrorMessage(Status, Message) = string::format("% - %", Status, Message).

class predicates
    processPostGet : (request Request, http::headers Headers, result RequestedResource, string ContentType, string CharSet, boolean KnownResource)
        -> result Resource.
clauses
    processPostGet(Request, ResponseHeaders, RequestedResource, ContentType, CharSet, KnownResource) = Resource :-
        ActualContentType = if ContentType = "" then "application/octet-stream" else ContentType end if,
        if RequestedResource = filename(MappedFileName) then
            if redirect_fakeMime = ContentType then
                Request:status := status_302_found,
                ResponseHeaders:set(header_location, MappedFilename),
                diagnosticsWebService::checkRemoveMissingFile(MappedFileName),
                Resource = stringData(nullString)
            elseif file::existExactFile(MappedFilename) then
                setContentType(ResponseHeaders, ActualContentType, CharSet),
                FileName = filename::getNameWithExtension(MappedFileName),
                if string::hasSuffix(FileName, "bundle.js") or string::hasSuffix(FileName, "bundle.css") then
                    ResponseHeaders:set(header_cacheControl, "private, no-cache, no-store, must-revalidate"),
                    ResponseHeaders:set(header_pragma, "no-cache"),
                    ResponseHeaders:set(header_expires, "Sat, 01 Jan 2000 00:00:00 GMT")
                end if,
                diagnosticsWebService::checkRemoveMissingFile(MappedFileName),
                Resource = filename(MappedFilename)
            else
                Request:status := status_404_notFound,
                if true = KnownResource then
                    log::write(log::debug, "Requested resource not found: ", RequestedResource),
                    diagnosticsWebService::addMissingFile(MappedFileName)
                end if,
                Error = getErrorMessage(status_404_notFound, reason_404_notFound),
                Resource = stringData(Error)
            end if
        elseif Request:status = status_404_notFound then
            Error = getErrorMessage(status_404_notFound, reason_404_notFound),
            Resource = stringData(Error)
        elseif Request:status = status_401_unauthorized then
            Resource = stringData(nullString)
        else
            if RequestedResource = stringData(Data) and string::hasPrefixIgnoreCase(Data, "<!DOCTYPE html>", _) then
                Meta = meta::getMeta(Data),
                foreach tuple(HttpEquiv, Content) in Meta do
                    ResponseHeaders:set(HttpEquiv, Content)
                end foreach
            end if,
            if RequestedResource = binaryDataFileName(_, FileName) then
                ResponseHeaders:set("Content-Disposition", string::format("filename=\"%\"", FileName))
            end if,
            setContentType(ResponseHeaders, ActualContentType, CharSet),
            Request:status := status_200_ok,
            Resource = RequestedResource
        end if.

class predicates
    getScreenshot : (string PostRequestBody) -> binary ScreenShot.
clauses
    getScreenshot(Body) = ScreenShot :-
        if json::o(O) = json::fromString(Body) then
            CookieName = O:get_string_default("authCookieName", "userToken"),
            CookiePath = O:get_string_default("authCookiePath", "/"),
            URL = O:get_string("url"),
            Size = O:get_string("size"),
            UserToken = O:get_string("userToken"),
            PageLayout = O:get_string_default("pageLayout", "portrait"),
            PageSize = O:get_string_default("pageSize", "A4"),
            OutputFormat = O:get_string_default("outputFormat", "PDF"),
            if [_W, _H] = string::split_delimiter(Size, "x") then
                TempFolder =
                    fileName::normalize(
                        string::concatWithDelimiter([directory::getLogicalDirectory(directory::commonAppData_directoryID), "PDC", "wwScreenshots"],
                            @"\")),
                ImageExt = if 'JPEG' = OutputFormat then ".jpeg" else ".png" end if,
                FileNameIMG = string::concat(TempFolder, "\\", guid::fromNativeGuid(guid::create()), ImageExt),
                FileNamePDF = filename::setExtension(FileNameIMG, "pdf"),
                % Arguments
                % - userTokenName, userTokenPath, userToken, URL, Size, FN
                CmdRender =
                    string::format("phantomjs\\bin\\phantomjs phantomjs\\scripts\\screenshot.js \"%\" \"%\" \"%\" \"%\" \"%\" \"%\" \"%\"",
                        CookieName, CookiePath, UserToken, URL, Size, FileNameIMG, OutputFormat),
                ProcessRender = useExe::new(CmdRender),
                ProcessRender:run(),
                _ = ProcessRender:wait(),
                if "PDF" = OutputFormat then
                    tuple(PageWidth, PageHeight) = tools::getPageSize(PageLayout, PageSize, 300),
                    PageGeometry = string::format("%dx%d", PageWidth, PageHeight),
                    CmdConvert =
                        string::format("phantomjs\\bin\\convert % -compress jpeg -resize % -extent % -units PixelsPerInch -density 300x300 %",
                            FileNameIMG, PageGeometry, PageGeometry, FileNamePDF),
                    ProcessConvert = useExe::new(CmdConvert),
                    ProcessConvert:run(),
                    _ = ProcessConvert:wait(),
                    ScreenShot = file::readBinary(FileNamePDF),
                    file::delete(FileNameIMG),
                    file::delete(FileNamePDF)
                else
                    ScreenShot = file::readBinary(FileNameIMG),
                    file::delete(FileNameIMG)
                end if
            else
                serviceException::frontendError("Image size is wrong. It must be width x heigth")
            end if
        else
            ScreenShot = binary::createAtomic(0)
        end if.

predicates
    safeResourceMapper : (request Request) -> mapTo MapTo determ.
clauses
    safeResourceMapper(Request) = MapTo :-
        try
            MapTo = resourceMapper(Request)
        catch TraceId do
            exception::continue_unknown(TraceId, "Exception in Resource Mapper")
        end try.

class predicates
    write_resource_async : (request Request, result Data) suspending.
clauses
    write_resource_async(Request, stringData(Str)) :-
        Request:response_string_async(Str).

    write_resource_async(Request, binaryData(Bin)) :-
        Request:response_binary_async(Bin).

    write_resource_async(Request, binaryDataFileName(Bin, _FileName)) :-
        Request:response_binary_async(Bin).

    write_resource_async(Request, filename(FileName)) :-
        Request:response_file_async(FileName).

constants
    redirect_fakeMime : string = "$redirect$".

clauses
    mkRedirect(Redirect) = tuple(filename(Redirect), redirect_fakeMime, "", true).

end implement requestHandler_stream
