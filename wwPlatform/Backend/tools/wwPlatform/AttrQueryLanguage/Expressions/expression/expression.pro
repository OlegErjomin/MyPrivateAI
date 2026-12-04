% Licensed under the Creative Commons Attribution 4.0 International License (http://creativecommons.org/licenses/by/4.0/).

implement expression
    open core

clauses
    getOpStr(Op) = OpStr :-
        opStr(Op, OpStr, _).

domains
    opPred =
        relOp(relOp Test);
        arithOp(arithOp Func);
        boolOp(boolOp Func).

clauses
    isRelOp(Op, OpStr, Test) :-
        opStr(Op, OpStr, Pred),
        relOp(Test) = Pred.

clauses
    isArithOp(Op, OpStr, Func) :-
        opStr(Op, OpStr, Pred),
        arithOp(Func) = Pred.

clauses
    isBoolOp(Op, OpStr, Func) :-
        opStr(Op, OpStr, Pred),
        boolOp(Func) = Pred.

class predicates
    opStr : (operator Op, string OpStr [out], opPred OpPred [out]).
clauses
    opStr(less, "<", relOp({ (A, B) :- A < B })).
    opStr(lessEq, "<=", relOp({ (A, B) :- A <= B })).
    opStr(eq, "=", relOp({ (A, B) :- A = B })).
    opStr(greater, ">", relOp({ (A, B) :- A > B })).
    opStr(greaterEq, ">=", relOp({ (A, B) :- A >= B })).
    opStr(notEq, "<>", relOp({ (A, B) :- A <> B })).
    opStr(plus, "+", arithOp({ (A, B) = A + B })).
    opStr(minus, "-", arithOp({ (A, B) = A - B })).
    opStr(multiply, "*", arithOp({ (A, B) = A * B })).
    opStr(divide, "/", arithOp({ (A, B) = A / B })).
    opStr(power, "^", arithOp({ (A, B) = A ^ B })).
    opStr(opor, "|", boolOp({ (A, B) = A ++ B })).

clauses
    pp_expression(PP, _Label, E) :-
        %PP:write(Label, "\n"),
        PP:start(ppStream::all, true),
        PP:nl,
        pp_expression2(PP, E),
        PP:stop(),
        PP:nl,
        PP:nl.

class predicates
    pp_expression2 : (ppStream PP, expression E).
clauses
    pp_expression2(PP, bool(N)) :-
        PP:nl,
        PP:write(N).

    pp_expression2(PP, number(N)) :-
        PP:nl,
        PP:write(N).

    pp_expression2(PP, str(N)) :-
        PP:nl,
        PP:write(N).

    pp_expression2(PP, attr(N)) :-
        PP:nl,
        PP:write(N).

    pp_expression2(PP, func(N, ArgList)) :-
        PP:nl,
        N = pfc\syntax\syntax::name(_, _, Name),
        !,
        PP:write(Name),
        PP:write("("),
        Idx = varM_integer::new(1),
        Len = list::length(ArgList),
        foreach Arg in ArgList do
            pp_expression2(PP, Arg),
            if Idx:value < Len then
                PP:write(", ")
            end if,
            Idx:inc()
        end foreach,
        PP:write(")").

    pp_expression2(PP, binOp(A, Op, B)) :-
        PP:start(ppStream::byNeed, true),
        PP:write("("),
        pp_expression2(PP, A),
        PP:writef(" \n% ", getOpStr(Op)),
        pp_expression2(PP, B),
        PP:write(")"),
        PP:stop().

end implement expression
