implement exprfunctions
    open core

domains
    attrType = b; s; i; r; date; time; datetime; number; anytype; none.

class facts
    f : (string Name, integer NumberOfParams, attrtype* ParamTypes, attrtype ReturnType).
    sqlTemplate : (string Name, integer NumberOfParams, string Template).
    fh : (string Name, string Help).
    funcSpecMap : mapM{tuple{string Name, integer NumberOfParams, attrtype* ParamTypes}, attrtype ReturnType} := mapM_redBlack::new().
    sqlTemplateMap : mapM{tuple{string Name, integer NumberOfParams}, string Template} := mapM_redBlack::new().

clauses
    init() :-
        foreach f(Name, NumOfParams, ParamTypes, ReturnType) do
            funcSpecMap:set(tuple(Name, NumOfParams, ParamTypes), ReturnType)
        end foreach,
        foreach sqlTemplate(Name, NumOfParams, Template) do
            sqlTemplateMap:set(tuple(Name, NumOfParams), Template)
        end foreach.

clauses
    % special function: refers to variable
    f("isMember", 2, [anytype, anytype], b).
        % aggregate functions
    f("avg", 1, [i], r).
    f("avg", 1, [r], r).
    f("max", 1, [i], i).
    f("max", 1, [r], r).
    f("max", 1, [s], s).
    f("max", 1, [time], time).
    f("max", 1, [date], date).
    f("max", 1, [datetime], datetime).
    f("min", 1, [i], i).
    f("min", 1, [r], r).
    f("min", 1, [s], s).
    f("min", 1, [time], time).
    f("min", 1, [date], date).
    f("min", 1, [datetime], datetime).
    f("count", 1, [anytype], i).
    f("distinct", 1, [anytype], i).
    f("sum", 1, [i], i).
    f("sum", 1, [r], r).
        % logical functions
    f("iif", 3, [b, r, r], r).
    f("iif", 3, [b, i, i], i).
    f("iif", 3, [b, b, b], b).
    f("iif", 3, [b, s, s], s).
    f("iif", 3, [b, date, date], date).
    f("iif", 3, [b, time, time], time).
    f("iif", 3, [b, datetime, datetime], datetime).
    f("isNull", 2, [i, i], i).
    f("isNull", 2, [b, b], b).
    f("isNull", 2, [s, s], s).
    f("isNull", 2, [r, r], r).
    f("isNull", 2, [date, date], date).
    f("isNull", 2, [time, time], time).
    f("isNull", 2, [datetime, datetime], datetime).
    f("isNull", 1, [i], b).
    f("isNull", 1, [b], b).
    f("isNull", 1, [s], b).
    f("isNull", 1, [r], b).
    f("isNull", 1, [date], b).
    f("isNull", 1, [time], b).
    f("isNull", 1, [datetime], b).
        % math functions
    f("abs", 1, [i], r).
    f("abs", 1, [r], r).
    f("acos", 1, [r], r).
    f("asin", 1, [r], r).
    f("atan", 1, [r], r).
    f("atn2", 2, [r, r], r).
    f("ceiling", 1, [i], i).
    f("ceiling", 1, [r], i).
    f("cos", 1, [r], r).
    f("exp", 1, [r], r).
    f("floor", 1, [i], i).
    f("floor", 1, [r], i).
    f("log", 1, [r], r).
    f("log10", 1, [r], r).
    f("max", 2, [i, i], r).
    f("max", 2, [r, i], r).
    f("max", 2, [r, r], r).
    f("min", 2, [i, i], r).
    f("min", 2, [i, r], r).
    f("min", 2, [r, i], r).
    f("min", 2, [r, r], r).
    f("power", 2, [r, i], r).
    f("power", 2, [r, r], r).
    f("rand", 0, [], r).
    f("round", 1, [i], i).
    f("round", 1, [r], i).
    f("round", 2, [i, i], i).
    f("round", 2, [r, i], i).
    f("sign", 1, [i], i).
    f("sign", 1, [r], i).
    f("sin", 1, [r], r).
    f("sqrt", 1, [r], r).
    f("tan", 1, [r], r).
    f("toFloat", 1, [i], r).
    f("toFloat", 1, [r], r).
        % string functions
    f("ascii", 1, [s], i).
    f("char", 1, [i], s).
    f("charIndex", 2, [s, s], i).
    f("charIndex", 3, [s, s, i], i).
    f("concat", 2, [s, s], s).
    f("concat", 3, [s, s, s], s).
    f("concat", 4, [s, s, s, s], s).
    f("concat", 5, [s, s, s, s, s], s).
    f("concat", 6, [s, s, s, s, s, s], s).
    f("concat", 7, [s, s, s, s, s, s, s], s).
    f("concat", 8, [s, s, s, s, s, s, s, s], s).
    f("concat", 9, [s, s, s, s, s, s, s, s, s], s).
    f("concat", 10, [s, s, s, s, s, s, s, s, s, s], s).
    f("contains", 2, [s, s], b).
    f("startsWith", 2, [s, s], b).
    f("endsWith", 2, [s, s], b).
    f("insert", 3, [s, i, s], s).
    f("len", 1, [s], i).
    f("lower", 1, [s], s).
    f("upper", 1, [s], s).
    f("padLeft", 2, [s, i], s).
    f("padLeft", 3, [s, i, s], s).
    f("padRight", 2, [s, i], s).
    f("padRight", 3, [s, i, s], s).
    f("remove", 2, [s, i], s).
    f("remove", 3, [s, i, i], s).
    f("replace", 3, [s, s, s], s).
    f("reverse", 1, [s], s).
    f("substring", 2, [s, i], s).
    f("substring", 3, [s, i, i], s).
    f("toStr", 1, [b], s).
    f("toStr", 1, [s], s).
    f("toStr", 1, [i], s).
    f("toStr", 1, [r], s).
    f("toStr", 1, [date], s).
    f("toStr", 1, [time], s).
    f("toStr", 1, [datetime], s).
    f("trim", 1, [s], s).
    f("leftTrim", 1, [s], s).
    f("rightTrim", 1, [s], s).
        % date-time functions
    f("addYears", 2, [r, datetime], datetime).
    f("addYears", 2, [r, date], datetime).
    f("addYears", 2, [r, time], datetime).
    f("addQuarters", 2, [r, datetime], datetime).
    f("addQuarters", 2, [r, date], datetime).
    f("addQuarters", 2, [r, time], datetime).
    f("addMonths", 2, [r, datetime], datetime).
    f("addMonths", 2, [r, date], datetime).
    f("addMonths", 2, [r, time], datetime).
    f("addWeeks", 2, [r, datetime], datetime).
    f("addWeeks", 2, [r, date], datetime).
    f("addWeeks", 2, [r, time], datetime).
    f("addDays", 2, [r, datetime], datetime).
    f("addDays", 2, [r, date], datetime).
    f("addDays", 2, [r, time], datetime).
    f("addHours", 2, [r, datetime], datetime).
    f("addHours", 2, [r, date], datetime).
    f("addHours", 2, [r, time], datetime).
    f("addMinutes", 2, [r, datetime], datetime).
    f("addMinutes", 2, [r, date], datetime).
    f("addMinutes", 2, [r, time], datetime).
    f("addSeconds", 2, [r, datetime], datetime).
    f("addSeconds", 2, [r, date], datetime).
    f("addSeconds", 2, [r, time], datetime).
    f("addMilliSeconds", 2, [r, datetime], datetime).
    f("addMilliSeconds", 2, [r, date], datetime).
    f("addMilliSeconds", 2, [r, time], datetime).
    f("dateDiffYears", 2, [datetime, datetime], r).
    f("dateDiffQuarters", 2, [datetime, datetime], r).
    f("dateDiffMonths", 2, [datetime, datetime], r).
    f("dateDiffWeeks", 2, [datetime, datetime], r).
    f("dateDiffDays", 2, [datetime, datetime], r).
    f("dateDiffHours", 2, [datetime, datetime], r).
    f("dateDiffMinutes", 2, [datetime, datetime], r).
    f("dateDiffSeconds", 2, [datetime, datetime], r).
    f("dateDiffMilliseconds", 2, [datetime, datetime], r).
    f("getYear", 1, [datetime], r).
    f("getYear", 1, [date], r).
    f("getQuarter", 1, [datetime], r).
    f("getQuarter", 1, [date], r).
    f("getMonth", 1, [datetime], r).
    f("getMonth", 1, [date], r).
    f("getWeek", 1, [datetime], r).
    f("getDay", 1, [datetime], r).
    f("getHour", 1, [datetime], r).
    f("getMinute", 1, [datetime], r).
    f("getSecond", 1, [datetime], r).
    f("getMillisecond", 1, [datetime], r).
    f("utcNow", 0, [], datetime).
        % date-time conversions
    f("convertToTime", 1, [datetime], time).
    f("convertToDate", 1, [datetime], date).
    f("convertToDateTime", 1, [time], datetime).
    f("convertToDateTime", 1, [date], datetime).
        % special functions
    f("cumulativeTotal", 2, [r, r], r).
    f("cumulativeTotal", 2, [i, i], r).
    f("cumulativeTotal", 2, [i, r], r).
    f("cumulativeTotal", 2, [r, i], r).

