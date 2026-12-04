% Copyright PDC

namespace wwPlatform

class images
    open core

predicates
    makeThumbnail : (binary OriginalImage) -> binary Thumbnail.
    getImageDimensions96DPI : (binary OriginalImage, real DisplayPixelRation, integer Width [out], integer Height [out]) determ.
    % @short - Get Image width and Height converted to 96DPI
    % DisplayRation is get from the client and is 1 for standard displays, 2 for HiDPI displays such as AApple Retina
    % Also it depends on browser Zoom factor
    % @end

predicates
    gdiplus_startup : () -> unsigned Token.
    gdiplus_shutdown : (unsigned Token).

domains
    gpImage = handle.
    % @short See GpImage in MSDN.
    % @end

domains
    gpGraphics = handle.
    % @short See GpGraphics in MSDN.
    % @end

domains
    encoderParameter = encoderParameter(nativeGuid GUID [inline], positive NumberOfValues, unsigned ValueType, pointer ValueArray).

predicates
    createFromBinary : (binary) -> gpImage.
    createFromStream : (iStream_native) -> gpImage.

predicates
    saveToStream : (gpImage ImageHandle, iStream_native Stream, nativeGuid ClsIdEncoder, encoderParameter* EncoderParameters).

predicates
    disposeImage : (gpImage).

constants
    jpegEncoderCLSID : guid = "{557cf401-1a04-11d3-9a73-0000f81ef32e}".

end class images
