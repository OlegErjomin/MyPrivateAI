% Copyright PDC

namespace wwPlatform

implement exprHelp

%=====================================================================================================
% Function help; could be stored in external file
%     "caption":       "AND",
%     "type":           "bool",
%     "value":         "AND ",
%     "category":    "logical expressions",
%     "syntax":       "boolExpr1 AND boolExpr2",
%     "description": "Returns TRUE if all the expressions separated by AND are TRUE"
%=====================================================================================================
class facts
    h : (string Name, string Type, string Value, string Category, string Syntax, string Description).

clauses
    % logical expressions
    h("AND", "bool", "AND ", "logical expressions", "BoolValueLeft AND BoolValueRight",
            "Returns TRUE only if both BoolValueLeft and BoolValueRight are TRUE. Otherwise returns FALSE").
    h("OR", "bool", "OR ", "logical expressions", "BoolValueLeft OR BoolValueRight",
            "Returns TRUE either BoolValueLeft or BoolValueRight expression is TRUE. Otherwise returns FALSE").
    h("NOT", "bool", "NOT ", "logical expressions", "NOT BoolValue", "Returns TRUE if BoolValue is FALSE. Otherwise returns FALSE.").
    h("LIKE", "bool", "LIKE ", "logical expressions", "StrValueLeft LIKE StrValueRight",
            "Returns TRUE if StrValueLeft contains StrValueRight. Otherwise returns FALSE. \nStrValueRight may contain wildcards: % - The percent sign represents zero, one, or multiple characters;  _ - The underscore represents a single character").
        % aggregate functions
    h("avg (number)", "number", "avg(", "aggregate functions", "avg (NumericExpression)", "Returns the average value for NumericExpression.").
    h("string_agg (any)", "string", "string_agg(", "aggregate functions", "string_agg (Expression)",
            "Concatenates expressions converted to string and places separator ',' between them. The separator is not added at the end of string.").
    h("string_agg (any, string)", "string", "string_agg(", "aggregate functions", "string_agg (Expression, Separator)",
            "Concatenates expressions converted to string and places Separator between them. The separator is not added at the end of string.").
    h("max (any)", "any", "max(", "aggregate functions", "max (expr)", "Returns the largest expr value.").
    h("min (any)", "any", "min(", "aggregate functions", "min (expr)", "Returns the smallest expr value.").
    h("count (any)", "number", "count(", "aggregate functions", "count (expr)", "Returns the number of items found in a group.").
    h("distinct (any)", "number", "distinct(", "aggregate functions", "distinct (expr)", "Returns the unique not null values found in a group.").
    h("sum (number)", "number", "sum(", "aggregate functions", "sum (NumericExpression)",
            "Returns the sum of all the values in the NumericExpression. Can be used with numeric columns only. Null values are ignored.").

    % logical functions
    h("iif (bool, val, val)", "type of val", "iif(", "logical functions", "iif (BooleanExpression, ValueIfTrue, ValueIfFalse)",
            "Returns ValueIfTrue if BooleanExpression is TRUE. Otherwise returns ValueIfFalse. Both values should have the same type.").
    h("if-then-[elseif-then]-else-end", "any", "if ", "logical functions", "if BooleanExpression then ValueIfTrue else ValueIfFalse end",
            "Returns a value specified in the any 'then' or 'else' part. [elseif-then] is optional.").
    h("if-then-[elseif-then]-end", "any", "if ", "logical functions", "if BooleanExpression then Value end",
            "Returns a value specified in the any 'then' part or nothing. [elseif-then] is optional.").
    h("then", "any", "then ", "logical functions", "a part of: 'if-then-[elseif-then]-[else]-end' syntax",
            "Returns a value specified in 'then' part.").
    h("else", "any", "else ", "logical functions", "a part of: 'if-then-[elseif-then]-else-end' syntax",
            "Returns a value, specified in the 'else' part.").
    h("elseif", "any", "elseif ", "logical functions", "a part of: 'if-then-elseif-then-[else]-end' syntax",
            "Returns a value, specified in the 'elseif' part.").
    h("end", "n/a", "end", "logical functions", "a part of: 'if-then-[elseif-then]-[else]-end' syntax", "Ends if construction.").
    h("isNull (any, any)", "any", "isNull(", "logical functions", "isNull (Expression, Value)  ",
            "Returns a Value if Expression is NULL. Both parameters should have the same type").
    h("isNull (any)", "bool", "isNull(", "logical functions", "isNull (Expression)", "Returns TRUE if Expression is null.").
    h("nullIF (any, any)", "any", "nullIF(", "logical functions", "nullIF (Expression1, Expression2)",
            "Returns NULL if the both expressions equal. Otherwise returns Expression1. Both parameters shold have the same type.").
    h("exists (any)", "bool", "exists(", "logical functions", "exists (Expression)", "Returns TRUE if Expression is not null.").

    % math functions
    h("abs (number)", "number", "abs(", "math functions", "abs (NumericExpression)",
            "A mathematical function that returns the absolute (positive) value of a NumericExpression.").
    h("ceiling (number)", "number", "ceiling(", "math functions", "ceiling (NumericExpression)",
            "Returns the smallest integer greater than or equal to NumericExpression.").
    h("exp (number)", "number", "exp(", "math functions", "exp (NumericExpression)",
            "Returns e (=2.71828...) raised to the power of a NumericExpression.").
    h("floor (number)", "integer", "floor(", "math functions", "floor (NumericExpression)",
            "Returns the largest integer less than or equal to NumericExpression.").
    h("log (number)", "number", "log(", "math functions", "log (real expression)", "Returns the natural logarithm of the specified expression.").
    h("log10 (number)", "number", "log10(", "math functions", "", "Returns the base-10 logarithm of the specified expression.").
    h("max (number, number)", "number", "max(", "math functions", "max (NumericExpression1, NumericExpression2)",
            "Returns the maximum of NumericExpression1 and NumericExpression2.").
    h("min (number, number)", "number", "min(", "math functions", "min (NumericExpression1, NumericExpression2)",
            "Returns the minimum of NumericExpression1 and NumericExpression2.").
    h("power (number, number)", "number", "power(", "math functions", "power (NumericExpression1, NumericExpression2)  ",
            "Returns the value of NumericExpression1 raised to the power of the NumericExpression2 value.").
    h("rand ()", "number", "rand(", "math functions", "rand ()", "Returns competely random number >= 0 and <1").
    h("round (number)", "integer", "round(", "math functions", "round (NumericExpression)", "Returns a rounded integer value.").
    h("round (number, number)", "number", "round(", "math functions", "round (NumericExpression, Length)",
            "Rounds NumericExpression to a specified number of decimal places (Length).").
    h("sign (number)", "number", "sign(", "math functions", "sign (NumericExpression)", "Returns 1/0/-1 if NumericExpression >0/=0/<0.").
    h("sqrt (number)", "number", "sqrt(", "math functions", "sqrt (NumericExpression)", "Returns the square root of NumericExpression.").
    h("toFloat (number)", "real", "toFloat(", "math functions", "toFloat (Expression)",
            "Converts Expression to a real. Expression can be numeric or string.").
    h("toFloatOrNULL (string)", "real", "toFloatOrNULL(", "math functions", "toFloatOrNULL (Expression)",
            "Converts Expression to a real. If not possible, returns NULL.").
    h("toInt (number)", "integer", "toInt(", "math functions", "toInt (NumericExpression)", "Converts NumericExpression to an integer.").

    % string functions
    h("ascii (string)", "integer", "ascii(", "string functions", "ascii (StringValue)",
            "Return the ASCII value of the first character in StringValue.").
    h("char (integer)", "string", "char(", "string functions", "char (ASCIIValue)", "Returns the character based on the ASCIIValue.  ").
    h("charIndex (string, string, number)", "number", "charIndex(", "string functions",
            "charIndex (ExpressionToFind, ExpressionToSearch [, StartPosition ])",
            "Returns position of ExpressionToSearch in ExpressionToFind. If ExpressionToFind is not found, returns 0.\nCase-insensitive search starts from StartPosition (1 or more).").
    h("concat (string, ...)", "string", "concat(", "string functions", "concat (String1, String2 [, stringN ]",
            "Returns a string, which is result of concatenation of two or more string together.").
    h("contains (string, string)", "b", "contains(", "string functions", "contains (ExpressionToSearch, ExpressionToFind)",
            "Returns TRUE if ExpressionToSearch string contains ExpressionToFind string. Otherwise returns FALSE").
    h("convertToVarSizeString (string)", "string", "convertToVarSizeString(", "string functions", "convertToVarSizeString (StringValue)",
            "Converts StringValue to NVARCHAR(MAX)").
    h("startsWith (string, string)", "bool", "startsWith(", "string functions", "startsWith (StringExpression, StartText)",
            "Returns TRUE if StringExpression starts with StartText. Otherwise returns FALSE.").
    h("endsWith (string, string)", "bool", "endsWith(", "string functions", "endsWith (StringExpression, EndText)",
            "Returns TRUE if StringExpression ends with EndText. Otherwise returns FALSE.").
    h("insert (string, number, string)", "string", "insert(", "string functions", "insert (String1, StartPos, String2)",
            "Returns a new string build from String1 and replaced with the characters of String2 at the position StartPos.").
    h("len (string)", "number", "len(", "string functions", "len (StringExpression)", "Returns the number of characters in a StringExpression.").
    h("maxLen (string, number)", "string", "maxLen(", "string functions", "maxLen(StringValue, Len)",
            "Returns first Len symbols from StringValue. Returns StringValue if Len is greater than StringValue.").
    h("lower (string)", "string", "lower(", "string functions", "lower (StringExpression)", "Returns StringExpression converted to lower-case.").
    h("upper (string)", "string", "upper(", "string functions", "upper (StringExpression)", "Returns StringExpression converted to upper-case.").
    h("padLeft (string, number)", "string", "padLeft(", "string functions", "padLeft (StringExpression, Length)",
            "Returns left-padded StringExpression with spaces, to a specified Length.").
    h("padLeft (string, number, string)", "string", "padLeft(", "string functions", "padLeft (StringExpression, Length, Character)",
            "Returns left-padded StringExpression with specified Character, to a specified Length.").
    h("padRight (string, number)", "string", "padRight(", "string functions", "padRight (StringExpression, Length)",
            "Returns right-padded StringExpression with spaces, to a specified Length.").
    h("padRight (string, number, string)", "string", "padRight(", "string functions", "padRight (StringExpression, Length, Character)",
            "Returns right-padded StringExpression with specified Character, to a specified Length.").
    h("remove (string, number)", "string", "remove(", "string functions", "remove (StringExpression, Position)",
            "Returns StringExpression with a deleted symbol at the Position.").
    h("remove (string, number, number)", "string", "remove(", "string functions", "remove (StringExpression, Position, M)",
            "Returns StringExpression with deleted M symbols starting from Position.").
    h("replace (string, string, string)", "string", "replace(", "string functions",
            "replace (StringExpression, StringReplaceWhat, StringReplaceWith)",
            "Returns StringExpression after replacing all occurrences of StringReplaceWhat within StringExpression, with StringReplaceWith.").
    h("reverse (string)", "string", "reverse(", "string functions", "reverse (StringExpression)", "Returns reversed StringExpression.").
    h("substring (string, number)", "string", "substring(", "string functions", "substring (StringExpression, Start)",
            "Returns StringExpression starting at 1-based position Start.").
    h("substring (string, number, number)", "s", "substring(", "string functions", "substring (StringExpression, Start, Length)",
            "Returns StringExpression with extracted Length symbols, starting at 1-based position Start.").
    h("toStr (any)", "string", "toStr(", "string functions", "toStr (Expression)", "Returns Expression converted to a string.").
    h("trim (string)", "string", "trim(", "string functions", "trim (StringExpression)",
            "Returns StringExpression with removed leading and trailing spaces.").
    h("leftTrim (string)", "string", "leftTrim(", "string functions", "leftTrim (StringExpression)",
            "Returns StringExpression with removed leading spaces.").
    h("rightTrim (string)", "string", "rightTrim(", "string functions", "rightTrim (StringExpression)",
            "Returns StringExpression with removed trailing spaces.").

    % date-time functions
    h("addYears (number, time/date/datetime)", "datetime", "addYears(", "date-time functions", "addYears (Number, DateTime)",
            "Adds Number of years to a DateTime.").
    h("addQuarters (number, time/date/datetime)", "datetime", "addQuarters(", "date-time functions", "addQuarters (Number, DateTime)",
            "Adds Number of quarters to a DateTime.").
    h("addMonths (number, time/date/datetime)", "datetime", "addMonths(", "date-time functions", "addMonths (Number, DateTime)",
            "Adds Number of months to a DateTime.").
    h("addWeeks (number, time/date/datetime)", "datetime", "addWeeks(", "date-time functions", "addWeeks (Number, DateTime)",
            "Adds Number of weeks to a DateTime.").
    h("addDays (number, time/date/datetime)", "datetime", "addDays(", "date-time functions", "addDays (Number, DateTime)",
            "Adds Number of days to a DateTime.").
    h("addHours (number, time/date/datetime)", "datetime, time", "addHours(", "date-time functions", "addHours (Number, DateTime)",
            "Adds Number of hours to a DateTime.").
    h("addMinutes (number, time/date/datetime)", "datetime, time", "addMinutes(", "date-time functions", "addMinutes (Number, DateTime)",
            "Adds Number of minutes to a DateTime.").
    h("addSeconds (number, time/date/datetime)", "datetime, time", "addSeconds(", "date-time functions", "addSeconds (Number, DateTime)",
            "Adds Number of seconds to a DateTime.").
    h("addMilliSeconds (number, time/date/datetime)", "datetime, time", "addMilliSeconds(", "date-time functions",
            "addMilliSeconds (Number, DateTime)", "Adds Number of milliseconds to a DateTime.").
    h("dateDiffYears  (datetime, datetime)", "number", "dateDiffYears(", "date-time functions", "dateDiffYears (DateTime1, DateTime2)",
            "Returns a number of years between DateTime1 and DateTime2.").
    h("dateDiffQuarters (datetime, datetime)", "number", "dateDiffQuarters(", "date-time functions", "dateDiffQuarters (DateTime1, DateTime2",
            "Returns a number of quarters between DateTime1 and DateTime2.").
    h("dateDiffMonths (datetime, datetime)", "number", "dateDiffMonths(", "date-time functions", "dateDiffMonths (DateTime1, DateTime2)",
            "Returns a number of months between DateTime1 and DateTime2.").
    h("dateDiffWeeks (datetime, datetime)", "number", "dateDiffWeeks(", "date-time functions", "dateDiffWeeks (DateTime1, DateTime2)",
            "Returns a number of weeks between DateTime1 and DateTime2.").
    h("dateDiffDays (datetime, datetime)", "number", "dateDiffDays(", "date-time functions", "dateDiffDays (DateTime1, DateTime2)",
            "Returns a number of days between DateTime1 and DateTime2.").
    h("dateDiffHours (datetime, datetime)", "number", "dateDiffHours(", "date-time functions", "dateDiffHours (DateTime1, DateTime2)",
            "Returns a number of hours between DateTime1 and DateTime2.").
    h("dateDiffMinutes (datetime, datetime)", "number", "dateDiffMinutes(", "date-time functions", "dateDiffMinutes (DateTime1, DateTime2)",
            "Returns a number of minutes between DateTime1 and DateTime2.").
    h("dateDiffSeconds (datetime, datetime)", "number", "dateDiffSeconds(", "date-time functions", "dateDiffSeconds (DateTime1, DateTime2)",
            "Returns a number of seconds between DateTime1 and DateTime2.").
    h("dateDiffMilliseconds (datetime, datetime)", "number", "dateDiffMilliseconds(", "date-time functions",
            "dateDiffMilliseconds (DateTime1, DateTime2)", "Returns a number of milliseconds between DateTime1 and DateTime2.").
    h("getYear (date/datetime)", "number", "getYear(", "date-time functions", "getYear (Value)", "Returns the year part of a Value.").
    h("getQuarter (date/datetime)", "number", "getQuarter(", "date-time functions", "getYear (Value)", "Returns the quarter number of a Value.").
    h("getMonth (date/datetime)", "number", "getMonth(", "date-time functions", "getMonth (Value)", "Returns the month part of a Value.").
    h("getWeek (date/datetime)", "number", "getWeek(", "date-time functions", "getWeek (Value)", "Returns the week number of a Value.").
    h("getIsoWeek (date/datetime)", "number", "getIsoWeek(", "date-time functions", "getIsoWeek (Value)", "Returns the ISO week number of a Value.").
    h("getDay (date/datetime)", "number", "getDay(", "date-time functions", "getDay (Value)", "Returns the day part of a Value.").
    h("getDayOfYear (date/datetime)", "number", "getDayOfYear(", "date-time functions", "getDayOfYear (Value)",
            "Returns the day number in year of a Value (1..366).").
    h("getDayOfWeek (date/datetime)", "number", "getDayOfWeek(", "date-time functions", "getDayOfWeek (Value)",
            "Returns the day number in week of a Value (1..7).").
    h("getHour (time/datetime)", "number", "getHour(", "date-time functions", "getHour (Value)", "Returns the hour part of a Value.").
    h("getMinute (time/datetime)", "number", "getMinute(", "date-time functions", "getMinute (Value)", "Returns the minute part of a Value.").
    h("getSecond (time/datetime)", "number", "getSecond(", "date-time functions", "getSecond (Value)", "Returns the second part of a Value.").
    h("getMillisecond (time/datetime)", "number", "getMillisecond(", "date-time functions", "getMillisecond (Value)",
            "Returns the millisecond part of a Value.").
    h("utcNow ()", "datetime", "utcNow()", "date-time functions", "utcNow ()", "Returns the current UTC time").
    h("now ()", "datetime", "now()", "date-time functions", "now ()", "Returns the current local time").
    h("toDateTime (date)", "datetime", "toDateTime()", "date-time functions", "toDateTime (Value)", "Returns beginning of the day as DateTime").
    h("getDateStr (date/datetime)", "string", "getDateStr(", "date-time functions", "getDateStr (Value)", "Returns date as string (YYYY-MM-DD)").
    h("getTimeStr (time/datetime)", "string", "getTimeStr(", "date-time functions", "getTimeStr (Value)", "Returns time as string (HH:MI:SS)").

    % date-time conversions
    h("getTime (datetime/string)", "time", "getTime(", "date-time conversions", "getTime (Value)", "Converts Value to Time.").
    h("getDate (datetime/string)", "date", "getDate(", "date-time conversions", "getDate (Value)", "Converts Value to Date").
    h("getTime (datetime, string)", "time", "getTime(", "date-time conversions", "getTime (Value, TimeZoneName)",
            "Converts Value to Time for TimeZoneName.").
    h("getDate (datetime, string)", "date", "getDate(", "date-time conversions", "getDate (Value, TimeZoneName)",
            "Converts Value to Date for TimeZoneName").
    h("constructDateTime (date, time)", "datetime", "constructDateTime(", "date-time conversions", "constructDateTime (Date, Time)",
            "Constructs datetime from (Date, Time) pair.").

    % special functions
    h("in (number/string, ...)", "bool", "in (", "special functions", "Expression IN (ListOfValues)",
            "Returns TRUE if Expression is found in the ListOfValues.\nAll members of ListOfValues should have the same type (number or string).\n ListOfValues may contain variables: IN (@Var)").
    h("isMember (number/string, number/string)", "bool", "isMember(", "special functions", "isMember(Expression, ListOfValues)",
            "Returns TRUE if Expression is found in the ListOfValues.\nAll members of ListOfValues should have the same type (number or string).\n ListOfValues may contain variable: isMember(Item, @Var)").
    h("cumulativeTotal (number, number)", "number", "cumulativeTotal(", "special functions", "cumulativeTotal(Param1, Param2)",
            "Returns SUM(Param1) OVER (order by Param2)").
    h("cumulativeTotalEx (number, any, any)", "number", "cumulativeTotalEx(", "special functions", "cumulativeTotalEx(Param1, Param2, Param3)",
            "Returns SUM(Param1) OVER (partition by Param2 order by Param3 ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)").
    h("isSubnodeOf (number/string, number/string, number/string...)", "number/string values", "isSubnodeOf (", "special functions",
            "isSubnodeOf(Attr, ParentAttr, ListOfValues)",
            "Returns values, for which member of ListOfValues has ParentAttr as a parent.\nAll members of ListOfValues should have the same type (number or string).\n ListOfValues may contain variables: isSubnodeOf (tree.Id, tree.tree, @Var, 100)").

    % bitwise operators
    h("|", "number", "|", "bitwise operators", "NumericExpression1 | NumericExpression2", "Returns Bitwise OR for operands.").
    h("&", "number", "&", "bitwise operators", "NumericExpression1 & NumericExpression2", "Returns Bitwise AND for operands.").
    h("~", "number", "~", "bitwise operators", "NumericExpression1 ~ NumericExpression2", "Returns Bitwise exclusive OR for operands.").

    % comparison operators
    h("<", "bool", "", "comparison operators", "Expression1 < Expression2",
            "Returns TRUE if Expression1 < Expression2. Otherwise returns FALSE. Expression1 and Expression2 should have the same type.").
    h("<=", "bool", "<=", "comparison operators", "Expression1 <= Expression2",
            "Returns TRUE if Expression1 <= Expression2. Otherwise returns FALSE. Expression1 and Expression2 should have the same type.").
    h("=", "bool", "=", "comparison operators", "Expression1 = Expression2",
            "Returns TRUE if Expression1 = Expression2. Otherwise returns FALSE. Expression1 and Expression2 should have the same type.").
    h(">", "bool", ">", "comparison operators", "Expression1 > Expression2",
            "Returns TRUE if Expression1 > Expression2. Otherwise returns FALSE. Expression1 and Expression2 should have the same type.").
    h(">=", "bool", ">=", "comparison operators", "Expression1 >= Expression2",
            "Returns TRUE if Expression1 >= Expression2. Otherwise returns FALSE. Expression1 and Expression2 should have the same type.").
    h("<>", "bool", "<>", "comparison operators", "Expression1 <> Expression2",
            "Returns TRUE if Expression1 <> Expression2. Otherwise returns FALSE. Expression1 and Expression2 should have the same type.").
    h("!=", "bool", "!=", "comparison operators", "Expression1 != Expression2",
            "Returns TRUE if Expression1 != Expression2. Otherwise returns FALSE. Expression1 and Expression2 should have the same type.").

    % arithmetic operators
    h("+", "number", "+", "arithmetic operators", "NumericExpression1 + NumericExpression2", "Adds values on either side of the operator.").
    h("-", "number", "-", "arithmetic operators", "NumericExpression1 - NumericExpression2",
            "Subtracts the right hand operand from the left hand operand.").
    h("*", "number", "*", "arithmetic operators", "NumericExpression1 * NumericExpression2", "Multiplies values on either side of the operator.").
    h("/", "number", "/", "arithmetic operators", "NumericExpression1 / NumericExpression2",
            "Divides the left hand operand by the right hand operand.").
    h("idiv ", "integer", "idiv ", "arithmetic operators", "NumericExpression1 idiv NumericExpression2", "Integer division returns integer.").

    % statistical function
    h("var", "number", "var(", "statistical functions", "var(NumericExpression)",
            "Returns the statistical variance of all values in the specified expression. Null values are ignored.").
    h("varDistinct", "number", "varDistinct(", "statistical functions", "varDistinct(NumericExpression)",
            "Returns the statistical variance of distinct values in the specified expression. Null values are ignored").
    h("varp", "number", "varp(", "statistical functions", "varp(NumericExpression)",
            "Returns the statistical variance for the population for all values in the specified expression. Null values are ignored.").
    h("varpDistinct", "number", "varpDistinct(", "statistical functions", "varpDistinct(NumericExpression)",
            "Returns the statistical variance for the population for distinct values in the specified expression. Null values are ignored (only for MSSQL)").
    h("stdev", "number", "stdev(", "statistical functions", "stdev(NumericExpression)",
            "Returns the statistical standard deviation of all values in the specified expression. Null values are ignored.").
    h("stdevDistinct", "number", "stdevDistinct(", "statistical functions", "stdevDistinct(NumericExpression)",
            "Returns the statistical standard deviation of distinct values in the specified expression. Null values are ignored").
    h("stdevp", "number", "stdevp(", "statistical functions", "stdevp(NumericExpression)",
            "Returns the statistical standard deviation for the population for all values in the specified expression. Null values are ignored.").
    h("stdevpDistinct", "number", "stdevpDistinct(", "statistical functions", "stdevpDistinct(NumericExpression)",
            "Returns the statistical standard deviation for the population for distinct values in the specified expression. Null values are ignored (only for MSSQL)").

    % cultural functions
    h("setTZForInnerOperations", "number", "setTZForInnerOperations(", "cultural functions", "setTZForInnerOperations(Number, TimeZoneString)",
            "Sets Time Zone for inner operations.").
    h("setFirstWeekDayForInnerOperations", "number", "setFirstWeekDayForInnerOperations(", "cultural functions",
            "setFirstWeekDayForInnerOperations(Number, FirstDayInWeek)", "Sets First Day In Week for inner operations. 1 - Monday .. 7 - Sunday").
    h("setFirstMonthOfFiscalYearForInnerOperations", "number", "setFirstMonthOfFiscalYearForInnerOperations(", "cultural functions",
            "setFirstMonthOfFiscalYearForInnerOperations(Number, FirstMonthOfFiscalYear)",
            "Sets First Month Of Fiscal Year for inner operations. 1 - January .. 12 - December").

clauses
    getHelp() =
        json::a(
            [ json::o(H) ||
                h(Name, Type, Value, Category, Syntax, Description),
                H = jsonObject::new(),
                H:set_string("caption", Name),
                H:set_string("type", Type),
                H:set_string("value", Value),
                H:set_string("category", Category),
                H:set_string("syntax", Syntax),
                H:set_string("description", Description)
            ]).

end implement exprHelp
