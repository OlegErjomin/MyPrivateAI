implement fileGenerator
    open core


class facts
    notChangedFileCount : integer := 0.
    updateCount : integer := 0.

class facts
    destFolder : string := erroneous.
clauses
    generateFiles_dt(_, SrcPath, _) :-
        not(directory::existExactDirectory(SrcPath)),
        !,
        stdio::write("Src: ", SrcPath, " is'nt a folder!\n"),
        fail.
    generateFiles_dt(_, _, DestPath) :-
        not(directory::existExactDirectory(DestPath)),
        !,
        stdio::write("Dest: ", DestPath, " is'nt a folder!\n"),
        fail.
    generateFiles_dt(Scope, SrcPath, DestPath) :-
         parse::generatorScope := Scope,
        destFolder := DestPath,
        foreach File = directory::getFilesInDirectoryAndSub_nd(SrcPath),  Name = filename::getName(File), not(Name in ["_sgbak", "_sgvault"]),  not(string::hasPrefix(Name, "_",_))  and not(_ = string::search(File, @"\_")) do
            if string::hasPrefix(File, SrcPath, NewPath) then
                NewFile = string::concat(DestPath, NewPath)
            else
                NewFile = string::concat(DestPath, File)
            end if,
            generateFile(NewFile, File)
        end foreach,
        if updateCount > 0   then
            stdio::write(updateCount, "/", updateCount + notChangedFileCount, " files_was_updated\n")
        else
            stdio::write("all files was identical\n")
        end if.


class predicates
    generateFile:(string Dest, string Src).
clauses
    generateFile(Dest, Src) :-
        if _ = string::search(Dest, commonToken::fDatabase) then
            foreach DatabaseFormat = list::getMember_nd([parse::oracle_format, parse::ms_sql_format]) do
                DBObj = databaseToken::new(DatabaseFormat),
                genDatabase(some(DBObj), DBObj:replaceFilename(Dest), Src)
            end foreach
        else
            genDatabase(none, Dest, Src)
        end if.

class predicates
    genDatabase:(optional{databaseToken}, string Dest, string Src).
clauses
    genDatabase(OptDatabase, Dest, Src) :-
        if _ = string::search(Dest, commonToken::fGroup) then
            foreach parse::group_nd(Group, GroupDescription, Properties) do
                GroupObj = groupToken::new(Group, GroupDescription,Properties),
                genDatabaseGroup(OptDatabase, some(GroupObj),GroupObj:replaceFilename(Dest), Src)
            end foreach
        else
            genDatabaseGroup(OptDatabase, none, Dest, Src)
        end if.

clauses
    isMemberInsensitive(Str, List) :-
        Elem = list::getMember_nd(List),
            string::compareIgnoreCase(Str, Elem) = equal,
            !.

class predicates
    genDatabaseGroup:(optional{databaseToken}, optional{groupToken}, string Dest, string Src).
clauses
    genDatabaseGroup(OptDatabase, OptGroup, Dest, Src) :-
        if _ = string::search(Dest, commonToken::fVirtualObject) then
            if OptGroup = some(GrpObj) then
                foreach parse::object_nd(ObjectName, Responsible,GrpObj:name,  ReferenceList, ObjectProperties, Validity, PPL, FielddefList, VFielddefList) do
                    ObjectObj = objectToken::newVirtualObject(ObjectName, Responsible, ReferenceList, ObjectProperties, Validity, PPL, FielddefList, VFielddefList),
                    genDatabaseGroupObject(OptDatabase, OptGroup, some(ObjectObj), ObjectObj:replaceFilename(Dest), Src)
                end foreach
            else
                foreach parse::object_nd(ObjectName, Responsible,_,  ReferenceList, ObjectPropertyList, Validity, PPL, FielddefList, VFielddefList) do
                    ObjectObj = objectToken::newVirtualObject(ObjectName, Responsible, ReferenceList, ObjectPropertyList, Validity, PPL, FielddefList, VFielddefList),
                    genDatabaseGroupObject(OptDatabase, OptGroup, some(ObjectObj), ObjectObj:replaceFilename(Dest), Src)
                end foreach
            end if
        elseif _ = string::search(Dest, commonToken::fObject) or _ = string::search(Dest, commonToken::fTableName)  then
            if OptGroup = some(GrpObj) then
                foreach parse::table_nd(TableName, Responsible,ObjectName0, GrpObj:name,  ReferenceList, TableProperties, Validity, SliceFieldList, PPL, FielddefList, VirtualFielddefList) do
                    if ObjectName0 = "" then
                        ObjectName = string::format("<no objectname for %s>", TableName)
                    else
                        ObjectName = ObjectName0
                    end if,
                    ObjectObj = objectToken::new(ObjectName, Responsible, TableName,ReferenceList, TableProperties, Validity, SliceFieldList, PPL, FielddefList, VirtualFielddefList),
                    genDatabaseGroupObject(OptDatabase, OptGroup, some(ObjectObj), ObjectObj:replaceFilename(Dest), Src)
                end foreach
            else
                foreach parse::table_nd(TableName, Responsible,ObjectName0, _,  ReferenceList, TableProperties, Validity, SliceFieldList, PPL, FielddefList, VirtualFielddefList) do
                    if ObjectName0 = "" then
                        ObjectName = string::format("<no objectname for %s>", TableName)
                    else
                        ObjectName = ObjectName0
                    end if,
                    ObjectObj = objectToken::new(ObjectName, Responsible, TableName, ReferenceList, TableProperties, Validity, SliceFieldList, PPL, FielddefList, VirtualFielddefList),
                    genDatabaseGroupObject(OptDatabase, OptGroup, some(ObjectObj), ObjectObj:replaceFilename(Dest), Src)
                end foreach
            end if
        else
            genDatabaseGroupObject(OptDatabase, OptGroup, none, Dest, Src)
        end if.

