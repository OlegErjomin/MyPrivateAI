implement strings
    open core


clauses
    frontstring(Str,MaxLen, StrPrefix,Rest) :-
        string5x::frontstr(Maxlen,Str,StrPrefix,Rest),
        !.
    frontstring(Str,_, Str,"").

clauses
delimlist(L, D, S) :-
  S = string::concatWithDelimiter([SE || SE = list::getMember_nd(L), not(SE = "")] , D).

clauses
    lowerCap("") = "" :-
        !.
    lowerCap(S) = string::concat(string::toLowerCase(S1), SRest) :-
        string::front(S, 1, S1, SRest).

clauses
    initCap("") = "" :-
        !.
    initCap(S) = string::concat(string::toUpperCase(S1), SRest) :-
        string::front(S, 1, S1, SRest).

clauses
    toStringNoEmptyParenthesis(A)= Str :-
        Str0 = toString(A),
        if string::hasSuffix(toString(A), "()", Str) then
        else
            Str = Str0
        end if.

end implement strings
