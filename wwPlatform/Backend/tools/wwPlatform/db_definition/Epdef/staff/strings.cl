class strings
    open core

predicates
    frontstring : (string,charCount Maxlen, string Prefix,string Rest) procedure (i,i,o,o).
    delimlist : (string* Elements, string Delim, string Output) procedure (i,i,o).

    initCap:(string) -> string.
    lowerCap:(string) -> string.

    toStringNoEmptyParenthesis : (A) -> string.

end class strings