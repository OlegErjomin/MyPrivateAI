% Copyright PDC

namespace wwPlatform

class exprcompiler : exprCompiler

constructors
    new : (outputStream_string OutputStream).

domains
    expression =
        bool(boolean Value);
        number(real Value);
        str(string Value);
        strList(string*);
        expList(expression*);
        func(pfc\syntax\syntax::name, expression*);
        attr(pfc\syntax\syntax::name*);
        var(pfc\syntax\syntax::name);
        binOp(expression A, operator Op, expression B);
        isIn(expression A, operator Op, expression* B);
        isSubnodeOf(pfc\syntax\syntax::name* Attr, pfc\syntax\syntax::name* Parent, operator Op, expression* ValList);
        % [presenter(presenter_expression)]
        unaryOp(operator Op, expression B);
        ifThenElseTerm(pfc\syntax\syntax::cursor Cursor, expression Condition, expression Then, expression Else);
        over(pfc\syntax\syntax::cursor Cursor, expression, expression PartitionBy, expression OrderBy, expression RowsRange);
        asof(pfc\syntax\syntax::cursor Cursor, pfc\syntax\syntax::name*, expression);
        all(pfc\syntax\syntax::cursor Cursor, pfc\syntax\syntax::name*);
        containedIn(pfc\syntax\syntax::cursor Cursor, pfc\syntax\syntax::name*, string From, string To);
        empty.

domains
    aggregation = aggregation(string Name, expression AttrRef).

domains
    operator =
        less; lessEq; eq; greater; greaterEq; notEq; plus; minus; multiply; divide; bitwise_exclisive_or; bitwise_or; bitwise_and; andop; orop;
        notop; in; idiv; like; issubnodeof.

predicates
    getExpression : (outputStream S, jsonObject Expr).

predicates
    mkBinOp : (string Op, expression A, expression B) -> expression Node.

predicates
    mkIsIn : (string Op, expression A, expression* B) -> expression Node.

predicates
    mkIsSubnodeOf : (string Op, expression* A, pfc\syntax\syntax::name* Attr, pfc\syntax\syntax::name* Parent) -> expression Node.

predicates
    mkUnaryOp : (string Op, expression A) -> expression Node.

end class exprCompiler
