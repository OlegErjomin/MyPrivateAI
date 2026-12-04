% Copyright PDC

namespace wwPlatform

class contentCompress : contentCompress
    open core

constructors
    new : (string CompressRootPath, integer CompressThreshold).

predicates
    getDefaultCompressTempFolder : (string AppName, optional{string} TempFolder) -> string Path.

end class contentCompress