% Copyright PDC

namespace wwPlatform

implement images
    open core

clauses
    makeThumbnail(ImageOriginal) = Thumbnail :-
        Token = gdiplus_startup(),
        try
            OriginalHandle = createFromBinary(ImageOriginal),
            NullCallback = uncheckedConvert(getThumbnailImageAbort, null),
            ThumbnailHandle = getThumbnailImage(OriginalHandle, 120, 120, NullCallback, null),
            OutputStream = outputStream_binary::new(),
            OutputStreamNative = iStream_stream::new_outputStream(OutputStream),
            saveToStream(ThumbnailHandle, OutputStreamNative, guid::toNativeGuid(jpegEncoderCLSID), []),
            OutputStream:flush(),
            Thumbnail = OutputStream:getBinary(),
            disposeImage(OriginalHandle),
            disposeImage(ThumbnailHandle),
            OutputStream:close()
        finally
            gdiplus_shutdown(Token)
        end try.

clauses
    getImageDimensions96DPI(OriginalImage, DisplayRatio, Width, Height) :-
        Token = gdiplus_startup(),
        try
            GpImage = createFromBinary(OriginalImage),
            checkStatus(gdipGetImageHorizontalResolution(GpImage, DpiX)),
            checkStatus(gdipGetImageVerticalResolution(GpImage, DpiY)),
            checkStatus(gdipGetImageDimension(GpImage, OriginalWidth, OriginalHeight)),
            Width = math::floor(OriginalWidth * (96 / DpiX) / DisplayRatio),
            Height = math::floor(OriginalHeight * (96 / DpiY) / DisplayRatio),
            disposeImage(GpImage)
        catch _ do
            fail
        finally
            gdiplus_shutdown(Token)
        end try.

/******************************************************************************
   GDI+ initialization
******************************************************************************/
class predicates
    startup : (gdiplusStartupInput InputStructure) -> unsigned Token.
clauses
    gdiplus_startup() = startup(gdiplusStartupInput(1, uncheckedConvert(debugEventProc, null), b_false, b_false)).

    gdiplus_shutdown(Token) :-
        gdiplusShutdown(Token).

clauses
    startup(InputStructure) = Token :-
        checkStatus(gdiplusStartup(Token, InputStructure, uncheckedConvert(gdiplusStartupOutput, 0))).

class predicates
    checkStatus : (gpStatus Status) [programpoint].
    checkStatusWithFile : (gpStatus Status, string Filename) [programpoint].

clauses
    checkStatus_explicit(PP, Status) :-
        checkStatusWithFile_explicit(PP, Status, "").

clauses
    checkStatusWithFile_explicit(_, ok, _) :-
        !.

    checkStatusWithFile_explicit(PP, Status, Filename) :-
        ErrorCode = exception::getLastError(),
        programPoint(_, Predicate, _) = PP,
        P1 = if 0 <> ErrorCode then exception::addErrorCode(ErrorCode, []) else [] end if,
        StatusMessage = tryGetStatusMessage(Status) otherwise "Unknown status code",
        P0 =
            [
                namedValue(exception::apiFunctionName_parameter, string(Predicate)),
                namedValue("StatusCode", integer(Status)),
                namedValue("StatusMessage", string(StatusMessage)) |
                P1
            ],
        P = if "" = Filename then P0 else [namedValue("Filename", string(Filename)) | P0] end if,
        exception::raiseDetailed_explicit(PP, gdiplusException, P).

class predicates
    tryGetStatusMessage : (gpStatus Status) -> string Message determ.
