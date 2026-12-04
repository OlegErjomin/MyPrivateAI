% Copyright PDC

interface expressionGrm supports parser{semantics}
    open core, pfc\syntax\lrParser\, lrParserDomains
    open wwPlatform\exprCompiler
    [generated]

predicates
    tryParse_exp : (segmented::segmented_utf16 Input) -> expression Semantics determ.

domains
    semantics =
        n_;
        expression_(expression);
        name_(pfc\syntax\syntax::name);
        revList_expression_(revList{expression});
        revList_name_(revList{pfc\syntax\syntax::name});
        string_(string).

end interface expressionGrm
