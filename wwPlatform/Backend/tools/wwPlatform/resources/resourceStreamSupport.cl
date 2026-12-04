% Copyright PDC

namespace wwPlatform

class resourceStreamSupport

predicates
    init : (string FilePath, string ClientPath).

predicates
    setBaseUrl : (string).

predicates
    makeThumbnail : (binary, string MimeType) -> binary.

predicates
    isImage : (string MimeType) determ.

predicates
    resourceMapper : requestHandler_stream::resourceMapper.

predicates
    uploadPostProcessor : requestHandler_stream::postProcessor.

end class resourceStreamSupport
