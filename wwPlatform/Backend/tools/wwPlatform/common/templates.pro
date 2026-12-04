% Copyright PDC

namespace wwPlatform

implement templates

constants
    regEx_evaluate = "<%([\\s\\w\\/]+)%>".
    regEx_interpolate = "<%=([\\s\\w\\/]+)%>".
    regEx_escape = "<%-([\\s\\w\\/]+)%>".
    regEx_evaluate_HTML = "&lt;%([\\s\\w\\/]+)%&gt;".
    regEx_interpolate_HTML = "&lt;%=([\\s\\w\\/]+)%&gt;>".
    regEx_escape_HTML = "&lt;%-([\\s\\w\\/]+)%>&gt;".

clauses
    expand(Input0, Subst) = Out :-
        % replace &nbsp;
        Input = string::replaceAll(Input0, "&nbsp;", " "),
        % try expand 'pure' templates
        OutEscaped0 = templateExpander::expand(Input, regEx_escape, { (Stream, Match, _) :- callBack_Escape(Stream, regEx_escape, Match, Subst) }),
        OutIterpolated0 =
            templateExpander::expand(OutEscaped0, regEx_interpolate,
                { (Stream, Match, _) :- callBack_Evaluate(Stream, regEx_interpolate, Match, Subst) }),
        Out0 =
            templateExpander::expand(OutIterpolated0, regEx_evaluate,
                { (Stream, Match, _) :- callBack_Evaluate(Stream, regEx_evaluate, Match, Subst) }),
        % try expand 'escaped' templates
        OutEscaped =
            templateExpander::expand(Out0, regEx_escape_HTML, { (Stream, Match, _) :- callBack_Escape(Stream, regEx_escape_HTML, Match, Subst) }),
        OutIterpolated =
            templateExpander::expand(OutEscaped, regEx_interpolate_HTML,
                { (Stream, Match, _) :- callBack_Evaluate(Stream, regEx_interpolate_HTML, Match, Subst) }),
        Out =
            templateExpander::expand(OutIterpolated, regEx_evaluate_HTML,
                { (Stream, Match, _) :- callBack_Evaluate(Stream, regEx_evaluate_HTML, Match, Subst) }).

class predicates
    callback_Escape : (outputStream Stream, string RegEx, string Match, map{string, string} Subst) determ.
clauses
    callback_Escape(Stream, RegEx, Match, Subst) :-
        regEx::matchFirst(RegEx, Match, true, _FoundPos, _FoundLen, List),
        [_, Found | _] = List,
        New = htmlEscape(Subst:tryGet(string::trim(Found))),
        Stream:write(New).

class predicates
    callback_Evaluate : (outputStream Stream, string RegEx, string Match, map{string, string} Subst) determ.
clauses
    callback_Evaluate(Stream, RegEx, Match, Subst) :-
        regEx::matchFirst(RegEx, Match, true, _FoundPos, _FoundLen, List),
        [_, Found | _] = List,
        New = Subst:tryGet(string::trim(Found)),
        Stream:write(New).

% & must be replaced first.  It used to run third, after > and <, so it escaped the ampersands those
% two had just introduced: > came out as "&amp;gt;" and < as "&amp;lt;", which render as the literal
% text "&gt;" and "&lt;" rather than as > and <.
%
% Only those two were affected.  A literal & was correct already, and " and ' were correct by
% accident - they were replaced after the & pass, so nothing re-escaped them.
class predicates
    htmlEscape : (string In) -> string Out.
clauses
    htmlEscape(In) = Out :-
        S1 = string::replaceAll(In, "&", "&amp;"),
        S2 = string::replaceAll(S1, "<", "&lt;"),
        S3 = string::replaceAll(S2, ">", "&gt;"),
        S4 = string::replaceAll(S3, "\"", "&quot;"),
        Out = string::replaceAll(S4, "'", "&#039;").

end implement templates
