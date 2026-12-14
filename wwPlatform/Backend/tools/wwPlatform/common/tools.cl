% Copyright PDC

namespace wwPlatform

class tools
    open core

predicates
    getNQuestionMarks : (integer N) -> string.
    getNCopiesSeparatedWithComma : (integer N, string StrToCopy) -> string.
    getNCopiesSeparatedWithStr : (integer N, string StrToCopy, string Separator) -> string.
    getPageSize : (string Orientation, string Format, integer Resolution) -> tuple{integer PageWidth, integer PageHeight}.
    getStringFromIntList : (string Prefix, string Postfix, integer* UserList) -> string.
    formatNumberWithLocale : (string Locale, string Number) -> string.
    odbc_bool2int : (boolean) -> core::value Integer.
    odbc_int2bool : (integer) -> boolean.
    bool2unsigned : (boolean) -> unsigned.

end class tools
