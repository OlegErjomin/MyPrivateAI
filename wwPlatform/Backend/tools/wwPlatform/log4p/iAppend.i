% Copyright (c) Prolog Development Center A/S

interface iAppend
    open core, ilog


predicates
    write : (level Level, ...).
    writef : (level Level, string Format, ...).
    writeList : (level Level, string* ListOfMessages).
    close : ().

properties
    name : string.


end interface iAppend
