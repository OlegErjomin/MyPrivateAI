% Licensed under the Creative Commons Attribution 4.0 International License (http://creativecommons.org/licenses/by/4.0/).

class expression
    open pfc\syntax

domains
    expression =
        bool(boolean Value);
        number(real Value);
        str(string Value);
        func(pfc\syntax\syntax::name, expression*);
        attr(expression*);
        binOp(expression A, operator Op, expression B).

domains
    operator = less; lessEq; eq; greater; greaterEq; notEq; plus; minus; multiply; divide; power; opor.

domains
    boolOp = (unsigned L, unsigned R) -> unsigned Result.
    relOp = (real L, real T) determ.
    arithOp = (real L, real R) -> real Result.

predicates
    getOpStr : (operator Op) -> string OpStr.

predicates
    isRelOp : (operator Op, string OpStr [out], relOp Test [out]) determ.

predicates
    isArithOp : (operator Op, string OpStr [out], arithOp Func [out]) determ.

predicates
    isBoolOp : (operator Op, string OpStr [out], boolOp Func [out]) determ.

predicates
    pp_expression : (ppStream PP, string Label, expression E).

end class expression
