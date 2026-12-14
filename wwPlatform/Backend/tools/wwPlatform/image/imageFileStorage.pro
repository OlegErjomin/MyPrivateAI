% Copyright PDC

namespace wwPlatform

implement imageFileStorage
    open core

facts
    rootPath : string := "".

clauses
    new(StorageRootPath) :-
        rootPath := StorageRootPath.

clauses
    update(Name, Kind, MIME, Data, _) :-
        Path = fileName::normalize(string::concat(rootPath, "\\", Kind)),
        createDirectory(Path),
        Ext = mimeTypes::getExtByMimeType(MIME),
        FileName = fileName::setExtension(Name, Ext),
        FullName = filename::setPath(FileName, Path),
        file::writeBinary(FullName, Data).

clauses
    delete(Name, Kind) :-
        Path = fileName::normalize(string::concat(rootPath, "\\", Kind)),
        directory::forAllFiles(Path, { (FileName) :- file::delete(FileName) }, string::concat(Name, ".*"), false).

clauses
    rename(OldName, Kind, NewName, _) :-
        Path = fileName::normalize(string::concat(rootPath, "\\", Kind)),
        directory::forAllFiles(Path,
            { (OldFileName) :-
                NewFileName = filename::setName(OldFileName, NewName),
                file::move(OldFileName, NewFileName)
            },
            string::concat(OldName, ".*"), false).

clauses
    getAll(Kind) = List :-
        Path = fileName::normalize(string::concat(rootPath, "\\", Kind)),
        List0 =
            [ Name ||
                FullFileName = directory::getFilesInDirectory_nd(Path),
                Name = filename::getName(FullFileName)
            ],
        List = list::removeDuplicatesEq({ (El1, El2) :- string::compareIgnoreCase(El1, El2) = equal }, List0).

clauses
    get(Name, Kind) = tuple(Mime, Image) :-
        Path = fileName::normalize(string::concat(rootPath, "\\", Kind)),
        WildCard = string::concat(Name, ".*"),
        FileNameList = [ NameFound || NameFound = directory::getFilesInDirectory_nd(Path, WildCard) ],
        [FirstFile | _] = FileNameList,
        % always get the first file with such name, regardless of extension
        !,
        Ext = filename::getExtension(FirstFile),
        Mime = mimeTypes::getMimeTypeByExt(Ext),
        FullFileName = filename::setPath(FirstFile, Path),
        Image = file::readBinary(FullFileName).

    get(_Name, _Kind) = tuple("application/octet-stream", binary::createAtomic(1)).

class predicates
    createDirectory : (string Path).
clauses
    createDirectory(Path) :-
        if not(directory::existExactDirectory(Path)) then
            directory::makeDirectoryPath(Path)
        end if.

end implement imageFileStorage
