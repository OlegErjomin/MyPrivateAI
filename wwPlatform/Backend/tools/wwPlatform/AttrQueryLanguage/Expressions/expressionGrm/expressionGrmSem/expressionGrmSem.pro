% Licensed under the Creative Commons Attribution 4.0 International License (http://creativecommons.org/licenses/by/4.0/).

implement expressionGrmSem
    open expression

clauses
    mkBinOp(Op, A, B) = binOp(A, mkOp(Op), B).

class predicates
    mkOp : (string OpString) -> operator Op.
clauses
    mkOp("<") = expression::less :-
        !.
    mkOp("<=") = lessEq :-
        !.
    mkOp("=") = eq :-
        !.
    mkOp(">") = expression::greater :-
        !.
    mkOp(">=") = greaterEq :-
        !.
    mkOp("<>") = notEq :-
        !.
    mkOp("+") = plus :-
        !.
    mkOp("-") = minus :-
        !.
    mkOp("*") = multiply :-
        !.
    mkOp("/") = divide :-
        !.
    mkOp("^") = power :-
        !.
    mkOp("|") = opor :-
        !.
    mkOp(Str) = _ :-
        exception::raise_errorf("Unknown operator: %", Str).

end implement expressionGrmSem