clauses
    tryGetStatusMessage(genericError) = "GenericError".
    tryGetStatusMessage(invalidParameter) = "InvalidParameter".
    tryGetStatusMessage(outOfMemory) = "OutOfMemory".
    tryGetStatusMessage(objectBusy) = "ObjectBusy".
    tryGetStatusMessage(insufficientBuffer) = "InsufficientBuffer".
    tryGetStatusMessage(notImplemented) = "NotImplemented".
    tryGetStatusMessage(win32error) = "Win32Error".
    tryGetStatusMessage(wrongState) = "WrongState".
    tryGetStatusMessage(aborted) = "Aborted".
    tryGetStatusMessage(fileNotFound) = "FileNotFound".
    tryGetStatusMessage(valueOverflow) = "ValueOverflow".
    tryGetStatusMessage(accessDenied) = "AccessDenied".
    tryGetStatusMessage(unknownImageFormat) = "UnknownImageFormat".
    tryGetStatusMessage(fontFamilyNotFound) = "FontFamilyNotFound".
    tryGetStatusMessage(fontStyleNotFound) = "FontStyleNotFound".
    tryGetStatusMessage(notTrueTypeFont) = "NotTrueTypeFont".
    tryGetStatusMessage(unsupportedGdiplusVersion) = "UnsupportedGdiplusVersion".
    tryGetStatusMessage(gdiplusNotInitialized) = "GdiplusNotInitialized".
    tryGetStatusMessage(propertyNotFound) = "PropertyNotFound".
    tryGetStatusMessage(propertyNotSupported) = "PropertyNotSupported".
    tryGetStatusMessage(profileNotFound) = "ProfileNotFound".

/******************************************************************************
   Create Image object and handle
******************************************************************************/
clauses
    createFromStream(Stream) = NativeImage :-
        checkStatus(gdipLoadImageFromStream(Stream, NativeImage)).

clauses
    createFromBinary(Bin) = ImageHandle :-
        IStream = iStream_api::createStream(Bin),
        try
            ImageHandle = createFromStream(IStream)
        finally
            _ = IStream:release()
        end try.

clauses
    saveToStream(NativeImage, Stream, ClsIdEncoder, EncoderParameters) :-
        checkStatus(gdipSaveImageToStream(NativeImage, Stream, ClsIdEncoder, toEncoderParameters(EncoderParameters))).

class predicates
    toEncoderParameters : (encoderParameter*) -> encoderParameters.
clauses
    toEncoderParameters([]) = uncheckedConvert(encoderParameters, null) :-
        !.

    toEncoderParameters(EPL) = uncheckedConvert(encoderParameters, EPS) :-
        Count = list::length(EPL),
        EPS = memory::allocHeap(sizeOfDomain(unsigned) + sizeOfDomain(encoderParameter) * Count),
        memory::setUnsigned(EPS, convert(unsigned, Count), EPSArray),
        memory::fillArray(EPSArray, EPL, sizeOfDomain(encoderParameter), { (P, E) :- memory::copyTo(uncheckedConvert(encoderParameter, P), E) }).

class predicates
    getThumbnailImage : (gpImage OriginalImage, unsigned ThumbWidth, unsigned ThumbHeight, getThumbnailImageAbort AbortCB, pointer CallBackData)
        -> gpImage ThumbImage.
clauses
    getThumbnailImage(NativeImage, ThumbWidth, ThumbHeight, AbortCB, CallBackData) = NativeThumbImage :-
        checkStatus(gdipGetImageThumbnail(NativeImage, ThumbWidth, ThumbHeight, NativeThumbImage, AbortCB, CallBackData)).

clauses
    disposeImage(NativeImage) :-
        if memory::isReadable(uncheckedConvert(pointer, NativeImage)) then
            _ = gdipDisposeImage(NativeImage)
        end if.

/******************************************************************************
   Declarations of native fucntions and structures
******************************************************************************/
domains
    gpStatus = integer.

constants
    ok : gpStatus = 0.
    genericError : gpStatus = 1.
    invalidParameter : gpStatus = 2.
    outOfMemory : gpStatus = 3.
    objectBusy : gpStatus = 4.
    insufficientBuffer : gpStatus = 5.
    notImplemented : gpStatus = 6.
    win32error : gpStatus = 7.
    wrongState : gpStatus = 8.
    aborted : gpStatus = 9.
    fileNotFound : gpStatus = 10.
    valueOverflow : gpStatus = 11.
    accessDenied : gpStatus = 12.
    unknownImageFormat : gpStatus = 13.
    fontFamilyNotFound : gpStatus = 14.
    fontStyleNotFound : gpStatus = 15.
    notTrueTypeFont : gpStatus = 16.
    unsupportedGdiplusVersion : gpStatus = 17.
    gdiplusNotInitialized : gpStatus = 18.
    propertyNotFound : gpStatus = 19.
    propertyNotSupported : gpStatus = 20.
    profileNotFound : gpStatus = 21.
    % @short Status return values from GDI+ methods
    % @end

