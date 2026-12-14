class fileGenerator
    open core

properties
    updateCount : integer.

predicates

    ensureDestDir:(string Dest).
    updateFile:(string SourceFileAsStr, string DestFile,  integer TemplateSize).
    isMemberInsensitive:(string, string*) determ.

    generateFiles_dt:(dbtools::scope, string SrcPath, string DestPath) determ.

/*
    a Src file may contain one or more initial sections. These are only generated, if a Destination File does not exists.
    A Src file may contain any number of sections each substituted into the  Destination File.
    % BEGIN INITIAL SECTION
    % END INITIAL SECTION
    % BEGIN XXX SECTION
    % END XXX SECTION
    %GENERATED FILE : the entire file is generated
    Traverse the filetree under DataModel/prog and updates the files under ../prog
    if DATABASE OBJECTNAME GROUPNAME TABLENAME or any other "repeatable" name is found i a file or foldername a file/folder is generated for alle such names!

    TOKENS is always in InitCaps is possible (be me postfixed with .LOWER, .UPPER og LowerCaps(1st letter lowercase):
        DATABASE (Oracle or MSSqlServer)
        OBJECTNAME
        GROUPNAME
        TABLENAME
        NAME
        TYPE (prolog)
        VALUETYPE
        VALUE (value functor)
        DBTYPE
        DEFAULT
        INDEX (in inner loop
    MACROS starts at the line and can be:
    LOOP ( loop is followed by: and the item to loop : DATABASE, GROUP, OBJECT, COLUMN, KEY, NONKEY)
        loop can be followed by a delimiter
        (LOOP:COLUMN) or (LOOP:COLUMN:, )
    ENDLOOP

    \c at the end a a line surpresses the newline

        COLUMN, KEY .. must be inside a OBJECT loop
        DBTYPE must be inside a database loop
        OBJECT Can be inside a Group loop


*/


end class fileGenerator