clauses
    % special function
    sqlTemplate("isMember", 2, "%1 in (%2)").
        % aggregate functions
    sqlTemplate("avg", 1, "avg(%1)").
    sqlTemplate("count", 1, "count(%1)").
    sqlTemplate("distinct", 1, "distinct(%1)").
    sqlTemplate("max", 1, "max(%1)").
    sqlTemplate("min", 1, "min(%1)").
    sqlTemplate("sum", 1, "sum(%1)").
        % logical functions
    sqlTemplate("iif", 3, "iif(%1,%2,%3)").
    sqlTemplate("isNull", 2, "isNull(%1,%2)").
    sqlTemplate("isNull", 1, " %1 is Null ").
        % math functions
    sqlTemplate("abs", 1, "abs(%1)").
    sqlTemplate("acos", 1, "acos(%1)").
    sqlTemplate("asin", 1, "asin(%1)").
    sqlTemplate("atan", 1, "atan(%1)").
    sqlTemplate("atn2", 2, "atn2(%1,%2)").
    sqlTemplate("ceiling", 1, "ceiling(%1)").
    sqlTemplate("cos", 1, "cos(%1)").
    sqlTemplate("exp", 1, "exp(%1)").
    sqlTemplate("floor", 1, "floor(%1)").
    sqlTemplate("log", 1, "log(%1)").
    sqlTemplate("log10", 1, "log10(%1)").
    sqlTemplate("max", 2, "iif(%1>%2, %1, %2)").
    sqlTemplate("min", 2, "iif(%1<%2, %1, %2)").
    sqlTemplate("power", 2, "power(%1,%2)").
    sqlTemplate("rand", 0, "rand()").
    sqlTemplate("round", 1, "round(%1, 0)").
    sqlTemplate("round", 2, "round(%1, %2)").
    sqlTemplate("sign", 1, "sign(%1)").
    sqlTemplate("sin", 1, "sin(%1)").
    sqlTemplate("sqrt", 1, "sqrt(%1)").
    sqlTemplate("tan", 1, "tan(%1)").
    sqlTemplate("toFloat", 1, "convert(float,%1)").
        % string functions
    sqlTemplate("ascii", 1, "ascii(%1)").
    sqlTemplate("char", 1, "char(%1)").
    sqlTemplate("charIndex", 2, "charIndex(%1,%2)").
    sqlTemplate("charIndex", 3, "charIndex(%1,%2,%3)").
    sqlTemplate("concat", 2, "concat(%1,%2)").
    sqlTemplate("concat", 3, "concat(%1,%2,%3)").
    sqlTemplate("concat", 4, "concat(%1,%2,%3,%4)").
    sqlTemplate("concat", 5, "concat(%1,%2,%3,%4,%5)").
    sqlTemplate("concat", 6, "concat(%1,%2,%3,%4,%5,%6)").
    sqlTemplate("concat", 7, "concat(%1,%2,%3,%4,%5,%6,%7)").
    sqlTemplate("concat", 8, "concat(%1,%2,%3,%4,%5,%6,%7,%8)").
    sqlTemplate("concat", 9, "concat(%1,%2,%3,%4,%5,%6,%7,%8,%9)").
    sqlTemplate("concat", 10, "concat(%1,%2,%3,%4,%5,%6,%7,%8,%9,%10)").
    sqlTemplate("contains", 2, "iif(charIndex(%2, %1)=0,0,1)").
    sqlTemplate("startsWith", 2, "iif(charindex(%2, %1, 1)=1,1,0)").
    sqlTemplate("endsWith", 2, "iif(charIndex(%2, %1) + len(%2) - 1 = len(%1), 1, 0)").
    sqlTemplate("insert", 3, "substring(%1, iif(%2=0,0,1), %2-1)+%3+substring(%1, %2, len(%1)-%2+1)").
    sqlTemplate("len", 1, "len(%1)").
    sqlTemplate("lower", 1, "lower(%1)").
    sqlTemplate("upper", 1, "upper(%1)").
    sqlTemplate("padLeft", 2, "replicate(' ', %2) + %1").
    sqlTemplate("padLeft", 3, "replicate(%3, %2) + %1").
    sqlTemplate("padRight", 2, "concat(%1, replicate(' ', %2 - len(%1)))").
    sqlTemplate("padRight", 3, "concat(%1, replicate('1', %2 - len(%1)))").
    sqlTemplate("remove", 2, "stuff(%1,%2,len(%1)+1-%2,'')").
    sqlTemplate("remove", 3, "stuff(%1,%2,%3,'')").
    sqlTemplate("replace", 3, "replace(%1,%2,%3)").
    sqlTemplate("reverse", 1, "reverse(%1)").
    sqlTemplate("substring", 2, "substring(%1, %2, len(%1)+1-%2)").
    sqlTemplate("substring", 3, "substring(%1, %2, %3)").
    sqlTemplate("toStr", 1, "convert(nvarchar,%1)").
    sqlTemplate("trim", 1, "ltrim(rtrim(%1))").
    sqlTemplate("leftTrim", 1, "ltrim(%1)").
    sqlTemplate("rightTrim", 1, "rtrim(%1)").
        % date-time SQL templates
    sqlTemplate("addYears", 2, "dateadd(year,%1,%2)").
    sqlTemplate("addQuarters", 2, "dateadd(quarter,%1,%2)").
    sqlTemplate("addMonths", 2, "dateadd(month,%1,%2)").
    sqlTemplate("addWeeks", 2, "dateadd(week,%1,%2)").
    sqlTemplate("addDays", 2, "dateadd(day,%1,%2)").
    sqlTemplate("addHours", 2, "dateadd(hour,%1,%2)").
    sqlTemplate("addMinutes", 2, "dateadd(minute,%1,%2)").
    sqlTemplate("addSeconds", 2, "dateadd(second,%1,%2)").
    sqlTemplate("addMilliSeconds", 2, "dateadd(millisecond,%1,%2)").
    sqlTemplate("dateDiffYears", 2, "datediff(year, %1, %2)").
    sqlTemplate("dateDiffQuarters", 2, "datediff(quarter, %1, %2)").
    sqlTemplate("dateDiffMonths", 2, "datediff(month, %1, %2)").
    sqlTemplate("dateDiffWeeks", 2, "datediff(week, %1, %2)").
    sqlTemplate("dateDiffDays", 2, "datediff(day, %1, %2)").
    sqlTemplate("dateDiffHours", 2, "datediff(hour, %1, %2)").
    sqlTemplate("dateDiffMinutes", 2, "datediff(minute, %1, %2)").
    sqlTemplate("dateDiffSeconds", 2, "datediff(second, %1, %2)").
    sqlTemplate("dateDiffMilliseconds", 2, "datediff(millisecond, %1, %2)").
    sqlTemplate("getYear", 1, "datepart(year, %1)").
    sqlTemplate("getQuarter", 1, "datepart(quarter, %1)").
    sqlTemplate("getMonth", 1, "datepart(month, %1)").
    sqlTemplate("getWeek", 1, "datepart(week, %1)").
    sqlTemplate("getDay", 1, "datepart(day, %1)").
    sqlTemplate("getHour", 1, "datepart(hour, %1)").
    sqlTemplate("getMinute", 1, "datepart(minute, %1)").
    sqlTemplate("getSecond", 1, "datepart(second, %1)").
    sqlTemplate("getMillisecond", 1, "datepart(millisecond, %1)").
    sqlTemplate("utcNow", 0, "getutcdate()").
        % date-time conversions
    sqlTemplate("convertToTime", 1, "convert(time,%1)").
    sqlTemplate("convertToDate", 1, "convert(date,%1)").
    sqlTemplate("convertToDateTime", 1, "convert(datetime,%1)").
        % special functions
    sqlTemplate("cumulativeTotal", 2, "SUM(%1) OVER (order by %2)").