domains
    debugEventLevel = integer.
    % @short See DebugEventLevel in MSDN.
    % @end

domains
    gdiplusStartupInput =
        gdiplusStartupInput(
            unsigned GdiPlusVersion,
            debugEventProc DebugEventCallback,
            booleanInt SuppressBackgroundThread,
            booleanInt SuppressExternalCodecs).
    % @short See GdiplusStartupInput in MSDN.
    % @end

domains
    gdiplusStartupOutput = gdiplusStartupOutput(notificationHookProc HookProc, notificationUnhookProc UnhookProc).
    % @short See GdiplusStartupOutput in MSDN.
    % @end

domains
    debugEventProc = (debugEventLevel Level, string8 Message) language stdcall.
    % @short See DebugEventProc in MSDN.
    % @end

domains
    notificationHookProc = (unsignedNative Token [out]) -> gpStatus Status language stdcall.
    notificationUnhookProc = (unsignedNative Token) language stdcall.

domains
    imageAbort = (pointer CallbackData) -> booleanInt Abort language stdcall.
    % @short See ImageAbort in MSDN.
    % @end

domains
    getThumbnailImageAbort = imageAbort.
    % @short See GetThumbnailImageAbort in MSDN.
    % @end

domains
    %    encoderParameters = pointer.
    encoderParameters =
        encoderParameters(
            positive Count,
            encoderParameter EncoderParameterArray
                [inline
                    /*first of array of length count */
                    ]).
    % @short See EncoderParameters in MSDN.
    % @end

class predicates
    gdiplusStartup : (unsigned Token [out], gdiplusStartupInput Input, gdiplusStartupOutput Output) -> gpStatus Status language apicall.
    % @short See GdiplusStartup in MSDN.
    % @end
    gdiplusShutdown : (unsigned Token) language apicall.
    % @short See GdiplusShutdown in MSDN.
    % @end

class predicates
    gdipGetImageDimension : (gpImage Image, real32 Width [out], real32 Height [out]) -> gpStatus Status language apicall.
    % @short See GdipGetImageDimension in MSDN.
    % @end

class predicates
    gdipGetImageHorizontalResolution : (gpImage Image, real32 Resolution [out]) -> gpStatus Status language apicall.
    % @short See GdipGetImageHorizontalResolution in MSDN.
    % @end

class predicates
    gdipGetImageVerticalResolution : (gpImage Image, real32 Resolution [out]) -> gpStatus Status language apicall.
    % @short See GdipGetImageVerticalResolution in MSDN.
    % @end

class predicates
    gdipLoadImageFromStream : (iStream_native Stream, gpImage Image [out]) -> gpStatus Status language apicall.
    % @short See GdipLoadImageFromStream in MSDN.
    % @end

class predicates
    gdipSaveImageToStream : (gpImage Image, iStream_native Stream, nativeGuid ClsidEncoder, encoderParameters EncoderParams) -> gpStatus Status
        language apicall.
    % @short See GdipSaveImageToStream in MSDN.
    % @end

class predicates
    gdipGetImageThumbnail : (gpImage Image, unsigned ThumbWidth, unsigned ThumbHeight, gpImage ThumbImage [out], getThumbnailImageAbort Callback,
        pointer CallbackData) -> gpStatus Status language apicall.
    % @short See GdipGetImageThumbnail in MSDN.
    % @end

class predicates
    gdipDisposeImage : (gpImage Image) -> gpStatus Status language apicall.
    % @short See GdipDisposeImage in MSDN.
    % @end

constants
    gdiplusException : exception = exception(class_name(), constant_name(), "GDI+ exception").
    % @short GDI+ exception
    % @end

end implement images
