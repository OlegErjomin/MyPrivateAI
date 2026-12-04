% Copyright PDC

namespace wwPlatform

class mimeTypes

predicates
    getExtByMimeType : (string Mime) -> string Ext.
    getMimeTypeByExt : (string Ext) -> string Mime.

end class mimeTypes