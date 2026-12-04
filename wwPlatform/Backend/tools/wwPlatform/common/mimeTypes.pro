% Copyright PDC

namespace wwPlatform

implement mimeTypes

class facts
    wellKnownMimeTypes : (string Mime, string Extension) nondeterm.

clauses
    wellKnownMimeTypes("application/x-shockwave-flash", "swf").
    wellKnownMimeTypes("application/pdf", "pdf").
    wellKnownMimeTypes("video/x-msvideo", "avi").
    wellKnownMimeTypes("text/csv", "csv").
    wellKnownMimeTypes("application/x-msaccess", "mdb").
    wellKnownMimeTypes("application/vnd.ms-excel", "xls").
    wellKnownMimeTypes("application/vnd.openxmlformats-officedocument.presentationml.presentation", "pptx").
    wellKnownMimeTypes("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet", "xlsx").
    wellKnownMimeTypes("application/vnd.openxmlformats-officedocument.wordprocessingml.document", "docx").
    wellKnownMimeTypes("application/vnd.ms-powerpoint", "ppt").
    wellKnownMimeTypes("image/bmp", "bmp").
    wellKnownMimeTypes("image/prs.btif", "btif").
    wellKnownMimeTypes("image/cgm", "cgm").
    wellKnownMimeTypes("image/x-cmx", "cmx").
    wellKnownMimeTypes("image/vnd.dece.graphic", "uvi").
    wellKnownMimeTypes("image/vnd.djvu", "djvu").
    wellKnownMimeTypes("image/vnd.dwg", "dwg").
    wellKnownMimeTypes("image/vnd.xiff", "xiff").
    wellKnownMimeTypes("image/vnd.fpx", "fpx").
    wellKnownMimeTypes("image/vnd.net-fpx", "npx").
    wellKnownMimeTypes("image/x-freehand", "fh").
    wellKnownMimeTypes("image/gif", "gif").
    wellKnownMimeTypes("image/x-icon", "ico").
    wellKnownMimeTypes("image/ief", "ief").
    wellKnownMimeTypes("image/jpeg", "jpeg").
    wellKnownMimeTypes("image/vnd.ms-modi", "mdi").
    wellKnownMimeTypes("image/x-pcx", "pcx").
    wellKnownMimeTypes("image/x-pict", "pic").
    wellKnownMimeTypes("image/png", "png").
    wellKnownMimeTypes("image/x-portable-pixmap", "ppm").
    wellKnownMimeTypes("image/svg+xml", "svg").
    wellKnownMimeTypes("image/tiff", "tiff").
    wellKnownMimeTypes("image/webp", "webp").
    wellKnownMimeTypes("image/vnd.dxf", "dxf").
    wellKnownMimeTypes("application/octet-stream", "bin").
    wellKnownMimeTypes("text/plain", "txt").
    wellKnownMimeTypes("text/html", "htm").
    wellKnownMimeTypes("text/html", "html").
    wellKnownMimeTypes("text/javascript", "js").
    wellKnownMimeTypes("text/css", "css").
    wellKnownMimeTypes("application/vnd.ms-fontobject", "eot").
    wellKnownMimeTypes("application/x-font-sfnt", "ttf").
    wellKnownMimeTypes("application/x-font-woff", "woff").
    wellKnownMimeTypes("application/x-zip-compressed", "zip").
    wellKnownMimeTypes("font/woff2", "woff2").

clauses
    getExtByMimeType(Mime) = Ext :-
        wellKnownMimeTypes(Mime, Ext),
        !.

    getExtByMimeType(_Mime) = "".

    getMimeTypeByExt(Ext) = Mime :-
        LExt = string::toLowerCase(Ext),
        wellKnownMimeTypes(Mime, LExt),
        !.

    getMimeTypeByExt(_) = "".

end implement mimeTypes
