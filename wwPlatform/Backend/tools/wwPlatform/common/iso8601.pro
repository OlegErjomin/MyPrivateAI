% Copyright PDC

namespace wwPlatform

implement iso8601
    open string

%=====================================================================================================
% See the ISO8601 standard: https://en.wikipedia.org/wiki/ISO_8601
%=====================================================================================================
clauses
    getFromISO8601Date(Input, Year, Month, Day) :-
        if tryGetFromISO8601Date(Input, Year, Month, Day) then
        else
            serviceException::userError("Invalid Date format: ", Input)
        end if.

clauses
    tryGetFromISO8601Date(Input, Year, Month, Day) :-
        tryParseDate(Input, Year, Month, Day, Rest),
        Rest = "".

clauses
    getFromISO8601Time(Input, Hour, Minute, SecsInReal) :-
        if tryGetFromISO8601Time(Input, Hour, Minute, SecsInReal) then
        else
            serviceException::userError("Invalid ISO8601 Date format: ", Input)
        end if.

clauses
    tryGetFromISO8601Time(Input, Hour, Minute, SecsInReal) :-
        tryParseTime(Input, Hour, Minute, SecsInReal, Rest),
        Rest = "".

clauses
    getFromISO8601DateTime(Input) = Result :-
        if Result = tryGetFromISO8601DateTime(Input) then
        else
            serviceException::userError("Invalid ISO8601 DateTime format: ", Input)
        end if.

clauses
    tryGetFromISO8601DateTime(Input) = Result:gmttimevalue :-
        tryParseDate(Input, Year, Month, Day, S1),
        S2 = ignoreChar(S1, 'T'),
        %2DO: Temp workaround -find out how to parse our SQL timestamps with SPACE - or do NOT use the spaces....
        S22 = ignoreChar(S2, ' '),
        tryParseTime(S22, Hour, Minute, SecsInReal, S3),
        parseTimeZoneOffSet(S3, TZHoursOffSet, TZMinutesOffSet, Sign, Rest),
        Rest = "",
        Result = time::newGMT(Year, Month, Day, Hour, Minute, SecsInReal),
        TZInterval = duration::new(0, TZHoursOffSet, TZMinutesOffSet, 0),
        if Sign = '+' then
            Result:subtractDuration(TZInterval)
        else
            Result:addDuration(TZInterval)
        end if.

%=====================================================================================================
% Format a GMTTime to ISO 8601 format
%=====================================================================================================
clauses
    formatAsISO8601DateTime(GMTTimeValue) = Result :-
        Time = time::newFromGMT(GMTTimeValue),
        Time:getGmtDateAndTime(Year, Month, Day, Hour, Minute, Second),
        Result = string::format("%04-%02-%02T%02:%02:%06.3Z", Year, Month, Day, Hour, Minute, Second).

%=====================================================================================================
%  parseTimeZoneOffSet
%<time>Z
%<time>±hh:mm
%<time>±hhmm
%<time>±hh
%=====================================================================================================
class predicates
    parseTimeZoneOffSet : (string Input, integer TZHoursOffSet [out], integer TZMinutesOffSet [out], char Sign [out], string Rest [out]).
clauses
    parseTimeZoneOffSet(Input, 0, 0, '+', Rest) :-
        frontChar(Input, Char, Rest),
        'Z' = Char,
        !.
    parseTimeZoneOffSet(Input, TZHoursOffSet, TZMinutesOffSet, Sign, Rest) :-
        if frontChar(Input, Sign, Str2) and (Sign = '+' or Sign = '-') then
            getInt(Str2, "", 2, 0, 0, 24, TZHoursOffSet, Str3),
            if Str3 = "" then
                TZMinutesOffSet = 0,
                Rest = ""
            elseif frontChar(Str3) = ':' then
                getInt(Str3, ":", 2, 0, 0, 59, TZMinutesOffSet, Rest)
            else
                getInt(Str3, "", 2, 0, 0, 59, TZMinutesOffSet, Rest)
            end if
        else
            TZHoursOffSet = 0,
            TZMinutesOffSet = 0,
            Sign = '+',
            Rest = Input
        end if.

