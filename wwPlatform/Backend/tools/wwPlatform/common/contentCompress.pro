% Copyright PDC

namespace wwPlatform

implement contentCompress
    open core, pfc\log\

constants
    chunk_size = 16384.

facts
    compress_threshold : integer.
    compress_root_path : string.

clauses
    new(RootPath, Threshold) :-
        compress_root_path := RootPath,
        compress_threshold := Threshold.

clauses
    getDefaultCompressTempFolder(_AppName, none) =
        fileName::normalize(
            string::concatWithDelimiter([directory::getLogicalDirectory(directory::commonAppData_directoryID), "PDC", "Temporary Compressed Files"],
                @"\")).

    getDefaultCompressTempFolder(_AppName, some(TempFolder)) =
        fileName::normalize(
            string::concatWithDelimiter([directory::getLogicalDirectory(directory::commonAppData_directoryID), "PDC", TempFolder], @"\")).

constants
    mutexPrefix = "pdc_compress_%s".

clauses
    tryCompress(_SrcRootPath, SrcFileName, CompressedFileNamePath) :-
        not(directory::existExactDirectory(SrcFileName)),
        if file::existExactFile(SrcFileName) then
            file::getFileProperties(SrcFilename, _Attributes, Size, CreationTime, LastAccess, LastChanged),
            if Size <= compress_threshold then
                fail
            end if,
            %string::tryFront(SrcFileName, string::length(SrcRootPath), _First, Reduced),
            if filename::isAbsolutePath(SrcFileName) then
                SrcFileNamePath = SrcFileName
            else
                CurDir = directory::getCurrentDirectory(),
                SrcFileNamePath = filename::createPath(CurDir, SrcFileName)
            end if,
            if _ = string::search(SrcFileNamePath, @"\\") then
                CompressedFileName = string::replaceAll(SrcFileNamePath, @"\\", "$\\")
            else
                CompressedFileName = string::replaceAll(SrcFileNamePath, ":\\", "$\\")
            end if,
            CompressedFileNamePath = filename::createPath(compress_root_path, CompressedFileName),
            if existAndTheSameTime(SrcFilename, CompressedFileNamePath) then
                succeed()
            else
                MutexName = string::format(mutexPrefix, string::toLowerCase(fileName::getNameWithExtension(CompressedFileNamePath))),
                %MutexName = string::format(mutexPrefix, string::toLowerCase(compress_root_path)),
                Mutex = mutex::createNamed(MutexName),
                InputStream = inputStream_file::openFile(SrcFileName, stream::binary),
                try
                    _ = Mutex:wait(),
                    createSubdirIfNotExist(CompressedFileNamePath),
                    GzFile = zlib::gzopen(CompressedFileNamePath, string8::toASCII("wb9")),
                    try
                        foreach InputStream:repeatToEndOfStream() do
                            ReadBlock = InputStream:readBytes(chunk_size),
                            BytesRead = binary::getSize(ReadBlock),
                            Error = zlib::gzwrite(GzFile, convert(pointer, ReadBlock), uncheckedConvert(unsigned, BytesRead)),
                            if Error = 0 then
                                exception::raise_error("zlib: gzwrite() failed")
                            end if
                        end foreach
                    catch TraceID do
                        D = exception::getDescriptor_nd(TraceID),
                        D = exception::descriptor(_ClassInfo, Exception, _Kind, ExtraInfo, _, _),
                        exception::continue(TraceID, Exception, ExtraInfo)
                    finally
                        _ = zlib::gzclose(GzFile),
                        file::setFileTime(CompressedFileNamePath, CreationTime, LastAccess, LastChanged)
                    end try
                catch TraceId do
                    if D = exception::tryGetDescriptor(TraceId, runtime_exception::cannotLoadLibrary)
                        or D = exception::tryGetDescriptor(TraceId, runtime_exception::cannotGetProcAddress)
                        or D = exception::tryGetDescriptor(TraceId, exception::internal)
                    then
                        D = exception::descriptor(_ClassInfo, _Exception, _Kind, ExtraInfo, _, _),
                        Msg = exceptionDump::formatExtraInfo(ExtraInfo),
                        MessageError = string::concat("Content compress: ", Msg),
                        log::write(log::error, MessageError),
                        fail
                    end if
                finally
                    Mutex:release(),
                    Mutex:close(),
                    InputStream:close()
                end try,
                log::write(log::debug, "New File generated: ", CompressedFileNamePath)
            end if
        else
            fail
        end if.

class predicates
    createSubdirIfNotExist : (string FileName).
clauses
    createSubdirIfNotExist(FullPathName) :-
        PathName = filename::getPath(FullPathName),
        if not(directory::existExactDirectory(PathName)) then
            PathNameNormal = filename::normalize(PathName),
            directory::makeDirectoryPath(PathNameNormal)
        end if.

class predicates
    existAndTheSameTime : (string SrcFilePath, string CompressedFilePath) determ.
clauses
    existAndTheSameTime(SrcFilePath, CompressedFilePath) :-
        file::existExactFile(CompressedFilePath),
        file::getFileProperties(SrcFilePath, _, _, _, _, LastChangedOriginal),
        file::getFileProperties(CompressedFilePath, _, _, __, _, LastChangedCompressed),
        LastChangedCompressed = LastChangedOriginal.

end implement contentCompress