class predicates
    genDatabaseGroupObject:(optional{databaseToken}, optional{groupToken}, optional{objectToken}, string Dest, string Src).
clauses
    genDatabaseGroupObject(OptDatabase, OptGroup, OptObject, Dest, Src) :-
        if string::hasPrefix(fileName::getPath(Dest), destFolder, XDestFolderS) then
        else
            XDestFolderS = fileName::getPath(Dest)
        end if,
        if string::hasPrefix(XDestFolderS ,@"\", DestFolderS) then
        else
            DestFolderS = XDestFolderS
        end if,
        if string::rear(DestFolderS, 1) = @"\" then % remove trailing \
            string::front(DestFolderS, string::length(DestFolderS) -1, DestFolder, _)
        else
            DestFolder = DestFolderS
        end if,
        if _ = string::searchChar(Dest, '<') then
        else
            Generator = generator::newFile(Src, Dest, DestFolder),
            Generator:sys := systemToken::new(),
            Generator:db := OptDatabase,
            Generator:grp := OptGroup,
            Generator:obj := OptObject,

            Generator:generate()
        end if.

clauses
    updateFile(Str, _, SrcSize) :-
        SrcSize>0,
        string::length(Str) = 0,
        !.
    updateFile(Str, Dest, SrcSize) :-
        SrcSize>50,
        string::length(Str) < 50,
        !,
        stdio::write(Dest, " skipped. ", string::length(Str), " bytes\n").
    updateFile(Str, Dest, _) :-
        not(file::existExactFile(Dest)),
        !,
        ensureDestDir(Dest),
        file::writeStringUtf8_bom(Dest, Str),
        % stdio::write(Dest, " written 1.\n").
        succeed.
    updateFile(Str, Dest, _) :-
        ensureDestDir(Dest),
        try
            FS = outputStream_file::openFileUtf8(string::concat(Dest, ".txt")),
            try
                FS:write(Str)
            finally
                FS:close()
            end try
        catch _ do
            succeed
        end try,
        fail.
    updateFile(Str, _, _) :-
        not(_ = string::search(Str, parse::generated_section_indicator)),
        !.
    updateFile(Str, Dest, _) :-
        file::existExactFile(Dest),
        DestStr = file::readString(Dest, _),
        DestStr = Str,
        !.
    updateFile(Str, Dest, _) :-
        [GeneratedStart, End] == string::split_delimiter(Str, parse::generated_section_indicator),
        if EndLine = string::searchChar(End, '\n') then
            string::front(End, EndLine+1, _, RestFile)
        else
            RestFile = End
        end if,
        Delim = string::format("%s %s by %s\n", parse::generated_section_indicator, parse::nowStr(), parse::getWindowsUserStr()),
        DestStr = file::readString(Dest, _),
        if _ = string::search(DestStr, parse::generated_section_indicator) then
            [DestStart, DestEnd] == string::split_delimiter(DestStr, parse::generated_section_indicator),
            if DestEndLine = string::searchChar(DestEnd, '\n') then
                string::front(DestEnd, DestEndLine+1, _, DestRestFile)
            else
                DestRestFile = ""
            end if,
            FullFile = string::concat(DestStart, Delim, RestFile)
        else
            DestRestFile ="x",
            FullFile = string::concat(Dest, "\n\n",GeneratedStart, Delim, End),
            stdio::write(Dest, " is changed - both firsttime and generated part added to file!!\n")
        end if,
        if RestFile = DestRestFile then
            notChangedFileCount := notChangedFileCount + 1
        else
            BakFile = string::concat(Dest,".bak"),
            if file::existExactFile(BakFile) then
                try
                    file::delete(BakFile)
                catch _ do
                    file::setAttributes(BakFile, [fileSystem_api::readOnly], false),
                    file::delete(BakFile)
                    %%file::move(BakFile, string::format("%s.%d.bak", Dest, math::random(10000)))
                end try
            end if,
            ensureDestDir(Dest),
            file::move(Dest, BakFile),
            file::writeStringUtf8_bom(Dest, FullFile),
            updateCount := updateCount + 1,
            stdio::write(Dest, " updated.\n") % generated part is the same
        end if.

clauses
    ensureDestDir(Dest) :-
        Directory = fileName::getPath(Dest),
        if not(directory::existExactDirectory(Directory)) then
            FolderList = string::split_delimiter(Directory ,@"\"),
            foreach N = std::fromTo(1, list::length(FolderList)) do
                NewDirectory = string::concatWithDelimiter(list::take(N, FolderList), @"\"),
                if not(directory::existExactDirectory(NewDirectory)) then
                    directory::makeDirectory(NewDirectory)
                end if
            end foreach
        end if.

end implement fileGenerator