clauses
    % aggregate Functions
    fh("avg", "(number Value) -> number Result").
    fh("max", "(@Type Value) -> @Type Result").
    fh("min", "(@Type Value) -> @Type Result").
    fh("count", "(@Type Value) -> integer Result").
    fh("distinct", "(@Type Value) -> @Type Result").
    fh("sum", "(number Value) -> number Result").
        %logical Functions
    fh("iif", "(bool CheckCondition, @Type ValueIfTrue, @Type ValueIfFalse) -> @Type Result").
    fh("isNull", "(@Type CheckCondition) -> bool Result").
    fh("isNull", "(@Type CheckCondition, @Type ReplacementValue) -> @Type Result").
        % math functions
    fh("abs", "(number Value) -> number Result").
    fh("acos", "(real Value) -> real Result").
    fh("asin", "(real Value) -> real Result").
    fh("atan", "(number Value) -> number Result").
    fh("atn2", "(real Value1, real Value2) -> real Result").
    fh("ceiling", "(number Value) -> number Result").
    fh("cos", "(real Value) -> real Result").
    fh("exp", "(real Value) -> real Result").
    fh("floor", "(number Value) -> number Result").
    fh("log", "(real Value) -> real Result").
    fh("log10", "(real Value) -> real Result").
    fh("max", "(@Type Value1, @Type Value2) -> @Type Result").
    fh("min", "(@Type Value1, @Type Value2) -> @Type Result").
    fh("power", "(real Value, number Power) -> real Result").
    fh("rand", "() -> real Result").
    fh("round", "(number Value) -> number Result").
    fh("round", "(number Value, int Precision) -> number Result").
    fh("sign", "(number Value) -> number Result").
    fh("sin", "(real Value) -> real Result").
    fh("sqrt", "(real Value) -> real Result").
    fh("tan", "(real Value) -> real Result").
    fh("toFloat", "(number Value) -> real Result").
        % string functions
    fh("ascii", "(string[1] Value) -> int Result").
    fh("char", "(int Value) -> string[1] Result").
    fh("charIndex", "(string ExpressionToFind, string ExpressionToSearch) -> int Result").
    fh("charIndex", "(string ExpressionToFind, string ExpressionToSearch, int StartLocation) -> int Result").
    fh("concat", "(string V1, ..., string V10) -> string Result").
    fh("contains", "(string ExpressionToSearch, string ExpressionToFind) -> bool Result").
    fh("startsWith", "(string ExpressionToSearch, string StartsWith) -> bool Result").
    fh("endsWith", "(string ExpressionToSearch, string EndsWith) -> bool Result").
    fh("insert", "(string Source, integer Position, string InsertPart) -> string Result").
    fh("len", "(string Value) -> integer Result").
    fh("lower", "(string ToLower) -> string Result").
    fh("upper", "(string ToUpper) -> string Result").
    fh("padLeft", "(string Source, integer Len) -> string Result").
    fh("padLeft", "(string Source, integer Len, string PadWithWhat) -> string Result").
    fh("padRight", "(string Source, integer Len) -> string Result").
    fh("padRight", "(string Source, integer Len, string PadWithWhat) -> string Result").
    fh("remove", "(string Source, integer Len) -> string Result").
    fh("remove", "(string Source, integer Pos, integer Len) -> string Result").
    fh("replace", "(string Source, string What, string Replacement) -> string Result").
    fh("reverse", "(string Source) -> string Result").
    fh("substring", "(string Source, integer StartPosition) -> string Result").
    fh("substring", "(string Source, integer StartPosition, integer Length) -> string Result").
    fh("toStr", "(@Type) -> string Result").
    fh("trim", "(string Source) -> string Result").
    fh("leftTrim", "(string Source) -> string Result").
    fh("rightTrim", "(string Source) -> string Result").
        % date-time functions
    fh("addYears", "(number YearsToAdd, datetime Source) -> datetime Result").
    fh("addYears", "(number YearsToAdd, date Source) -> datetime Result").
    fh("addYears", "(number YearsToAdd, time Source) -> datetime Result").
    fh("addQuarters", "(number QuartersToAdd, datetime Source) -> datetime Result").
    fh("addQuarters", "(number QuartersToAdd, date Source) -> datetime Result").
    fh("addQuarters", "(number QuartersToAdd, time Source) -> datetime Result").
    fh("addMonths", "(number MonthsToAdd, datetime Source) -> datetime Result").
    fh("addMonths", "(number MonthsToAdd, date Source) -> datetime Result").
    fh("addMonths", "(number MonthsToAdd, time Source) -> datetime Result").
    fh("addWeeks", "(number WeeksToAdd, datetime Source) -> datetime Result").
    fh("addWeeks", "(number WeeksToAdd, date Source) -> datetime Result").
    fh("addWeeks", "(number WeeksToAdd, time Source) -> datetime Result").
    fh("addDays", "(number DaysToAdd, datetime Source) -> datetime Result").
    fh("addDays", "(number DaysToAdd, date Source) -> datetime Result").
    fh("addDays", "(number DaysToAdd, time Source) -> datetime Result").
    fh("addHours", "(number HoursToAdd, datetime Source) -> datetime Result").
    fh("addHours", "(number HoursToAdd, date Source) -> datetime Result").
    fh("addHours", "(number HoursToAdd, time Source) -> datetime Result").
    fh("addMinutes", "(number MinutesToAdd, datetime Source) -> datetime Result").
    fh("addMinutes", "(number MinutesToAdd, date Source) -> datetime Result").
    fh("addMinutes", "(number MinutesToAdd, time Source) -> datetime Result").
    fh("addSeconds", "(number SecondsToAdd, datetime Source) -> datetime Result").
    fh("addSeconds", "(number SecondsToAdd, date Source) -> datetime Result").
    fh("addSeconds", "(number SecondsToAdd, time Source) -> datetime Result").
    fh("addMilliSeconds", "(number MilliSecondsToAdd, datetime Source) -> datetime Result").
    fh("addMilliSeconds", "(number MilliSecondsToAdd, date Source) -> datetime Result").
    fh("addMilliSeconds", "(number MilliSecondsToAdd, time Source) -> datetime Result").
    fh("dateDiffYears", "(datetime DT1, datetime DT2) -> integer Result").
    fh("dateDiffQuarters", "(datetime DT1, datetime DT2) -> integer Result").
    fh("dateDiffMonths", "(datetime DT1, datetime DT2) -> integer Result").
    fh("dateDiffWeeks", "(datetime DT1, datetime DT2) -> integer Result").
    fh("dateDiffDays", "(datetime DT1, datetime DT2) -> integer Result").
    fh("dateDiffHours", "(datetime DT1, datetime DT2) -> integer Result").
    fh("dateDiffMinutes", "(datetime DT1, datetime DT2) -> integer Result").
    fh("dateDiffSeconds", "(datetime DT1, datetime DT2) -> integer Result").
    fh("dateDiffMilliseconds", "(datetime DT1, datetime DT2) -> integer Result").
    fh("getYear", "(datetime DT) -> integer Result").
    fh("getYear", "(date Date) -> integer Result").
    fh("getQuarter", "(datetime DT) -> integer Result").
    fh("getQuarter", "(date Date) -> integer Result").
    fh("getMonth", "(datetime DT) -> integer Result").
    fh("getMonth", "(date Date) -> integer Result").
    fh("getWeek", "(datetime DT) -> integer Result").
    fh("getDay", "(datetime DT) -> integer Result").
    fh("getHour", "(datetime DT) -> integer Result").
    fh("getMinute", "(datetime DT) -> integer Result").
    fh("getSecond", "(datetime DT) -> integer Result").
    fh("getMillisecond", "(datetime DT) -> integer Result").
    fh("utcNow", "() -> datetime Result").
        % date-time conversions
    fh("convertToTime", "(datetime DateTime) -> time Result").
    fh("convertToDate", "(datetime DateTime) -> date Result").
    fh("convertToDateTime", "(time Time) -> datetime Result").
    fh("convertToDateTime", "(date Date) -> datetime Result").
        % special functions
    fh("cumulativeTotal", "(number ValueToSum, number OrderByValue) -> number Result").

