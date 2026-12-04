% Copyright PDC

namespace wwPlatform

interface requestHandler_stream supports httpServerApi\requestHandler
    open core

domains
    result =
        filename(string Filename);
        stringData(string Data);
        binaryData(binary Data);
        binaryDataFileName(binary Data, string FileName).
    mapTo = tuple{result Resource, string ContentType, string CharSetOpt, boolean KnownResource}.
    resourceMapper = (httpServerApi\request Request) -> mapTo MapTo determ.
    exportMapper = (httpServerApi\request Request) -> mapTo MapTo determ.
    importMapper = (httpServerApi\request Request) -> mapTo MapTo determ.
    postProcessor = (httpServerApi\request Request, result Input, core::value PostData) -> result Output.

properties
    postProcessor : postProcessor.
    customHttpHeaders : tuple{string Name, string Value}*.

end interface requestHandler_stream