%=====================================================================================================
%  try Parse Time
%=====================================================================================================
clauses
    tryParseTime(Input, Hour, Minute, SecsInReal, Rest) :-
        tryGetInt(Input, "", 2, -1, 0, 24, Hour, S1),
        if tryGetDecimals(S1, MinuteDecimalsString, Rest) then
            Minute = math::round(59 * toTerm(real, concat("0.", MinuteDecimalsString))),
            Second = 0,
            Fractions = 0
        else
            tryGetInt(S1, ":", 2, -1, 0, 59, Minute, S2),
            if tryGetDecimals(S2, SecsDecimalsString, Rest) then
                Second = math::round(59 * toTerm(real, concat("0.", SecsDecimalsString))),
                Fractions = 0
            else
                tryGetInt(S2, ":", 2, -1, 0, 59, Second, S3),
                if tryGetDecimals(S3, FractionsDecimalsString, Rest) then
                    Fractions = toTerm(integer, FractionsDecimalsString)
                else
                    Fractions = 0,
                    Rest = S3
                end if
            end if
        end if,
        SecsInReal = toterm(real, concat(toString(Second), ".", toString(Fractions))).

%=====================================================================================================
%  try Parse Date
%=====================================================================================================
clauses
    tryParseDate(Input, Year, Month, Day, Rest) :-
        tryGetInt(Input, "", 4, -1, 1900, 2100, Year, S1),
        tryGetInt(S1, "-", 2, -1, 1, 12, Month, S2),
        tryGetInt(S2, "-", 2, -1, 1, 31, Day, Rest).

%=====================================================================================================
% Local utility predicates
%=====================================================================================================
class predicates
    ignoreChar : (string Input, char CharToIgnore) -> string Result.
clauses
    ignoreChar(Input, CharToIgnore) = Result :-
        if frontChar(Input, Char, Result) and Char = CharToIgnore then
        else
            Result = Input
        end if.

class predicates
    getInt : (string Input, string Ignore, integer MaxDigits, integer Default, integer Min, integer Max, integer Value [out], string Rest [out]).
clauses
    getInt(Input, Ignore, MaxDigits, Default, Min, Max, Value, Rest) :-
        if tryGetInt(Input, Ignore, MaxDigits, Default, Min, Max, Value, Rest) then
        else
            serviceException::userError("Invalid TimeStamp in Data - maybe Undefined?")
        end if.

class predicates
    tryGetInt : (string Input, string Ignore, integer MaxDigits, integer Default, integer Min, integer Max, integer Value [out], string Rest [out])
        determ.
clauses
    tryGetInt(Input, Ignore, MaxDigits, Default, Min, Max, Value, Rest) :-
        StrLen = length(Input),
        IgnoreLen = length(Ignore),
        if StrLen > IgnoreLen and front(Input, IgnoreLen, FirstStr, StrToParse) and FirstStr = Ignore then
        else
            fail
        end if,
        Char = frontChar(StrToParse),
        if Char >= '0' and Char <= '9' then
            tryGetIntWithNDigits(StrToParse, MaxDigits, 0, Value, Rest),
            if Max > 0 and (Value > Max or Value < Min) then
                fail
            end if
        elseif Default = -1 then
            fail
        else
            Value = Default,
            Rest = Input
        end if.

class predicates
    tryGetIntWithNDigits : (string Input, integer MaxDigits, integer InitValue, integer Value [out], string Rest [out]) determ.
clauses
    tryGetIntWithNDigits(Str, Digits, InitValue, Value, Rest) :-
        if Digits > 0 and frontChar(Str, Char, Str1) then
            if Char >= '0' and Char <= '9' then
                DigitVal = getCharValue(Char) - getCharValue('0'),
                tryGetIntWithNDigits(Str1, Digits - 1, 10 * InitValue + DigitVal, Value, Rest)
            else
                fail
            end if
        else
            Value = InitValue,
            Rest = Str
        end if.

class predicates
    tryGetDecimals : (string Input, string Value [out], string Rest [out]) determ.
clauses
    tryGetDecimals(Input, ValueAsString, Rest) :-
        frontChar(Input, Char, Str1),
        (Char = ',' or Char = '.'),
        frontToken(Str1, ValueAsString, Rest),
        _ = tryToTerm(integer, ValueAsString).

end implement iso8601