clauses
    getFuncType("isMember", 2, [_, _]) = "b" :-
        !.
    getFuncType("iif", 3, ["anytype", X, X]) = X :-
        !.
    getFuncType("count", _, _) = "i" :-
        !.
    getFuncType("distinct", _, _) = "i" :-
        !.
    getFuncType("toStr", 1, _) = "s" :-
        !.
    getFuncType(Name, Len, TypeList) = RetType :-
        TList =
            [ T ||
                Type in TypeList,
                T = fromStrType(Type)
            ],
        T = funcSpecMap:tryGet(tuple(Name, Len, TList)),
        RetType = toString(T),
        !.
    getFuncType(Name, _, _) = _ :-
        not(tuple(Name, _, _) in funcSpecMap:keyList),
        Error = string::format("Function '%s' does not exist", Name),
        exception::raise_definiteUser(Error).

    getFuncType(Name, Len, _) = _ :-
        not(tuple(Name, Len, _) in funcSpecMap:keyList),
        SupportedFuncSpes = getSupportedFuncSpecs(Name),
        Error = string::format("<PRE>Function '%s' has invalid number of parameters.%s</PRE>", Name, SupportedFuncSpes),
        exception::raise_definiteUser(Error).

    getFuncType(Name, _Len, _TypeList) = _ :-
        SupportedFuncSpes = getSupportedFuncSpecs(Name),
        Error = string::format("<PRE>Function '%s' has invalid parameter types.%s</PRE>", Name, SupportedFuncSpes),
        exception::raise_definiteUser(Error).

clauses
    getFuncSQLTemplate(FuncName, NumOfParams) = SQLTemplate :-
        SQLTemplate = sqlTemplateMap:tryGet(tuple(FuncName, NumOfParams)),
        !.
    getFuncSQLTemplate(FuncName, Len) = exception::raise_definiteUser(string::format("Template is undefined for function '%'/%", FuncName, Len)).

class predicates
    fromStrType : (string Type) -> attrType Type.
clauses
    fromStrType(X) = R :-
        if R = tryToTerm(X) then
        else
            exception::raise_definiteUser(string::format("Unsupported type: %", X))
        end if.

class predicates
    getSupportedFuncSpecs : (string FuncName) -> string SupportedFunctions.
clauses
    getSupportedFuncSpecs(FuncName) = SupportedFunctions :-
        FL =
            [ F ||
                fh(FuncName, Help),
                F = string::format("  %s%s\n", FuncName, Help)
            ],
        SupportedFunctions = string::concat("\n\nSupported functions:\n", string::concatList(FL)).

end implement exprfunctions
