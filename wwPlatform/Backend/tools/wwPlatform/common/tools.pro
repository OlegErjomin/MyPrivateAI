% Copyright PDC

namespace wwPlatform

implement tools
    open core

resolve
    localeNameToLCID/2-> externally from "kernel32.dll"

class predicates
    localeNameToLCID : (string Name, unsigned Flags) -> locale_native::lcId language stdcall as "LocaleNameToLCID".
clauses
    %TODO: This is quite inefficient thing...
    getNQuestionmarks(N) = QuestionmarkList :-
        QuestionmarkList = getNCopiesSeparatedWithCOmma(N, "?").

    getNCopiesSeparatedWithComma(N, StrToCopy) = getNCopiesSeparatedWithStr(N, StrToCopy, ",").

    getNCopiesSeparatedWithStr(N, StrToCopy, Separator) = QuestionmarkList :-
        Stream = outputStream_string::new(),
        First = varM_boolean::new(true),
        foreach _ = std::iterate(N) do
            if First:value = true then
                Stream:write(StrToCopy),
                First:value := false
            else
                Stream:write(Separator, StrToCopy)
            end if
        end foreach,
        QuestionmarkList = Stream:getString().

class facts
    pageSizes : (string Format, integer PageWidth, integer PageHeight) nondeterm.

class predicates
    toPixels : (integer Value, integer Resolution) -> integer Pixels.
clauses
    % Mostly used Page sizes mm
    pageSizes("Legal", 216, 356).

    pageSizes("Letter", 216, 279).

    pageSizes("Tabloid", 279, 432).

    pageSizes("A0", 841, 1189).

    pageSizes("A1", 594, 841).

    pageSizes("A2", 420, 594).

    pageSizes("A3", 297, 420).

    pageSizes("A4", 210, 297).

    pageSizes("A5", 148, 210).

    pageSizes("A6", 105, 148).

    toPixels(Value, Resolution) = math::round(Value * Resolution / 25.4).

clauses
    % return page size with given resolutionBy default return A4 page
    getPageSize(Orientation, Format, Resolution) = tuple(PageWidth, PageHeight) :-
        if pageSizes(Format, X, Y) then
        else
            X = 210,
            Y = 297
        end if,
        if "portrait" = string::toLowerCase(Orientation) then
            PageWidth = toPixels(X, Resolution),
            PageHeight = toPixels(Y, Resolution)
        else
            PageWidth = toPixels(Y, Resolution),
            PageHeight = toPixels(X, Resolution)
        end if.

clauses
    getStringFromIntList(Prefix, Postfix, UserList) = Stream:getString() :-
        Stream = outputStream_string::new(),
        Stream:write(Prefix),
        if [FirstUser | Tail] = UserList then
            Stream:writef("%d", FirstUser),
            foreach User in Tail do
                Stream:writef(",%d", User)
            end foreach
        end if,
        Stream:write(Postfix).

constants
    locale_sdecimal = 0x0000000E. % decimal separator, eg "." for 1,234.00
    locale_sthousand = 0x0000000F. % thousand separator, eg "," for 1,234.00
    locale_idigits = 0x00000011. % number of fractional digits eg 2 for 1.00
    locale_ilzero = 0x00000012. % leading zeros for decimal, 0 for .97, 1 for 0.97
    locale_inegnumber = 0x00001010. % negative number mode, 0-4, see documentation

clauses
    formatNumberWithLocale(Locale, Number) = Ret :-
        LCID = localeNameToLCID(Locale, 0),
        NumberFmt =
            locale_native::numberfmt(uncheckedConvert(unsigned, locale_api::getLocaleInfo_integer(locale_idigits, LCID)),
                uncheckedConvert(unsigned, locale_api::getLocaleInfo_integer(locale_ilzero, LCID)), 0,
                locale_api::getLocaleInfo_string(locale_sdecimal, LCID), locale_api::getLocaleInfo_string(locale_sthousand, LCID),
                uncheckedConvert(unsigned, locale_api::getLocaleInfo_integer(locale_inegnumber, LCID))),
        Ret = locale_api::getNumberFormat(Number, LCID, NumberFmt).

%=====================================================================================================
% Workaround for missing Boolean type in ODBC layer
%=====================================================================================================
clauses
    odbc_bool2int(true) = integer(1).

    odbc_bool2int(false) = integer(0).

    odbc_int2bool(1) = true :-
        !.

    odbc_int2bool(0) = false :-
        !.

    odbc_int2bool(_) = _ :-
        serviceException::internalError().

clauses
    bool2unsigned(true) = 1.
    bool2unsigned(false) = 0.

end implement tools
