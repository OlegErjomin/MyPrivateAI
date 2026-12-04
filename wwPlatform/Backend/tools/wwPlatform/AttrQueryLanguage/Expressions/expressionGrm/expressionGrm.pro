% Copyright PDC

implement expressionGrm inherits parser{semantics, nonterminal_}
    supports parserTable{semantics, nonterminal_}
    open core, pfc\syntax\syntax, pfc\syntax\lrParser\, lrParserDomains
    open wwPlatform\exprCompiler
    [generated]

clauses
    new(ErrorCallback) :-
        parser::new(This, ErrorCallback).

clauses
    tryParse_exp(Input) = Semantics :-
        expression_(Semantics) == parse(Input, 000).

clauses
    getToken_nd("(", "(").
    getToken_nd(")", ")").
    getToken_nd(",", ",").
    getToken_nd(".", ".").
    getToken_nd(".@", ".@").
    getToken_nd("[", "[").
    getToken_nd("]", "]").
    getToken_nd("^", "^").
    getToken_nd("_and_", "_and_").
    getToken_nd("ALL", "all_").
    getToken_nd("all", "all_").
    getToken_nd("AND", "andop_").
    getToken_nd("and", "andop_").
    getToken_nd("ASC", "ascDesc_").
    getToken_nd("DESC", "ascDesc_").
    getToken_nd("asc", "ascDesc_").
    getToken_nd("desc", "ascDesc_").
    getToken_nd("ASOF", "asof_").
    getToken_nd("asof", "asof_").
    getToken_nd("between", "between").
    getToken_nd("&", "bitwise_").
    getToken_nd("|", "bitwise_").
    getToken_nd("~", "bitwise_").
    getToken_nd("false", "boolean_").
    getToken_nd("true", "boolean_").
    getToken_nd("BY", "by_").
    getToken_nd("by", "by_").
    getToken_nd("!=", "compare_").
    getToken_nd("<", "compare_").
    getToken_nd("<=", "compare_").
    getToken_nd("<>", "compare_").
    getToken_nd("=", "compare_").
    getToken_nd(">", "compare_").
    getToken_nd(">=", "compare_").
    getToken_nd("LIKE", "compare_").
    getToken_nd("like", "compare_").
    getToken_nd("CONTAINEDIN", "containedIn_").
    getToken_nd("ContainedIn", "containedIn_").
    getToken_nd("containedin", "containedIn_").
    getToken_nd("current", "current").
    getToken_nd("else", "else").
    getToken_nd("elseif", "elseif").
    getToken_nd("end", "end").
    getToken_nd("following", "following").
    getToken_nd("if", "if").
    getToken_nd("idiv", "intdiv_").
    getToken_nd("IN", "isIN_").
    getToken_nd("in", "isIN_").
    getToken_nd("isSubnodeOf", "isSubnodeOf_").
    getToken_nd("issubnodeof", "isSubnodeOf_").
    getToken_nd("*", "mult_").
    getToken_nd("/", "mult_").
    getToken_nd("NOT", "not_").
    getToken_nd("not", "not_").
    getToken_nd("integer_", "number_").
    getToken_nd("real_", "number_").
    getToken_nd("ORDER", "order_").
    getToken_nd("order", "order_").
    getToken_nd("OR", "orop_").
    getToken_nd("or", "orop_").
    getToken_nd("OVER", "over_").
    getToken_nd("over", "over_").
    getToken_nd("PARTITION", "partition_").
    getToken_nd("partition", "partition_").
    getToken_nd("+", "plus_").
    getToken_nd("-", "plus_").
    getToken_nd("preceding", "preceding").
    getToken_nd("row", "row").
    getToken_nd("RANGE", "rows_range_").
    getToken_nd("ROWS", "rows_range_").
    getToken_nd("range", "rows_range_").
    getToken_nd("rows", "rows_range_").
    getToken_nd("then", "then").
    getToken_nd("unbounded", "unbounded").

clauses
    noSem__() = n_.

clauses
    string__(S) = string_(S).

class predicates
    argument_list_sa1_ : semAction1_{semantics}.
    argument_list_sa2_ : semAction3_{semantics}.
    argument_list_opt_sa1_ : semAction0_{semantics}.
    attr_list_sa1_ : semAction3_{semantics}.
    attr_list_sa2_ : semAction1_{semantics}.
    attr_list_sa3_ : semAction3_{semantics}.
    currentRow_sa1_ : semAction2_{semantics}.
    exp_sa1_ : semAction1_{semantics}.
    exp_sa2_ : semAction2_{semantics}.
    exp_sa3_ : semAction3_{semantics}.
    exp_sa4_ : semAction3_{semantics}.
    exp_sa5_ : semAction3_{semantics}.
    exp_sa6_ : semAction3_{semantics}.
    exp_sa7_ : semAction3_{semantics}.
    exp_sa8_ : semAction3_{semantics}.
    exp_sa9_ : semAction3_{semantics}.
    exp_sa10_ : semAction5_{semantics}.
    exp_sa11_ : semAction8_{semantics}.
    exp_sa12_ : semAction2_{semantics}.
    exp_sa13_ : semAction3_{semantics}.
    exp_sa14_ : semAction2_{semantics}.
    exp_sa15_ : semAction5_{semantics}.
    exp_sa16_ : semAction3_{semantics}.
    exp_sa17_ : semAction1_{semantics}.
    exp_sa18_ : semAction1_{semantics}.
    exp_sa19_ : semAction1_{semantics}.
    exp_sa20_ : semAction2_{semantics}.
    exp_sa21_ : semAction4_{semantics}.
    exp_sa22_ : semAction1_{semantics}.
    exp_sa23_ : semAction6_{semantics}.
    exp_sa24_ : semAction10_{semantics}.
    exp_sa25_ : semAction5_{semantics}.
    formulaSingleOpt_sa1_ : semAction0_{semantics}.
    funcName_sa1_ : semAction1_{semantics}.
    funcName_sa2_ : semAction1_{semantics}.
    ifExpressionElse_opt_sa1_ : semAction0_{semantics}.
    ifExpressionElse_opt_sa2_ : semAction2_{semantics}.
    ifExpressionElse_opt_sa3_ : semAction5_{semantics}.
    lowerName_sa1_ : semAction1_{semantics}.
    nameSingle_sa1_ : semAction1_{semantics}.
    nameSingle_sa2_ : semAction1_{semantics}.
    nameSingle_sa3_ : semAction3_{semantics}.
    nameSingle_sa4_ : semAction2_{semantics}.
    nameSingle_sa5_ : semAction2_{semantics}.
    orderBy_sa1_ : semAction0_{semantics}.
    orderBy_sa2_ : semAction1_{semantics}.
    orderByOpt_sa1_ : semAction0_{semantics}.
    orderByOpt_sa2_ : semAction4_{semantics}.
    orderByOpt_sa3_ : semAction7_{semantics}.
    orderByOpt_sa4_ : semAction10_{semantics}.
    orderByOpt_sa5_ : semAction13_{semantics}.
    partitionByOpt_sa1_ : semAction0_{semantics}.
    partitionByOpt_sa2_ : semAction3_{semantics}.
    partitionByOpt_sa3_ : semAction5_{semantics}.
    partitionByOpt_sa4_ : semAction7_{semantics}.
    partitionByOpt_sa5_ : semAction9_{semantics}.
    rowsOrRangeOpt_sa1_ : semAction0_{semantics}.
    rowsOrRangeOpt_sa2_ : semAction2_{semantics}.
    rowsOrRangeOpt_sa3_ : semAction2_{semantics}.
    rowsOrRangeOpt_sa4_ : semAction2_{semantics}.
    rowsOrRangeOpt_sa5_ : semAction5_{semantics}.
    rowsOrRangeOpt_sa6_ : semAction5_{semantics}.
    rowsOrRangeOpt_sa7_ : semAction5_{semantics}.
    rowsOrRangeOpt_sa8_ : semAction5_{semantics}.
    rowsOrRangeOpt_sa9_ : semAction5_{semantics}.
    rowsOrRangeOpt_sa10_ : semAction5_{semantics}.
    rowsOrRangeOpt_sa11_ : semAction5_{semantics}.
    rowsOrRangeOpt_sa12_ : semAction5_{semantics}.
    rowsOrRangeOpt_sa13_ : semAction5_{semantics}.
    rowsOrRangeOpt_sa14_ : semAction5_{semantics}.
    rowsOrRangeOpt_sa15_ : semAction5_{semantics}.
    rowsOrRangeOpt_sa16_ : semAction5_{semantics}.
    rowsOrRangeOpt_sa17_ : semAction5_{semantics}.
    unboundedFollowing_sa1_ : semAction2_{semantics}.
    unboundedPreceding_sa1_ : semAction2_{semantics}.
    upperName_sa1_ : semAction1_{semantics}.
    valueFollowing_sa1_ : semAction2_{semantics}.
    valuePreceding_sa1_ : semAction2_{semantics}.

clauses
    argument_list_sa1_(_, Arg_) = revList_expression_(mkRevList(Arg)) :-
        expression_(Arg) == Arg_.

clauses
    argument_list_sa2_(_, ArgL_, _, Arg_) = revList_expression_(consRear(ArgL, Arg)) :-
        revList_expression_(ArgL) == ArgL_,
        expression_(Arg) == Arg_.

clauses
    argument_list_opt_sa1_(_) = revList_expression_(nil).

clauses
    attr_list_sa1_(Cursor, FuncName_, _, InputParam_) =
            revList_name_(consRear(mkRevList(FuncName), mkName(Cursor, string::concat("@", getOriginalName(InputParam))))) :-
        name_(FuncName) == FuncName_,
        name_(InputParam) == InputParam_.

clauses
    attr_list_sa2_(_, Arg_) = revList_name_(mkRevList(Arg)) :-
        name_(Arg) == Arg_.

clauses
    attr_list_sa3_(_, ArgL_, _, Arg_) = revList_name_(consRear(ArgL, Arg)) :-
        revList_name_(ArgL) == ArgL_,
        name_(Arg) == Arg_.

clauses
    currentRow_sa1_(_, _, _) = expression_(empty).

clauses
    exp_sa1_(Cursor, AtName_) = expression_(var(mkName(Cursor, AtName))) :-
        string_(AtName) == AtName_.

clauses
    exp_sa2_(_, Op_, A_) = expression_(mkUnaryOp(Op, A)) :-
        string_(Op) == Op_,
        expression_(A) == A_.

clauses
    exp_sa3_(_, A_, Op_, B_) = expression_(mkBinOp(Op, A, B)) :-
        expression_(A) == A_,
        string_(Op) == Op_,
        expression_(B) == B_.

clauses
    exp_sa4_(_, A_, Op_, B_) = expression_(mkBinOp(Op, A, B)) :-
        expression_(A) == A_,
        string_(Op) == Op_,
        expression_(B) == B_.

clauses
    exp_sa5_(_, A_, Op_, B_) = expression_(mkBinOp(Op, A, B)) :-
        expression_(A) == A_,
        string_(Op) == Op_,
        expression_(B) == B_.

clauses
    exp_sa6_(_, A_, Op_, B_) = expression_(mkBinOp(Op, A, B)) :-
        expression_(A) == A_,
        string_(Op) == Op_,
        expression_(B) == B_.

clauses
    exp_sa7_(_, A_, Op_, B_) = expression_(mkBinOp(Op, A, B)) :-
        expression_(A) == A_,
        string_(Op) == Op_,
        expression_(B) == B_.

clauses
    exp_sa8_(_, A_, Op_, B_) = expression_(mkBinOp(Op, A, B)) :-
        expression_(A) == A_,
        string_(Op) == Op_,
        expression_(B) == B_.

clauses
    exp_sa9_(_, A_, Op_, B_) = expression_(mkBinOp(Op, A, B)) :-
        expression_(A) == A_,
        string_(Op) == Op_,
        expression_(B) == B_.

clauses
    exp_sa10_(_, A_, Op_, _, ArgL_, _) = expression_(mkIsIn(Op, A, unRevList(ArgL))) :-
        expression_(A) == A_,
        string_(Op) == Op_,
        revList_expression_(ArgL) == ArgL_.

clauses
    exp_sa11_(_, Op_, _, Attr_, _, Parent_, _, ArgL_, _) = expression_(mkIsSubnodeOf(Op, unRevList(ArgL), unRevList(Attr), unRevList(Parent))) :-
        string_(Op) == Op_,
        revList_name_(Attr) == Attr_,
        revList_name_(Parent) == Parent_,
        revList_expression_(ArgL) == ArgL_.

clauses
    exp_sa12_(_, Op_, A_) = expression_(mkUnaryOp(Op, A)) :-
        string_(Op) == Op_,
        expression_(A) == A_.

clauses
    exp_sa13_(Cursor, ArgL_, _, E2_) = expression_(asof(Cursor, unRevList(ArgL), E2)) :-
        revList_name_(ArgL) == ArgL_,
        expression_(E2) == E2_.

clauses
    exp_sa14_(Cursor, ArgL_, _) = expression_(all(Cursor, unRevList(ArgL))) :-
        revList_name_(ArgL) == ArgL_.

clauses
    exp_sa15_(Cursor, ArgL_, _, From_, _, To_) = expression_(containedin(Cursor, unRevList(ArgL), From, To)) :-
        revList_name_(ArgL) == ArgL_,
        string_(From) == From_,
        string_(To) == To_.

clauses
    exp_sa16_(_, _, E_, _) = expression_(E) :-
        expression_(E) == E_.

clauses
    exp_sa17_(_, N_) = expression_(number(toTerm(real, N))) :-
        string_(N) == N_.

clauses
    exp_sa18_(_, N_) = expression_(bool(toTerm(boolean, N))) :-
        string_(N) == N_.

clauses
    exp_sa19_(_, N_) = expression_(str(N)) :-
        string_(N) == N_.

clauses
    exp_sa20_(_, L_, L1_) = expression_(strList(unRevList(mkRevList(L, L1)))) :-
        string_(L) == L_,
        string_(L1) == L1_.

clauses
    exp_sa21_(_, Name_, _, ArgL_, _) = expression_(func(Name, unRevList(ArgL))) :-
        name_(Name) == Name_,
        revList_expression_(ArgL) == ArgL_.

clauses
    exp_sa22_(_, ArgL_) = expression_(attr(unRevList(ArgL))) :-
        revList_name_(ArgL) == ArgL_.

clauses
    exp_sa23_(Cursor, _, Condition_, _, Then_, Else_, _) = expression_(ifThenElseTerm(Cursor, Condition, Then, Else)) :-
        expression_(Condition) == Condition_,
        expression_(Then) == Then_,
        expression_(Else) == Else_.

clauses
    exp_sa24_(Cursor, Name_, _, ArgL_, _, _, _, PartitionBy_, OrderBy_, RowsOrRange_, _) =
            expression_(over(Cursor, func(Name, unRevList(ArgL)), PartitionBy, OrderBy, RowsOrRange)) :-
        name_(Name) == Name_,
        revList_expression_(ArgL) == ArgL_,
        expression_(PartitionBy) == PartitionBy_,
        expression_(OrderBy) == OrderBy_,
        expression_(RowsOrRange) == RowsOrRange_.

clauses
    exp_sa25_(_, _, L_, _, L1_, _) = expression_(expList(unRevList(mkRevList(L, L1)))) :-
        expression_(L) == L_,
        expression_(L1) == L1_.

clauses
    formulaSingleOpt_sa1_(_) = expression_(empty).

clauses
    funcName_sa1_(_, Name_) = name_(Name) :-
        name_(Name) == Name_.

clauses
    funcName_sa2_(_, Name_) = name_(Name) :-
        name_(Name) == Name_.

clauses
    ifExpressionElse_opt_sa1_(_) = expression_(empty).

clauses
    ifExpressionElse_opt_sa2_(_, _, F_) = expression_(F) :-
        expression_(F) == F_.

clauses
    ifExpressionElse_opt_sa3_(Cursor, _, Condition_, _, Then_, Else_) = expression_(ifThenElseTerm(Cursor, Condition, Then, Else)) :-
        expression_(Condition) == Condition_,
        expression_(Then) == Then_,
        expression_(Else) == Else_.

clauses
    lowerName_sa1_(Cursor, Name_) = name_(mkName(Cursor, Name)) :-
        string_(Name) == Name_.

clauses
    nameSingle_sa1_(Cursor, Name_) = name_(mkName(Cursor, Name)) :-
        string_(Name) == Name_.

clauses
    nameSingle_sa2_(Cursor, Name_) = name_(mkName(Cursor, Name)) :-
        string_(Name) == Name_.

clauses
    nameSingle_sa3_(Cursor, _, Name_, _) = name_(mkName(Cursor, Name)) :-
        string_(Name) == Name_.

clauses
    nameSingle_sa4_(Cursor, _, Name_) = name_(mkName(Cursor, string::concat("^", Name))) :-
        string_(Name) == Name_.

clauses
    nameSingle_sa5_(Cursor, _, Name_) = name_(mkName(Cursor, string::concat("^", Name))) :-
        string_(Name) == Name_.

clauses
    orderBy_sa1_(_) = expression_(empty).

clauses
    orderBy_sa2_(_, A_) = expression_(str(A)) :-
        string_(A) == A_.

clauses
    orderByOpt_sa1_(_) = expression_(empty).

clauses
    orderByOpt_sa2_(_, _, _, A_, O_) = expression_(expList([A, O])) :-
        expression_(A) == A_,
        expression_(O) == O_.

clauses
    orderByOpt_sa3_(_, _, _, A_, O_, _, A1_, O1_) = expression_(expList([A, A1, O, O1])) :-
        expression_(A) == A_,
        expression_(O) == O_,
        expression_(A1) == A1_,
        expression_(O1) == O1_.

clauses
    orderByOpt_sa4_(_, _, _, A_, O_, _, A1_, O1_, _, A2_, O2_) = expression_(expList([A, A1, A2, O, O1, O2])) :-
        expression_(A) == A_,
        expression_(O) == O_,
        expression_(A1) == A1_,
        expression_(O1) == O1_,
        expression_(A2) == A2_,
        expression_(O2) == O2_.

clauses
    orderByOpt_sa5_(_, _, _, A_, O_, _, A1_, O1_, _, A2_, O2_, _, A3_, O3_) = expression_(expList([A, A1, A2, A3, O, O1, O2, O3])) :-
        expression_(A) == A_,
        expression_(O) == O_,
        expression_(A1) == A1_,
        expression_(O1) == O1_,
        expression_(A2) == A2_,
        expression_(O2) == O2_,
        expression_(A3) == A3_,
        expression_(O3) == O3_.

clauses
    partitionByOpt_sa1_(_) = expression_(empty).

clauses
    partitionByOpt_sa2_(_, _, _, A_) = expression_(expList([A])) :-
        expression_(A) == A_.

clauses
    partitionByOpt_sa3_(_, _, _, A_, _, A1_) = expression_(expList([A, A1])) :-
        expression_(A) == A_,
        expression_(A1) == A1_.

clauses
    partitionByOpt_sa4_(_, _, _, A_, _, A1_, _, A2_) = expression_(expList([A, A1, A2])) :-
        expression_(A) == A_,
        expression_(A1) == A1_,
        expression_(A2) == A2_.

clauses
    partitionByOpt_sa5_(_, _, _, A_, _, A1_, _, A2_, _, A3_) = expression_(expList([A, A1, A2, A3])) :-
        expression_(A) == A_,
        expression_(A1) == A1_,
        expression_(A2) == A2_,
        expression_(A3) == A3_.

clauses
    rowsOrRangeOpt_sa1_(_) = expression_(empty).

clauses
    rowsOrRangeOpt_sa2_(_, A1_, _) = expression_(strList([A1, "unbounded preceding"])) :-
        string_(A1) == A1_.

clauses
    rowsOrRangeOpt_sa3_(_, A1_, Value_) = expression_(strList([A1, Value, "preceding"])) :-
        string_(A1) == A1_,
        string_(Value) == Value_.

clauses
    rowsOrRangeOpt_sa4_(_, A1_, _) = expression_(strList([A1, "current row"])) :-
        string_(A1) == A1_.

clauses
    rowsOrRangeOpt_sa5_(_, A1_, _, _, _, Value_) = expression_(strList([A1, "between unbounded preceding _and_", Value, "preceding"])) :-
        string_(A1) == A1_,
        string_(Value) == Value_.

clauses
    rowsOrRangeOpt_sa6_(_, A1_, _, _, _, _) = expression_(strList([A1, "between unbounded preceding _and_ current row"])) :-
        string_(A1) == A1_.

clauses
    rowsOrRangeOpt_sa7_(_, A1_, _, _, _, _) = expression_(strList([A1, "between unbounded preceding _and_ unbounded following"])) :-
        string_(A1) == A1_.

clauses
    rowsOrRangeOpt_sa8_(_, A1_, _, _, _, Value_) = expression_(strList([A1, "between unbounded preceding _and_", Value, "following"])) :-
        string_(A1) == A1_,
        string_(Value) == Value_.

clauses
    rowsOrRangeOpt_sa9_(_, A1_, _, Value_, _, Value1_) = expression_(strList([A1, "between", Value, "preceding _and_", Value1, "preceding"])) :-
        string_(A1) == A1_,
        string_(Value) == Value_,
        string_(Value1) == Value1_.

clauses
    rowsOrRangeOpt_sa10_(_, A1_, _, Value_, _, _) = expression_(strList([A1, "between", Value, "preceding _and_ current row"])) :-
        string_(A1) == A1_,
        string_(Value) == Value_.

clauses
    rowsOrRangeOpt_sa11_(_, A1_, _, Value_, _, _) = expression_(strList([A1, "between", Value, "preceding _and_ unbounded following"])) :-
        string_(A1) == A1_,
        string_(Value) == Value_.

clauses
    rowsOrRangeOpt_sa12_(_, A1_, _, Value_, _, Value1_) = expression_(strList([A1, "between", Value, "preceding _and_", Value1, "following"])) :-
        string_(A1) == A1_,
        string_(Value) == Value_,
        string_(Value1) == Value1_.

clauses
    rowsOrRangeOpt_sa13_(_, A1_, _, _, _, _) = expression_(strList([A1, "between current row _and_ current row"])) :-
        string_(A1) == A1_.

clauses
    rowsOrRangeOpt_sa14_(_, A1_, _, _, _, _) = expression_(strList([A1, "between current row _and_ unbounded following"])) :-
        string_(A1) == A1_.

clauses
    rowsOrRangeOpt_sa15_(_, A1_, _, _, _, Value_) = expression_(strList([A1, "between current row _and_", Value, "following"])) :-
        string_(A1) == A1_,
        string_(Value) == Value_.

clauses
    rowsOrRangeOpt_sa16_(_, A1_, _, Value_, _, Value1_) = expression_(strList([A1, "between", Value, "following _and_", Value1, "following"])) :-
        string_(A1) == A1_,
        string_(Value) == Value_,
        string_(Value1) == Value1_.

clauses
    rowsOrRangeOpt_sa17_(_, A1_, _, Value_, _, _) = expression_(strList([A1, "between", Value, "following _and_ unbounded following"])) :-
        string_(A1) == A1_,
        string_(Value) == Value_.

clauses
    unboundedFollowing_sa1_(_, _, _) = expression_(empty).

clauses
    unboundedPreceding_sa1_(_, _, _) = expression_(empty).

clauses
    upperName_sa1_(Cursor, Name_) = name_(mkName(Cursor, Name)) :-
        string_(Name) == Name_.

clauses
    valueFollowing_sa1_(_, N_, _) = string_(N) :-
        string_(N) == N_.

clauses
    valuePreceding_sa1_(_, N_, _) = string_(N) :-
        string_(N) == N_.

domains
    nonterminal_ =
        argument_list_; argument_list_opt_; attr_list_; currentRow_; exp_; formulaSingle_; formulaSingleOpt_; funcName_; ifExpressionElse_opt_;
        lowerName_; nameSingle_; orderBy_; orderByOpt_; partitionByOpt_; rowsOrRangeOpt_; unboundedFollowing_; unboundedPreceding_; upperName_;
        valueFollowing_; valuePreceding_.

constants
    argument_list_r1_ : action__ = reduce_(argument_list_, a1_(argument_list_sa1_), waste_).
    argument_list_r2_ : action__ = reduce_(argument_list_, a3_(argument_list_sa2_), waste_).
    argument_list_opt_r1_ : action__ = reduce_(argument_list_opt_, a0_(argument_list_opt_sa1_), waste_).
    argument_list_opt_r2_ : action__ = reduce_(argument_list_opt_, aId_, waste_).
    attr_list_r1_ : action__ = reduce_(attr_list_, a3_(attr_list_sa1_), carry_).
    attr_list_r2_ : action__ = reduce_(attr_list_, a1_(attr_list_sa2_), waste_).
    attr_list_r3_ : action__ = reduce_(attr_list_, a3_(attr_list_sa3_), waste_).
    currentRow_r1_ : action__ = reduce_(currentRow_, a2_(currentRow_sa1_), waste_).
    exp_r1_ : action__ = reduce_(exp_, a1_(exp_sa1_), carry_).
    exp_r2_ : action__ = reduce_(exp_, a2_(exp_sa2_), waste_).
    exp_r3_ : action__ = reduce_(exp_, a3_(exp_sa3_), waste_).
    exp_r4_ : action__ = reduce_(exp_, a3_(exp_sa4_), waste_).
    exp_r5_ : action__ = reduce_(exp_, a3_(exp_sa5_), waste_).
    exp_r6_ : action__ = reduce_(exp_, a3_(exp_sa6_), waste_).
    exp_r7_ : action__ = reduce_(exp_, a3_(exp_sa7_), waste_).
    exp_r8_ : action__ = reduce_(exp_, a3_(exp_sa8_), waste_).
    exp_r9_ : action__ = reduce_(exp_, a3_(exp_sa9_), waste_).
    exp_r10_ : action__ = reduce_(exp_, a5_(exp_sa10_), waste_).
    exp_r11_ : action__ = reduce_(exp_, a8_(exp_sa11_), waste_).
    exp_r12_ : action__ = reduce_(exp_, a2_(exp_sa12_), waste_).
    exp_r13_ : action__ = reduce_(exp_, a3_(exp_sa13_), carry_).
    exp_r14_ : action__ = reduce_(exp_, a2_(exp_sa14_), carry_).
    exp_r15_ : action__ = reduce_(exp_, a5_(exp_sa15_), carry_).
    exp_r16_ : action__ = reduce_(exp_, a3_(exp_sa16_), waste_).
    exp_r17_ : action__ = reduce_(exp_, a1_(exp_sa17_), waste_).
    exp_r18_ : action__ = reduce_(exp_, a1_(exp_sa18_), waste_).
    exp_r19_ : action__ = reduce_(exp_, a1_(exp_sa19_), waste_).
    exp_r20_ : action__ = reduce_(exp_, a2_(exp_sa20_), waste_).
    exp_r21_ : action__ = reduce_(exp_, a4_(exp_sa21_), waste_).
    exp_r22_ : action__ = reduce_(exp_, a1_(exp_sa22_), waste_).
    exp_r23_ : action__ = reduce_(exp_, a6_(exp_sa23_), carry_).
    exp_r24_ : action__ = reduce_(exp_, a10_(exp_sa24_), carry_).
    exp_r25_ : action__ = reduce_(exp_, a5_(exp_sa25_), waste_).
    formulaSingle_r1_ : action__ = reduce_(formulaSingle_, aId_, waste_).
    formulaSingleOpt_r1_ : action__ = reduce_(formulaSingleOpt_, a0_(formulaSingleOpt_sa1_), waste_).
    funcName_r1_ : action__ = reduce_(funcName_, a1_(funcName_sa1_), waste_).
    funcName_r2_ : action__ = reduce_(funcName_, a1_(funcName_sa2_), waste_).
    ifExpressionElse_opt_r1_ : action__ = reduce_(ifExpressionElse_opt_, a0_(ifExpressionElse_opt_sa1_), waste_).
    ifExpressionElse_opt_r2_ : action__ = reduce_(ifExpressionElse_opt_, a2_(ifExpressionElse_opt_sa2_), waste_).
    ifExpressionElse_opt_r3_ : action__ = reduce_(ifExpressionElse_opt_, a5_(ifExpressionElse_opt_sa3_), carry_).
    lowerName_r1_ : action__ = reduce_(lowerName_, a1_(lowerName_sa1_), carry_).
    nameSingle_r1_ : action__ = reduce_(nameSingle_, a1_(nameSingle_sa1_), carry_).
    nameSingle_r2_ : action__ = reduce_(nameSingle_, a1_(nameSingle_sa2_), carry_).
    nameSingle_r3_ : action__ = reduce_(nameSingle_, a3_(nameSingle_sa3_), carry_).
    nameSingle_r4_ : action__ = reduce_(nameSingle_, a2_(nameSingle_sa4_), carry_).
    nameSingle_r5_ : action__ = reduce_(nameSingle_, a2_(nameSingle_sa5_), carry_).
    orderBy_r1_ : action__ = reduce_(orderBy_, a0_(orderBy_sa1_), waste_).
    orderBy_r2_ : action__ = reduce_(orderBy_, a1_(orderBy_sa2_), waste_).
    orderByOpt_r1_ : action__ = reduce_(orderByOpt_, a0_(orderByOpt_sa1_), waste_).
    orderByOpt_r2_ : action__ = reduce_(orderByOpt_, a4_(orderByOpt_sa2_), waste_).
    orderByOpt_r3_ : action__ = reduce_(orderByOpt_, a7_(orderByOpt_sa3_), waste_).
    orderByOpt_r4_ : action__ = reduce_(orderByOpt_, a10_(orderByOpt_sa4_), waste_).
    orderByOpt_r5_ : action__ = reduce_(orderByOpt_, a13_(orderByOpt_sa5_), waste_).
    partitionByOpt_r1_ : action__ = reduce_(partitionByOpt_, a0_(partitionByOpt_sa1_), waste_).
    partitionByOpt_r2_ : action__ = reduce_(partitionByOpt_, a3_(partitionByOpt_sa2_), waste_).
    partitionByOpt_r3_ : action__ = reduce_(partitionByOpt_, a5_(partitionByOpt_sa3_), waste_).
    partitionByOpt_r4_ : action__ = reduce_(partitionByOpt_, a7_(partitionByOpt_sa4_), waste_).
    partitionByOpt_r5_ : action__ = reduce_(partitionByOpt_, a9_(partitionByOpt_sa5_), waste_).
    rowsOrRangeOpt_r1_ : action__ = reduce_(rowsOrRangeOpt_, a0_(rowsOrRangeOpt_sa1_), waste_).
    rowsOrRangeOpt_r2_ : action__ = reduce_(rowsOrRangeOpt_, a2_(rowsOrRangeOpt_sa2_), waste_).
    rowsOrRangeOpt_r3_ : action__ = reduce_(rowsOrRangeOpt_, a2_(rowsOrRangeOpt_sa3_), waste_).
    rowsOrRangeOpt_r4_ : action__ = reduce_(rowsOrRangeOpt_, a2_(rowsOrRangeOpt_sa4_), waste_).
    rowsOrRangeOpt_r5_ : action__ = reduce_(rowsOrRangeOpt_, a5_(rowsOrRangeOpt_sa5_), waste_).
    rowsOrRangeOpt_r6_ : action__ = reduce_(rowsOrRangeOpt_, a5_(rowsOrRangeOpt_sa6_), waste_).
    rowsOrRangeOpt_r7_ : action__ = reduce_(rowsOrRangeOpt_, a5_(rowsOrRangeOpt_sa7_), waste_).
    rowsOrRangeOpt_r8_ : action__ = reduce_(rowsOrRangeOpt_, a5_(rowsOrRangeOpt_sa8_), waste_).
    rowsOrRangeOpt_r9_ : action__ = reduce_(rowsOrRangeOpt_, a5_(rowsOrRangeOpt_sa9_), waste_).
    rowsOrRangeOpt_r10_ : action__ = reduce_(rowsOrRangeOpt_, a5_(rowsOrRangeOpt_sa10_), waste_).
    rowsOrRangeOpt_r11_ : action__ = reduce_(rowsOrRangeOpt_, a5_(rowsOrRangeOpt_sa11_), waste_).
    rowsOrRangeOpt_r12_ : action__ = reduce_(rowsOrRangeOpt_, a5_(rowsOrRangeOpt_sa12_), waste_).
    rowsOrRangeOpt_r13_ : action__ = reduce_(rowsOrRangeOpt_, a5_(rowsOrRangeOpt_sa13_), waste_).
    rowsOrRangeOpt_r14_ : action__ = reduce_(rowsOrRangeOpt_, a5_(rowsOrRangeOpt_sa14_), waste_).
    rowsOrRangeOpt_r15_ : action__ = reduce_(rowsOrRangeOpt_, a5_(rowsOrRangeOpt_sa15_), waste_).
    rowsOrRangeOpt_r16_ : action__ = reduce_(rowsOrRangeOpt_, a5_(rowsOrRangeOpt_sa16_), waste_).
    rowsOrRangeOpt_r17_ : action__ = reduce_(rowsOrRangeOpt_, a5_(rowsOrRangeOpt_sa17_), waste_).
    unboundedFollowing_r1_ : action__ = reduce_(unboundedFollowing_, a2_(unboundedFollowing_sa1_), waste_).
    unboundedPreceding_r1_ : action__ = reduce_(unboundedPreceding_, a2_(unboundedPreceding_sa1_), waste_).
    upperName_r1_ : action__ = reduce_(upperName_, a1_(upperName_sa1_), carry_).
    valueFollowing_r1_ : action__ = reduce_(valueFollowing_, a2_(valueFollowing_sa1_), waste_).
    valuePreceding_r1_ : action__ = reduce_(valuePreceding_, a2_(valuePreceding_sa1_), waste_).

clauses
    goto__(000, attr_list_) = 001.
    goto__(000, exp_) = 002.
    goto__(000, funcName_) = 003.
    goto__(000, lowerName_) = 004.
    goto__(000, nameSingle_) = 005.
    goto__(000, upperName_) = 006.
    goto__(007, attr_list_) = 001.
    goto__(007, exp_) = 034.
    goto__(007, funcName_) = 003.
    goto__(007, lowerName_) = 004.
    goto__(007, nameSingle_) = 005.
    goto__(007, upperName_) = 006.
    goto__(012, attr_list_) = 001.
    goto__(012, exp_) = 038.
    goto__(012, formulaSingle_) = 039.
    goto__(012, funcName_) = 003.
    goto__(012, lowerName_) = 004.
    goto__(012, nameSingle_) = 005.
    goto__(012, upperName_) = 006.
    goto__(015, attr_list_) = 001.
    goto__(015, exp_) = 041.
    goto__(015, funcName_) = 003.
    goto__(015, lowerName_) = 004.
    goto__(015, nameSingle_) = 005.
    goto__(015, upperName_) = 006.
    goto__(017, attr_list_) = 001.
    goto__(017, exp_) = 042.
    goto__(017, funcName_) = 003.
    goto__(017, lowerName_) = 004.
    goto__(017, nameSingle_) = 005.
    goto__(017, upperName_) = 006.
    goto__(020, nameSingle_) = 044.
    goto__(022, attr_list_) = 001.
    goto__(022, exp_) = 047.
    goto__(022, funcName_) = 003.
    goto__(022, lowerName_) = 004.
    goto__(022, nameSingle_) = 005.
    goto__(022, upperName_) = 006.
    goto__(024, attr_list_) = 001.
    goto__(024, exp_) = 049.
    goto__(024, funcName_) = 003.
    goto__(024, lowerName_) = 004.
    goto__(024, nameSingle_) = 005.
    goto__(024, upperName_) = 006.
    goto__(025, attr_list_) = 001.
    goto__(025, exp_) = 050.
    goto__(025, funcName_) = 003.
    goto__(025, lowerName_) = 004.
    goto__(025, nameSingle_) = 005.
    goto__(025, upperName_) = 006.
    goto__(026, attr_list_) = 001.
    goto__(026, exp_) = 051.
    goto__(026, funcName_) = 003.
    goto__(026, lowerName_) = 004.
    goto__(026, nameSingle_) = 005.
    goto__(026, upperName_) = 006.
    goto__(027, attr_list_) = 001.
    goto__(027, exp_) = 052.
    goto__(027, funcName_) = 003.
    goto__(027, lowerName_) = 004.
    goto__(027, nameSingle_) = 005.
    goto__(027, upperName_) = 006.
    goto__(029, attr_list_) = 001.
    goto__(029, exp_) = 054.
    goto__(029, funcName_) = 003.
    goto__(029, lowerName_) = 004.
    goto__(029, nameSingle_) = 005.
    goto__(029, upperName_) = 006.
    goto__(030, attr_list_) = 001.
    goto__(030, exp_) = 055.
    goto__(030, funcName_) = 003.
    goto__(030, lowerName_) = 004.
    goto__(030, nameSingle_) = 005.
    goto__(030, upperName_) = 006.
    goto__(031, attr_list_) = 001.
    goto__(031, exp_) = 056.
    goto__(031, funcName_) = 003.
    goto__(031, lowerName_) = 004.
    goto__(031, nameSingle_) = 005.
    goto__(031, upperName_) = 006.
    goto__(032, argument_list_) = 057.
    goto__(032, argument_list_opt_) = 058.
    goto__(032, attr_list_) = 001.
    goto__(032, exp_) = 038.
    goto__(032, formulaSingle_) = 059.
    goto__(032, funcName_) = 003.
    goto__(032, lowerName_) = 004.
    goto__(032, nameSingle_) = 005.
    goto__(032, upperName_) = 006.
    goto__(033, nameSingle_) = 060.
    goto__(040, attr_list_) = 065.
    goto__(040, nameSingle_) = 005.
    goto__(053, argument_list_) = 067.
    goto__(053, attr_list_) = 001.
    goto__(053, exp_) = 038.
    goto__(053, formulaSingle_) = 059.
    goto__(053, funcName_) = 003.
    goto__(053, lowerName_) = 004.
    goto__(053, nameSingle_) = 005.
    goto__(053, upperName_) = 006.
    goto__(062, attr_list_) = 001.
    goto__(062, exp_) = 070.
    goto__(062, funcName_) = 003.
    goto__(062, lowerName_) = 004.
    goto__(062, nameSingle_) = 005.
    goto__(062, upperName_) = 006.
    goto__(064, attr_list_) = 001.
    goto__(064, exp_) = 038.
    goto__(064, formulaSingle_) = 071.
    goto__(064, funcName_) = 003.
    goto__(064, lowerName_) = 004.
    goto__(064, nameSingle_) = 005.
    goto__(064, upperName_) = 006.
    goto__(068, attr_list_) = 001.
    goto__(068, exp_) = 038.
    goto__(068, formulaSingle_) = 075.
    goto__(068, funcName_) = 003.
    goto__(068, lowerName_) = 004.
    goto__(068, nameSingle_) = 005.
    goto__(068, upperName_) = 006.
    goto__(071, ifExpressionElse_opt_) = 078.
    goto__(072, attr_list_) = 081.
    goto__(072, nameSingle_) = 005.
    goto__(079, attr_list_) = 001.
    goto__(079, exp_) = 038.
    goto__(079, formulaSingle_) = 084.
    goto__(079, formulaSingleOpt_) = 084.
    goto__(079, funcName_) = 003.
    goto__(079, lowerName_) = 004.
    goto__(079, nameSingle_) = 005.
    goto__(079, upperName_) = 006.
    goto__(080, attr_list_) = 001.
    goto__(080, exp_) = 038.
    goto__(080, formulaSingle_) = 085.
    goto__(080, funcName_) = 003.
    goto__(080, lowerName_) = 004.
    goto__(080, nameSingle_) = 005.
    goto__(080, upperName_) = 006.
    goto__(082, partitionByOpt_) = 087.
    goto__(086, argument_list_) = 090.
    goto__(086, attr_list_) = 001.
    goto__(086, exp_) = 038.
    goto__(086, formulaSingle_) = 059.
    goto__(086, funcName_) = 003.
    goto__(086, lowerName_) = 004.
    goto__(086, nameSingle_) = 005.
    goto__(086, upperName_) = 006.
    goto__(087, orderByOpt_) = 091.
    goto__(089, attr_list_) = 001.
    goto__(089, exp_) = 038.
    goto__(089, formulaSingle_) = 094.
    goto__(089, formulaSingleOpt_) = 094.
    goto__(089, funcName_) = 003.
    goto__(089, lowerName_) = 004.
    goto__(089, nameSingle_) = 005.
    goto__(089, upperName_) = 006.
    goto__(091, rowsOrRangeOpt_) = 096.
    goto__(093, attr_list_) = 001.
    goto__(093, exp_) = 099.
    goto__(093, funcName_) = 003.
    goto__(093, lowerName_) = 004.
    goto__(093, nameSingle_) = 005.
    goto__(093, upperName_) = 006.
    goto__(094, ifExpressionElse_opt_) = 100.
    goto__(097, currentRow_) = 102.
    goto__(097, unboundedPreceding_) = 103.
    goto__(097, valuePreceding_) = 104.
    goto__(098, attr_list_) = 001.
    goto__(098, exp_) = 109.
    goto__(098, funcName_) = 003.
    goto__(098, lowerName_) = 004.
    goto__(098, nameSingle_) = 005.
    goto__(098, upperName_) = 006.
    goto__(105, currentRow_) = 111.
    goto__(105, unboundedPreceding_) = 112.
    goto__(105, valueFollowing_) = 113.
    goto__(105, valuePreceding_) = 114.
    goto__(109, orderBy_) = 119.
    goto__(110, attr_list_) = 001.
    goto__(110, exp_) = 121.
    goto__(110, funcName_) = 003.
    goto__(110, lowerName_) = 004.
    goto__(110, nameSingle_) = 005.
    goto__(110, upperName_) = 006.
    goto__(122, currentRow_) = 129.
    goto__(122, unboundedFollowing_) = 130.
    goto__(122, valueFollowing_) = 131.
    goto__(123, currentRow_) = 134.
    goto__(123, unboundedFollowing_) = 135.
    goto__(123, valueFollowing_) = 136.
    goto__(123, valuePreceding_) = 137.
    goto__(124, unboundedFollowing_) = 138.
    goto__(124, valueFollowing_) = 139.
    goto__(125, currentRow_) = 140.
    goto__(125, unboundedFollowing_) = 141.
    goto__(125, valueFollowing_) = 142.
    goto__(125, valuePreceding_) = 143.
    goto__(127, attr_list_) = 001.
    goto__(127, exp_) = 144.
    goto__(127, funcName_) = 003.
    goto__(127, lowerName_) = 004.
    goto__(127, nameSingle_) = 005.
    goto__(127, upperName_) = 006.
    goto__(128, attr_list_) = 001.
    goto__(128, exp_) = 145.
    goto__(128, funcName_) = 003.
    goto__(128, lowerName_) = 004.
    goto__(128, nameSingle_) = 005.
    goto__(128, upperName_) = 006.
    goto__(144, orderBy_) = 147.
    goto__(148, attr_list_) = 001.
    goto__(148, exp_) = 150.
    goto__(148, funcName_) = 003.
    goto__(148, lowerName_) = 004.
    goto__(148, nameSingle_) = 005.
    goto__(148, upperName_) = 006.
    goto__(149, attr_list_) = 001.
    goto__(149, exp_) = 151.
    goto__(149, funcName_) = 003.
    goto__(149, lowerName_) = 004.
    goto__(149, nameSingle_) = 005.
    goto__(149, upperName_) = 006.
    goto__(151, orderBy_) = 152.
    goto__(153, attr_list_) = 001.
    goto__(153, exp_) = 154.
    goto__(153, funcName_) = 003.
    goto__(153, lowerName_) = 004.
    goto__(153, nameSingle_) = 005.
    goto__(153, upperName_) = 006.
    goto__(154, orderBy_) = 155.

clauses
    action__(000, T) = action__000_(T).
    action__(001, T) = action__001_(T).
    action__(002, T) = action__002_(T).
    action__(003, T) = action__003_(T).
    action__(004, T) = action__004_(T).
    action__(005, T) = action__005_(T).
    action__(006, T) = action__006_(T).
    action__(007, T) = action__007_(T).
    action__(008, T) = action__008_(T).
    action__(009, T) = action__009_(T).
    action__(010, T) = action__010_(T).
    action__(011, T) = action__011_(T).
    action__(012, T) = action__012_(T).
    action__(013, T) = action__013_(T).
    action__(014, T) = action__014_(T).
    action__(015, T) = action__015_(T).
    action__(016, T) = action__016_(T).
    action__(017, T) = action__017_(T).
    action__(018, T) = action__018_(T).
    action__(019, T) = action__019_(T).
    action__(020, T) = action__020_(T).
    action__(021, T) = action__021_(T).
    action__(022, T) = action__022_(T).
    action__(023, T) = action__023_(T).
    action__(024, T) = action__024_(T).
    action__(025, T) = action__025_(T).
    action__(026, T) = action__026_(T).
    action__(027, T) = action__027_(T).
    action__(028, T) = action__028_(T).
    action__(029, T) = action__029_(T).
    action__(030, T) = action__030_(T).
    action__(031, T) = action__031_(T).
    action__(032, T) = action__032_(T).
    action__(033, T) = action__033_(T).
    action__(034, T) = action__034_(T).
    action__(035, T) = action__035_(T).
    action__(036, T) = action__036_(T).
    action__(037, T) = action__037_(T).
    action__(038, T) = action__038_(T).
    action__(039, T) = action__039_(T).
    action__(040, T) = action__040_(T).
    action__(041, T) = action__041_(T).
    action__(042, T) = action__042_(T).
    action__(043, T) = action__043_(T).
    action__(044, T) = action__044_(T).
    action__(045, T) = action__045_(T).
    action__(046, T) = action__046_(T).
    action__(047, T) = action__047_(T).
    action__(048, T) = action__048_(T).
    action__(049, T) = action__049_(T).
    action__(050, T) = action__050_(T).
    action__(051, T) = action__051_(T).
    action__(052, T) = action__052_(T).
    action__(053, T) = action__053_(T).
    action__(054, T) = action__054_(T).
    action__(055, T) = action__055_(T).
    action__(056, T) = action__056_(T).
    action__(057, T) = action__057_(T).
    action__(058, T) = action__058_(T).
    action__(059, T) = action__059_(T).
    action__(060, T) = action__060_(T).
    action__(061, T) = action__061_(T).
    action__(062, T) = action__062_(T).
    action__(063, T) = action__063_(T).
    action__(064, T) = action__064_(T).
    action__(065, T) = action__065_(T).
    action__(066, T) = action__066_(T).
    action__(067, T) = action__067_(T).
    action__(068, T) = action__068_(T).
    action__(069, T) = action__069_(T).
    action__(070, T) = action__070_(T).
    action__(071, T) = action__071_(T).
    action__(072, T) = action__072_(T).
    action__(073, T) = action__073_(T).
    action__(074, T) = action__074_(T).
    action__(075, T) = action__075_(T).
    action__(076, T) = action__076_(T).
    action__(077, T) = action__077_(T).
    action__(078, T) = action__078_(T).
    action__(079, T) = action__079_(T).
    action__(080, T) = action__080_(T).
    action__(081, T) = action__081_(T).
    action__(082, T) = action__082_(T).
    action__(083, T) = action__083_(T).
    action__(084, T) = action__084_(T).
    action__(085, T) = action__085_(T).
    action__(086, T) = action__086_(T).
    action__(087, T) = action__087_(T).
    action__(088, T) = action__088_(T).
    action__(089, T) = action__089_(T).
    action__(090, T) = action__090_(T).
    action__(091, T) = action__091_(T).
    action__(092, T) = action__092_(T).
    action__(093, T) = action__093_(T).
    action__(094, T) = action__094_(T).
    action__(095, T) = action__095_(T).
    action__(096, T) = action__096_(T).
    action__(097, T) = action__097_(T).
    action__(098, T) = action__098_(T).
    action__(099, T) = action__099_(T).
    action__(100, T) = action__100_(T).
    action__(101, T) = action__101_(T).
    action__(102, T) = action__102_(T).
    action__(103, T) = action__103_(T).
    action__(104, T) = action__104_(T).
    action__(105, T) = action__105_(T).
    action__(106, T) = action__106_(T).
    action__(107, T) = action__107_(T).
    action__(108, T) = action__108_(T).
    action__(109, T) = action__109_(T).
    action__(110, T) = action__110_(T).
    action__(111, T) = action__111_(T).
    action__(112, T) = action__112_(T).
    action__(113, T) = action__113_(T).
    action__(114, T) = action__114_(T).
    action__(115, T) = action__115_(T).
    action__(116, T) = action__116_(T).
    action__(117, T) = action__117_(T).
    action__(118, T) = action__118_(T).
    action__(119, T) = action__119_(T).
    action__(120, T) = action__120_(T).
    action__(121, T) = action__121_(T).
    action__(122, T) = action__122_(T).
    action__(123, T) = action__123_(T).
    action__(124, T) = action__124_(T).
    action__(125, T) = action__125_(T).
    action__(126, T) = action__126_(T).
    action__(127, T) = action__127_(T).
    action__(128, T) = action__128_(T).
    action__(129, T) = action__129_(T).
    action__(130, T) = action__130_(T).
    action__(131, T) = action__131_(T).
    action__(132, T) = action__132_(T).
    action__(133, T) = action__133_(T).
    action__(134, T) = action__134_(T).
    action__(135, T) = action__135_(T).
    action__(136, T) = action__136_(T).
    action__(137, T) = action__137_(T).
    action__(138, T) = action__138_(T).
    action__(139, T) = action__139_(T).
    action__(140, T) = action__140_(T).
    action__(141, T) = action__141_(T).
    action__(142, T) = action__142_(T).
    action__(143, T) = action__143_(T).
    action__(144, T) = action__144_(T).
    action__(145, T) = action__145_(T).
    action__(146, T) = action__146_(T).
    action__(147, T) = action__147_(T).
    action__(148, T) = action__148_(T).
    action__(149, T) = action__149_(T).
    action__(150, T) = action__150_(T).
    action__(151, T) = action__151_(T).
    action__(152, T) = action__152_(T).
    action__(153, T) = action__153_(T).
    action__(154, T) = action__154_(T).
    action__(155, T) = action__155_(T).

class predicates
    action__000_ : (terminal Next) -> action__ Action determ.
    action__001_ : (terminal Next) -> action__ Action.
    action__002_ : (terminal Next) -> action__ Action.
    action__003_ : (terminal Next) -> action__ Action determ.
    action__004_ : (terminal Next) -> action__ Action.
    action__005_ : (terminal Next) -> action__ Action.
    action__006_ : (terminal Next) -> action__ Action.
    action__007_ : (terminal Next) -> action__ Action determ.
    action__008_ : (terminal Next) -> action__ Action determ.
    action__009_ : (terminal Next) -> action__ Action determ.
    action__010_ : (terminal Next) -> action__ Action.
    action__011_ : (terminal Next) -> action__ Action.
    action__012_ : (terminal Next) -> action__ Action determ.
    action__013_ : (terminal Next) -> action__ Action determ.
    action__014_ : (terminal Next) -> action__ Action.
    action__015_ : (terminal Next) -> action__ Action determ.
    action__016_ : (terminal Next) -> action__ Action.
    action__017_ : (terminal Next) -> action__ Action determ.
    action__018_ : (terminal Next) -> action__ Action.
    action__019_ : (terminal Next) -> action__ Action.
    action__020_ : (terminal Next) -> action__ Action determ.
    action__021_ : (terminal Next) -> action__ Action.
    action__022_ : (terminal Next) -> action__ Action determ.
    action__023_ : (terminal Next) -> action__ Action determ.
    action__024_ : (terminal Next) -> action__ Action determ.
    action__025_ : (terminal Next) -> action__ Action determ.
    action__026_ : (terminal Next) -> action__ Action determ.
    action__027_ : (terminal Next) -> action__ Action determ.
    action__028_ : (terminal Next) -> action__ Action determ.
    action__029_ : (terminal Next) -> action__ Action determ.
    action__030_ : (terminal Next) -> action__ Action determ.
    action__031_ : (terminal Next) -> action__ Action determ.
    action__032_ : (terminal Next) -> action__ Action.
    action__033_ : (terminal Next) -> action__ Action determ.
    action__034_ : (terminal Next) -> action__ Action determ.
    action__035_ : (terminal Next) -> action__ Action determ.
    action__036_ : (terminal Next) -> action__ Action.
    action__037_ : (terminal Next) -> action__ Action.
    action__038_ : (terminal Next) -> action__ Action.
    action__039_ : (terminal Next) -> action__ Action determ.
    action__040_ : (terminal Next) -> action__ Action determ.
    action__041_ : (terminal Next) -> action__ Action.
    action__042_ : (terminal Next) -> action__ Action.
    action__043_ : (terminal Next) -> action__ Action.
    action__044_ : (terminal Next) -> action__ Action.
    action__045_ : (terminal Next) -> action__ Action.
    action__046_ : (terminal Next) -> action__ Action.
    action__047_ : (terminal Next) -> action__ Action.
    action__048_ : (terminal Next) -> action__ Action determ.
    action__049_ : (terminal Next) -> action__ Action.
    action__050_ : (terminal Next) -> action__ Action.
    action__051_ : (terminal Next) -> action__ Action.
    action__052_ : (terminal Next) -> action__ Action.
    action__053_ : (terminal Next) -> action__ Action determ.
    action__054_ : (terminal Next) -> action__ Action.
    action__055_ : (terminal Next) -> action__ Action.
    action__056_ : (terminal Next) -> action__ Action.
    action__057_ : (terminal Next) -> action__ Action.
    action__058_ : (terminal Next) -> action__ Action determ.
    action__059_ : (terminal Next) -> action__ Action.
    action__060_ : (terminal Next) -> action__ Action.
    action__061_ : (terminal Next) -> action__ Action.
    action__062_ : (terminal Next) -> action__ Action determ.
    action__063_ : (terminal Next) -> action__ Action.
    action__064_ : (terminal Next) -> action__ Action determ.
    action__065_ : (terminal Next) -> action__ Action determ.
    action__066_ : (terminal Next) -> action__ Action determ.
    action__067_ : (terminal Next) -> action__ Action determ.
    action__068_ : (terminal Next) -> action__ Action determ.
    action__069_ : (terminal Next) -> action__ Action.
    action__070_ : (terminal Next) -> action__ Action determ.
    action__071_ : (terminal Next) -> action__ Action.
    action__072_ : (terminal Next) -> action__ Action determ.
    action__073_ : (terminal Next) -> action__ Action.
    action__074_ : (terminal Next) -> action__ Action.
    action__075_ : (terminal Next) -> action__ Action.
    action__076_ : (terminal Next) -> action__ Action determ.
    action__077_ : (terminal Next) -> action__ Action.
    action__078_ : (terminal Next) -> action__ Action determ.
    action__079_ : (terminal Next) -> action__ Action.
    action__080_ : (terminal Next) -> action__ Action determ.
    action__081_ : (terminal Next) -> action__ Action determ.
    action__082_ : (terminal Next) -> action__ Action.
    action__083_ : (terminal Next) -> action__ Action.
    action__084_ : (terminal Next) -> action__ Action.
    action__085_ : (terminal Next) -> action__ Action determ.
    action__086_ : (terminal Next) -> action__ Action determ.
    action__087_ : (terminal Next) -> action__ Action.
    action__088_ : (terminal Next) -> action__ Action determ.
    action__089_ : (terminal Next) -> action__ Action.
    action__090_ : (terminal Next) -> action__ Action determ.
    action__091_ : (terminal Next) -> action__ Action.
    action__092_ : (terminal Next) -> action__ Action determ.
    action__093_ : (terminal Next) -> action__ Action determ.
    action__094_ : (terminal Next) -> action__ Action.
    action__095_ : (terminal Next) -> action__ Action.
    action__096_ : (terminal Next) -> action__ Action determ.
    action__097_ : (terminal Next) -> action__ Action determ.
    action__098_ : (terminal Next) -> action__ Action determ.
    action__099_ : (terminal Next) -> action__ Action.
    action__100_ : (terminal Next) -> action__ Action.
    action__101_ : (terminal Next) -> action__ Action.
    action__102_ : (terminal Next) -> action__ Action.
    action__103_ : (terminal Next) -> action__ Action.
    action__104_ : (terminal Next) -> action__ Action.
    action__105_ : (terminal Next) -> action__ Action determ.
    action__106_ : (terminal Next) -> action__ Action determ.
    action__107_ : (terminal Next) -> action__ Action determ.
    action__108_ : (terminal Next) -> action__ Action determ.
    action__109_ : (terminal Next) -> action__ Action.
    action__110_ : (terminal Next) -> action__ Action determ.
    action__111_ : (terminal Next) -> action__ Action determ.
    action__112_ : (terminal Next) -> action__ Action determ.
    action__113_ : (terminal Next) -> action__ Action determ.
    action__114_ : (terminal Next) -> action__ Action determ.
    action__115_ : (terminal Next) -> action__ Action determ.
    action__116_ : (terminal Next) -> action__ Action.
    action__117_ : (terminal Next) -> action__ Action.
    action__118_ : (terminal Next) -> action__ Action.
    action__119_ : (terminal Next) -> action__ Action.
    action__120_ : (terminal Next) -> action__ Action.
    action__121_ : (terminal Next) -> action__ Action.
    action__122_ : (terminal Next) -> action__ Action determ.
    action__123_ : (terminal Next) -> action__ Action determ.
    action__124_ : (terminal Next) -> action__ Action determ.
    action__125_ : (terminal Next) -> action__ Action determ.
    action__126_ : (terminal Next) -> action__ Action.
    action__127_ : (terminal Next) -> action__ Action determ.
    action__128_ : (terminal Next) -> action__ Action determ.
    action__129_ : (terminal Next) -> action__ Action.
    action__130_ : (terminal Next) -> action__ Action.
    action__131_ : (terminal Next) -> action__ Action.
    action__132_ : (terminal Next) -> action__ Action determ.
    action__133_ : (terminal Next) -> action__ Action determ.
    action__134_ : (terminal Next) -> action__ Action.
    action__135_ : (terminal Next) -> action__ Action.
    action__136_ : (terminal Next) -> action__ Action.
    action__137_ : (terminal Next) -> action__ Action.
    action__138_ : (terminal Next) -> action__ Action.
    action__139_ : (terminal Next) -> action__ Action.
    action__140_ : (terminal Next) -> action__ Action.
    action__141_ : (terminal Next) -> action__ Action.
    action__142_ : (terminal Next) -> action__ Action.
    action__143_ : (terminal Next) -> action__ Action.
    action__144_ : (terminal Next) -> action__ Action.
    action__145_ : (terminal Next) -> action__ Action.
    action__146_ : (terminal Next) -> action__ Action.
    action__147_ : (terminal Next) -> action__ Action.
    action__148_ : (terminal Next) -> action__ Action determ.
    action__149_ : (terminal Next) -> action__ Action determ.
    action__150_ : (terminal Next) -> action__ Action.
    action__151_ : (terminal Next) -> action__ Action.
    action__152_ : (terminal Next) -> action__ Action.
    action__153_ : (terminal Next) -> action__ Action determ.
    action__154_ : (terminal Next) -> action__ Action.
    action__155_ : (terminal Next) -> action__ Action.

clauses
    action__000_("(") = shift_(007).
    action__000_("[") = shift_(008).
    action__000_("^") = shift_(009).
    action__000_("atId_") = shift_(010).
    action__000_("boolean_") = shift_(011).
    action__000_("if") = shift_(012).
    action__000_("isSubnodeOf_") = shift_(013).
    action__000_("lowercaseId_") = shift_(014).
    action__000_("not_") = shift_(015).
    action__000_("number_") = shift_(016).
    action__000_("plus_") = shift_(017).
    action__000_("string_") = shift_(018).
    action__000_("uppercaseId_") = shift_(019).

clauses
    action__001_(".") = shift_(020) :-
        !.
    action__001_("all_") = shift_(021) :-
        !.
    action__001_("asof_") = shift_(022) :-
        !.
    action__001_("containedIn_") = shift_(023) :-
        !.
    action__001_(_) = exp_r22_.

clauses
    action__002_("andop_") = shift_(024) :-
        !.
    action__002_("bitwise_") = shift_(025) :-
        !.
    action__002_("compare_") = shift_(026) :-
        !.
    action__002_("intdiv_") = shift_(027) :-
        !.
    action__002_("isIN_") = shift_(028) :-
        !.
    action__002_("mult_") = shift_(029) :-
        !.
    action__002_("orop_") = shift_(030) :-
        !.
    action__002_("plus_") = shift_(031) :-
        !.
    action__002_(_) = accept_.

clauses
    action__003_("(") = shift_(032).

clauses
    action__004_(_) = funcName_r1_.

clauses
    action__005_(".@") = shift_(033) :-
        !.
    action__005_(_) = attr_list_r2_.

clauses
    action__006_(_) = funcName_r2_.

clauses
    action__007_("(") = shift_(007).
    action__007_("[") = shift_(008).
    action__007_("^") = shift_(009).
    action__007_("atId_") = shift_(010).
    action__007_("boolean_") = shift_(011).
    action__007_("if") = shift_(012).
    action__007_("isSubnodeOf_") = shift_(013).
    action__007_("lowercaseId_") = shift_(014).
    action__007_("not_") = shift_(015).
    action__007_("number_") = shift_(016).
    action__007_("plus_") = shift_(017).
    action__007_("string_") = shift_(018).
    action__007_("uppercaseId_") = shift_(019).

clauses
    action__008_("string_") = shift_(035).

clauses
    action__009_("lowercaseId_") = shift_(036).
    action__009_("uppercaseId_") = shift_(037).

clauses
    action__010_(_) = exp_r1_.

clauses
    action__011_(_) = exp_r18_.

clauses
    action__012_("(") = shift_(007).
    action__012_("[") = shift_(008).
    action__012_("^") = shift_(009).
    action__012_("atId_") = shift_(010).
    action__012_("boolean_") = shift_(011).
    action__012_("if") = shift_(012).
    action__012_("isSubnodeOf_") = shift_(013).
    action__012_("lowercaseId_") = shift_(014).
    action__012_("not_") = shift_(015).
    action__012_("number_") = shift_(016).
    action__012_("plus_") = shift_(017).
    action__012_("string_") = shift_(018).
    action__012_("uppercaseId_") = shift_(019).

clauses
    action__013_("(") = shift_(040).

clauses
    action__014_(")") = nameSingle_r1_ :-
        !.
    action__014_(",") = nameSingle_r1_ :-
        !.
    action__014_(".") = nameSingle_r1_ :-
        !.
    action__014_(".@") = nameSingle_r1_ :-
        !.
    action__014_("all_") = nameSingle_r1_ :-
        !.
    action__014_("andop_") = nameSingle_r1_ :-
        !.
    action__014_("ascDesc_") = nameSingle_r1_ :-
        !.
    action__014_("asof_") = nameSingle_r1_ :-
        !.
    action__014_("bitwise_") = nameSingle_r1_ :-
        !.
    action__014_("compare_") = nameSingle_r1_ :-
        !.
    action__014_("containedIn_") = nameSingle_r1_ :-
        !.
    action__014_("else") = nameSingle_r1_ :-
        !.
    action__014_("elseif") = nameSingle_r1_ :-
        !.
    action__014_("end") = nameSingle_r1_ :-
        !.
    action__014_("end__") = nameSingle_r1_ :-
        !.
    action__014_("intdiv_") = nameSingle_r1_ :-
        !.
    action__014_("isIN_") = nameSingle_r1_ :-
        !.
    action__014_("mult_") = nameSingle_r1_ :-
        !.
    action__014_("order_") = nameSingle_r1_ :-
        !.
    action__014_("orop_") = nameSingle_r1_ :-
        !.
    action__014_("plus_") = nameSingle_r1_ :-
        !.
    action__014_("rows_range_") = nameSingle_r1_ :-
        !.
    action__014_("then") = nameSingle_r1_ :-
        !.
    action__014_(_) = lowerName_r1_.

clauses
    action__015_("(") = shift_(007).
    action__015_("[") = shift_(008).
    action__015_("^") = shift_(009).
    action__015_("atId_") = shift_(010).
    action__015_("boolean_") = shift_(011).
    action__015_("if") = shift_(012).
    action__015_("isSubnodeOf_") = shift_(013).
    action__015_("lowercaseId_") = shift_(014).
    action__015_("not_") = shift_(015).
    action__015_("number_") = shift_(016).
    action__015_("plus_") = shift_(017).
    action__015_("string_") = shift_(018).
    action__015_("uppercaseId_") = shift_(019).

clauses
    action__016_(_) = exp_r17_.

clauses
    action__017_("(") = shift_(007).
    action__017_("[") = shift_(008).
    action__017_("^") = shift_(009).
    action__017_("atId_") = shift_(010).
    action__017_("boolean_") = shift_(011).
    action__017_("if") = shift_(012).
    action__017_("isSubnodeOf_") = shift_(013).
    action__017_("lowercaseId_") = shift_(014).
    action__017_("not_") = shift_(015).
    action__017_("number_") = shift_(016).
    action__017_("plus_") = shift_(017).
    action__017_("string_") = shift_(018).
    action__017_("uppercaseId_") = shift_(019).

clauses
    action__018_("string_") = shift_(043) :-
        !.
    action__018_(_) = exp_r19_.

clauses
    action__019_(")") = nameSingle_r2_ :-
        !.
    action__019_(",") = nameSingle_r2_ :-
        !.
    action__019_(".") = nameSingle_r2_ :-
        !.
    action__019_(".@") = nameSingle_r2_ :-
        !.
    action__019_("all_") = nameSingle_r2_ :-
        !.
    action__019_("andop_") = nameSingle_r2_ :-
        !.
    action__019_("ascDesc_") = nameSingle_r2_ :-
        !.
    action__019_("asof_") = nameSingle_r2_ :-
        !.
    action__019_("bitwise_") = nameSingle_r2_ :-
        !.
    action__019_("compare_") = nameSingle_r2_ :-
        !.
    action__019_("containedIn_") = nameSingle_r2_ :-
        !.
    action__019_("else") = nameSingle_r2_ :-
        !.
    action__019_("elseif") = nameSingle_r2_ :-
        !.
    action__019_("end") = nameSingle_r2_ :-
        !.
    action__019_("end__") = nameSingle_r2_ :-
        !.
    action__019_("intdiv_") = nameSingle_r2_ :-
        !.
    action__019_("isIN_") = nameSingle_r2_ :-
        !.
    action__019_("mult_") = nameSingle_r2_ :-
        !.
    action__019_("order_") = nameSingle_r2_ :-
        !.
    action__019_("orop_") = nameSingle_r2_ :-
        !.
    action__019_("plus_") = nameSingle_r2_ :-
        !.
    action__019_("rows_range_") = nameSingle_r2_ :-
        !.
    action__019_("then") = nameSingle_r2_ :-
        !.
    action__019_(_) = upperName_r1_.

clauses
    action__020_("[") = shift_(008).
    action__020_("^") = shift_(009).
    action__020_("lowercaseId_") = shift_(045).
    action__020_("uppercaseId_") = shift_(046).

clauses
    action__021_(_) = exp_r14_.

clauses
    action__022_("(") = shift_(007).
    action__022_("[") = shift_(008).
    action__022_("^") = shift_(009).
    action__022_("atId_") = shift_(010).
    action__022_("boolean_") = shift_(011).
    action__022_("if") = shift_(012).
    action__022_("isSubnodeOf_") = shift_(013).
    action__022_("lowercaseId_") = shift_(014).
    action__022_("not_") = shift_(015).
    action__022_("number_") = shift_(016).
    action__022_("plus_") = shift_(017).
    action__022_("string_") = shift_(018).
    action__022_("uppercaseId_") = shift_(019).

clauses
    action__023_("string_") = shift_(048).

clauses
    action__024_("(") = shift_(007).
    action__024_("[") = shift_(008).
    action__024_("^") = shift_(009).
    action__024_("atId_") = shift_(010).
    action__024_("boolean_") = shift_(011).
    action__024_("if") = shift_(012).
    action__024_("isSubnodeOf_") = shift_(013).
    action__024_("lowercaseId_") = shift_(014).
    action__024_("not_") = shift_(015).
    action__024_("number_") = shift_(016).
    action__024_("plus_") = shift_(017).
    action__024_("string_") = shift_(018).
    action__024_("uppercaseId_") = shift_(019).

clauses
    action__025_("(") = shift_(007).
    action__025_("[") = shift_(008).
    action__025_("^") = shift_(009).
    action__025_("atId_") = shift_(010).
    action__025_("boolean_") = shift_(011).
    action__025_("if") = shift_(012).
    action__025_("isSubnodeOf_") = shift_(013).
    action__025_("lowercaseId_") = shift_(014).
    action__025_("not_") = shift_(015).
    action__025_("number_") = shift_(016).
    action__025_("plus_") = shift_(017).
    action__025_("string_") = shift_(018).
    action__025_("uppercaseId_") = shift_(019).

clauses
    action__026_("(") = shift_(007).
    action__026_("[") = shift_(008).
    action__026_("^") = shift_(009).
    action__026_("atId_") = shift_(010).
    action__026_("boolean_") = shift_(011).
    action__026_("if") = shift_(012).
    action__026_("isSubnodeOf_") = shift_(013).
    action__026_("lowercaseId_") = shift_(014).
    action__026_("not_") = shift_(015).
    action__026_("number_") = shift_(016).
    action__026_("plus_") = shift_(017).
    action__026_("string_") = shift_(018).
    action__026_("uppercaseId_") = shift_(019).

clauses
    action__027_("(") = shift_(007).
    action__027_("[") = shift_(008).
    action__027_("^") = shift_(009).
    action__027_("atId_") = shift_(010).
    action__027_("boolean_") = shift_(011).
    action__027_("if") = shift_(012).
    action__027_("isSubnodeOf_") = shift_(013).
    action__027_("lowercaseId_") = shift_(014).
    action__027_("not_") = shift_(015).
    action__027_("number_") = shift_(016).
    action__027_("plus_") = shift_(017).
    action__027_("string_") = shift_(018).
    action__027_("uppercaseId_") = shift_(019).

clauses
    action__028_("(") = shift_(053).

clauses
    action__029_("(") = shift_(007).
    action__029_("[") = shift_(008).
    action__029_("^") = shift_(009).
    action__029_("atId_") = shift_(010).
    action__029_("boolean_") = shift_(011).
    action__029_("if") = shift_(012).
    action__029_("isSubnodeOf_") = shift_(013).
    action__029_("lowercaseId_") = shift_(014).
    action__029_("not_") = shift_(015).
    action__029_("number_") = shift_(016).
    action__029_("plus_") = shift_(017).
    action__029_("string_") = shift_(018).
    action__029_("uppercaseId_") = shift_(019).

clauses
    action__030_("(") = shift_(007).
    action__030_("[") = shift_(008).
    action__030_("^") = shift_(009).
    action__030_("atId_") = shift_(010).
    action__030_("boolean_") = shift_(011).
    action__030_("if") = shift_(012).
    action__030_("isSubnodeOf_") = shift_(013).
    action__030_("lowercaseId_") = shift_(014).
    action__030_("not_") = shift_(015).
    action__030_("number_") = shift_(016).
    action__030_("plus_") = shift_(017).
    action__030_("string_") = shift_(018).
    action__030_("uppercaseId_") = shift_(019).

clauses
    action__031_("(") = shift_(007).
    action__031_("[") = shift_(008).
    action__031_("^") = shift_(009).
    action__031_("atId_") = shift_(010).
    action__031_("boolean_") = shift_(011).
    action__031_("if") = shift_(012).
    action__031_("isSubnodeOf_") = shift_(013).
    action__031_("lowercaseId_") = shift_(014).
    action__031_("not_") = shift_(015).
    action__031_("number_") = shift_(016).
    action__031_("plus_") = shift_(017).
    action__031_("string_") = shift_(018).
    action__031_("uppercaseId_") = shift_(019).

clauses
    action__032_("(") = shift_(007) :-
        !.
    action__032_("[") = shift_(008) :-
        !.
    action__032_("^") = shift_(009) :-
        !.
    action__032_("atId_") = shift_(010) :-
        !.
    action__032_("boolean_") = shift_(011) :-
        !.
    action__032_("if") = shift_(012) :-
        !.
    action__032_("isSubnodeOf_") = shift_(013) :-
        !.
    action__032_("lowercaseId_") = shift_(014) :-
        !.
    action__032_("not_") = shift_(015) :-
        !.
    action__032_("number_") = shift_(016) :-
        !.
    action__032_("plus_") = shift_(017) :-
        !.
    action__032_("string_") = shift_(018) :-
        !.
    action__032_("uppercaseId_") = shift_(019) :-
        !.
    action__032_(_) = argument_list_opt_r1_.

clauses
    action__033_("[") = shift_(008).
    action__033_("^") = shift_(009).
    action__033_("lowercaseId_") = shift_(045).
    action__033_("uppercaseId_") = shift_(046).

clauses
    action__034_(")") = shift_(061).
    action__034_(",") = shift_(062).
    action__034_("andop_") = shift_(024).
    action__034_("bitwise_") = shift_(025).
    action__034_("compare_") = shift_(026).
    action__034_("intdiv_") = shift_(027).
    action__034_("isIN_") = shift_(028).
    action__034_("mult_") = shift_(029).
    action__034_("orop_") = shift_(030).
    action__034_("plus_") = shift_(031).

clauses
    action__035_("]") = shift_(063).

clauses
    action__036_(_) = nameSingle_r4_.

clauses
    action__037_(_) = nameSingle_r5_.

clauses
    action__038_("andop_") = shift_(024) :-
        !.
    action__038_("bitwise_") = shift_(025) :-
        !.
    action__038_("compare_") = shift_(026) :-
        !.
    action__038_("intdiv_") = shift_(027) :-
        !.
    action__038_("isIN_") = shift_(028) :-
        !.
    action__038_("mult_") = shift_(029) :-
        !.
    action__038_("orop_") = shift_(030) :-
        !.
    action__038_("plus_") = shift_(031) :-
        !.
    action__038_(_) = formulaSingle_r1_.

clauses
    action__039_("then") = shift_(064).

clauses
    action__040_("[") = shift_(008).
    action__040_("^") = shift_(009).
    action__040_("lowercaseId_") = shift_(045).
    action__040_("uppercaseId_") = shift_(046).

clauses
    action__041_("bitwise_") = shift_(025) :-
        !.
    action__041_("compare_") = shift_(026) :-
        !.
    action__041_("intdiv_") = shift_(027) :-
        !.
    action__041_("isIN_") = shift_(028) :-
        !.
    action__041_("mult_") = shift_(029) :-
        !.
    action__041_("plus_") = shift_(031) :-
        !.
    action__041_(_) = exp_r12_.

clauses
    action__042_("bitwise_") = shift_(025) :-
        !.
    action__042_("compare_") = shift_(026) :-
        !.
    action__042_("intdiv_") = shift_(027) :-
        !.
    action__042_("isIN_") = shift_(028) :-
        !.
    action__042_("mult_") = shift_(029) :-
        !.
    action__042_(_) = exp_r2_.

clauses
    action__043_(_) = exp_r20_.

clauses
    action__044_(_) = attr_list_r3_.

clauses
    action__045_(_) = nameSingle_r1_.

clauses
    action__046_(_) = nameSingle_r2_.

clauses
    action__047_(_) = exp_r13_.

clauses
    action__048_(",") = shift_(066).

clauses
    action__049_("andop_") = shift_(024) :-
        !.
    action__049_("bitwise_") = shift_(025) :-
        !.
    action__049_("compare_") = shift_(026) :-
        !.
    action__049_("intdiv_") = shift_(027) :-
        !.
    action__049_("isIN_") = shift_(028) :-
        !.
    action__049_("mult_") = shift_(029) :-
        !.
    action__049_("plus_") = shift_(031) :-
        !.
    action__049_(_) = exp_r8_.

clauses
    action__050_("compare_") = shift_(026) :-
        !.
    action__050_("intdiv_") = shift_(027) :-
        !.
    action__050_("isIN_") = shift_(028) :-
        !.
    action__050_(_) = exp_r4_.

clauses
    action__051_("isIN_") = shift_(028) :-
        !.
    action__051_("compare_") = error_ :-
        !.
    action__051_(_) = exp_r3_.

clauses
    action__052_("compare_") = shift_(026) :-
        !.
    action__052_("isIN_") = shift_(028) :-
        !.
    action__052_(_) = exp_r5_.

clauses
    action__053_("(") = shift_(007).
    action__053_("[") = shift_(008).
    action__053_("^") = shift_(009).
    action__053_("atId_") = shift_(010).
    action__053_("boolean_") = shift_(011).
    action__053_("if") = shift_(012).
    action__053_("isSubnodeOf_") = shift_(013).
    action__053_("lowercaseId_") = shift_(014).
    action__053_("not_") = shift_(015).
    action__053_("number_") = shift_(016).
    action__053_("plus_") = shift_(017).
    action__053_("string_") = shift_(018).
    action__053_("uppercaseId_") = shift_(019).

clauses
    action__054_("bitwise_") = shift_(025) :-
        !.
    action__054_("compare_") = shift_(026) :-
        !.
    action__054_("intdiv_") = shift_(027) :-
        !.
    action__054_("isIN_") = shift_(028) :-
        !.
    action__054_(_) = exp_r6_.

clauses
    action__055_("andop_") = shift_(024) :-
        !.
    action__055_("bitwise_") = shift_(025) :-
        !.
    action__055_("compare_") = shift_(026) :-
        !.
    action__055_("intdiv_") = shift_(027) :-
        !.
    action__055_("isIN_") = shift_(028) :-
        !.
    action__055_("mult_") = shift_(029) :-
        !.
    action__055_("orop_") = shift_(030) :-
        !.
    action__055_("plus_") = shift_(031) :-
        !.
    action__055_(_) = exp_r9_.

clauses
    action__056_("bitwise_") = shift_(025) :-
        !.
    action__056_("compare_") = shift_(026) :-
        !.
    action__056_("intdiv_") = shift_(027) :-
        !.
    action__056_("isIN_") = shift_(028) :-
        !.
    action__056_("mult_") = shift_(029) :-
        !.
    action__056_(_) = exp_r7_.

clauses
    action__057_(",") = shift_(068) :-
        !.
    action__057_(_) = argument_list_opt_r2_.

clauses
    action__058_(")") = shift_(069).

clauses
    action__059_(_) = argument_list_r1_.

clauses
    action__060_(_) = attr_list_r1_.

clauses
    action__061_(_) = exp_r16_.

clauses
    action__062_("(") = shift_(007).
    action__062_("[") = shift_(008).
    action__062_("^") = shift_(009).
    action__062_("atId_") = shift_(010).
    action__062_("boolean_") = shift_(011).
    action__062_("if") = shift_(012).
    action__062_("isSubnodeOf_") = shift_(013).
    action__062_("lowercaseId_") = shift_(014).
    action__062_("not_") = shift_(015).
    action__062_("number_") = shift_(016).
    action__062_("plus_") = shift_(017).
    action__062_("string_") = shift_(018).
    action__062_("uppercaseId_") = shift_(019).

clauses
    action__063_(_) = nameSingle_r3_.

clauses
    action__064_("(") = shift_(007).
    action__064_("[") = shift_(008).
    action__064_("^") = shift_(009).
    action__064_("atId_") = shift_(010).
    action__064_("boolean_") = shift_(011).
    action__064_("if") = shift_(012).
    action__064_("isSubnodeOf_") = shift_(013).
    action__064_("lowercaseId_") = shift_(014).
    action__064_("not_") = shift_(015).
    action__064_("number_") = shift_(016).
    action__064_("plus_") = shift_(017).
    action__064_("string_") = shift_(018).
    action__064_("uppercaseId_") = shift_(019).

clauses
    action__065_(",") = shift_(072).
    action__065_(".") = shift_(020).

clauses
    action__066_("string_") = shift_(073).

clauses
    action__067_(")") = shift_(074).
    action__067_(",") = shift_(068).

clauses
    action__068_("(") = shift_(007).
    action__068_("[") = shift_(008).
    action__068_("^") = shift_(009).
    action__068_("atId_") = shift_(010).
    action__068_("boolean_") = shift_(011).
    action__068_("if") = shift_(012).
    action__068_("isSubnodeOf_") = shift_(013).
    action__068_("lowercaseId_") = shift_(014).
    action__068_("not_") = shift_(015).
    action__068_("number_") = shift_(016).
    action__068_("plus_") = shift_(017).
    action__068_("string_") = shift_(018).
    action__068_("uppercaseId_") = shift_(019).

clauses
    action__069_("over_") = shift_(076) :-
        !.
    action__069_(_) = exp_r21_.

clauses
    action__070_(")") = shift_(077).
    action__070_("andop_") = shift_(024).
    action__070_("bitwise_") = shift_(025).
    action__070_("compare_") = shift_(026).
    action__070_("intdiv_") = shift_(027).
    action__070_("isIN_") = shift_(028).
    action__070_("mult_") = shift_(029).
    action__070_("orop_") = shift_(030).
    action__070_("plus_") = shift_(031).

clauses
    action__071_("else") = shift_(079) :-
        !.
    action__071_("elseif") = shift_(080) :-
        !.
    action__071_(_) = ifExpressionElse_opt_r1_.

clauses
    action__072_("[") = shift_(008).
    action__072_("^") = shift_(009).
    action__072_("lowercaseId_") = shift_(045).
    action__072_("uppercaseId_") = shift_(046).

clauses
    action__073_(_) = exp_r15_.

clauses
    action__074_(_) = exp_r10_.

clauses
    action__075_(_) = argument_list_r2_.

clauses
    action__076_("(") = shift_(082).

clauses
    action__077_(_) = exp_r25_.

clauses
    action__078_("end") = shift_(083).

clauses
    action__079_("(") = shift_(007) :-
        !.
    action__079_("[") = shift_(008) :-
        !.
    action__079_("^") = shift_(009) :-
        !.
    action__079_("atId_") = shift_(010) :-
        !.
    action__079_("boolean_") = shift_(011) :-
        !.
    action__079_("if") = shift_(012) :-
        !.
    action__079_("isSubnodeOf_") = shift_(013) :-
        !.
    action__079_("lowercaseId_") = shift_(014) :-
        !.
    action__079_("not_") = shift_(015) :-
        !.
    action__079_("number_") = shift_(016) :-
        !.
    action__079_("plus_") = shift_(017) :-
        !.
    action__079_("string_") = shift_(018) :-
        !.
    action__079_("uppercaseId_") = shift_(019) :-
        !.
    action__079_(_) = formulaSingleOpt_r1_.

clauses
    action__080_("(") = shift_(007).
    action__080_("[") = shift_(008).
    action__080_("^") = shift_(009).
    action__080_("atId_") = shift_(010).
    action__080_("boolean_") = shift_(011).
    action__080_("if") = shift_(012).
    action__080_("isSubnodeOf_") = shift_(013).
    action__080_("lowercaseId_") = shift_(014).
    action__080_("not_") = shift_(015).
    action__080_("number_") = shift_(016).
    action__080_("plus_") = shift_(017).
    action__080_("string_") = shift_(018).
    action__080_("uppercaseId_") = shift_(019).

clauses
    action__081_(",") = shift_(086).
    action__081_(".") = shift_(020).

clauses
    action__082_("partition_") = shift_(088) :-
        !.
    action__082_(_) = partitionByOpt_r1_.

clauses
    action__083_(_) = exp_r23_.

clauses
    action__084_(_) = ifExpressionElse_opt_r2_.

clauses
    action__085_("then") = shift_(089).

clauses
    action__086_("(") = shift_(007).
    action__086_("[") = shift_(008).
    action__086_("^") = shift_(009).
    action__086_("atId_") = shift_(010).
    action__086_("boolean_") = shift_(011).
    action__086_("if") = shift_(012).
    action__086_("isSubnodeOf_") = shift_(013).
    action__086_("lowercaseId_") = shift_(014).
    action__086_("not_") = shift_(015).
    action__086_("number_") = shift_(016).
    action__086_("plus_") = shift_(017).
    action__086_("string_") = shift_(018).
    action__086_("uppercaseId_") = shift_(019).

clauses
    action__087_("order_") = shift_(092) :-
        !.
    action__087_(_) = orderByOpt_r1_.

clauses
    action__088_("by_") = shift_(093).

clauses
    action__089_("(") = shift_(007) :-
        !.
    action__089_("[") = shift_(008) :-
        !.
    action__089_("^") = shift_(009) :-
        !.
    action__089_("atId_") = shift_(010) :-
        !.
    action__089_("boolean_") = shift_(011) :-
        !.
    action__089_("if") = shift_(012) :-
        !.
    action__089_("isSubnodeOf_") = shift_(013) :-
        !.
    action__089_("lowercaseId_") = shift_(014) :-
        !.
    action__089_("not_") = shift_(015) :-
        !.
    action__089_("number_") = shift_(016) :-
        !.
    action__089_("plus_") = shift_(017) :-
        !.
    action__089_("string_") = shift_(018) :-
        !.
    action__089_("uppercaseId_") = shift_(019) :-
        !.
    action__089_(_) = formulaSingleOpt_r1_.

clauses
    action__090_(")") = shift_(095).
    action__090_(",") = shift_(068).

clauses
    action__091_("rows_range_") = shift_(097) :-
        !.
    action__091_(_) = rowsOrRangeOpt_r1_.

clauses
    action__092_("by_") = shift_(098).

clauses
    action__093_("(") = shift_(007).
    action__093_("[") = shift_(008).
    action__093_("^") = shift_(009).
    action__093_("atId_") = shift_(010).
    action__093_("boolean_") = shift_(011).
    action__093_("if") = shift_(012).
    action__093_("isSubnodeOf_") = shift_(013).
    action__093_("lowercaseId_") = shift_(014).
    action__093_("not_") = shift_(015).
    action__093_("number_") = shift_(016).
    action__093_("plus_") = shift_(017).
    action__093_("string_") = shift_(018).
    action__093_("uppercaseId_") = shift_(019).

clauses
    action__094_("else") = shift_(079) :-
        !.
    action__094_("elseif") = shift_(080) :-
        !.
    action__094_(_) = ifExpressionElse_opt_r1_.

clauses
    action__095_(_) = exp_r11_.

clauses
    action__096_(")") = shift_(101).

clauses
    action__097_("between") = shift_(105).
    action__097_("current") = shift_(106).
    action__097_("number_") = shift_(107).
    action__097_("unbounded") = shift_(108).

clauses
    action__098_("(") = shift_(007).
    action__098_("[") = shift_(008).
    action__098_("^") = shift_(009).
    action__098_("atId_") = shift_(010).
    action__098_("boolean_") = shift_(011).
    action__098_("if") = shift_(012).
    action__098_("isSubnodeOf_") = shift_(013).
    action__098_("lowercaseId_") = shift_(014).
    action__098_("not_") = shift_(015).
    action__098_("number_") = shift_(016).
    action__098_("plus_") = shift_(017).
    action__098_("string_") = shift_(018).
    action__098_("uppercaseId_") = shift_(019).

clauses
    action__099_(",") = shift_(110) :-
        !.
    action__099_("andop_") = shift_(024) :-
        !.
    action__099_("bitwise_") = shift_(025) :-
        !.
    action__099_("compare_") = shift_(026) :-
        !.
    action__099_("intdiv_") = shift_(027) :-
        !.
    action__099_("isIN_") = shift_(028) :-
        !.
    action__099_("mult_") = shift_(029) :-
        !.
    action__099_("orop_") = shift_(030) :-
        !.
    action__099_("plus_") = shift_(031) :-
        !.
    action__099_(_) = partitionByOpt_r2_.

clauses
    action__100_(_) = ifExpressionElse_opt_r3_.

clauses
    action__101_(_) = exp_r24_.

clauses
    action__102_(_) = rowsOrRangeOpt_r4_.

clauses
    action__103_(_) = rowsOrRangeOpt_r2_.

clauses
    action__104_(_) = rowsOrRangeOpt_r3_.

clauses
    action__105_("current") = shift_(106).
    action__105_("number_") = shift_(115).
    action__105_("unbounded") = shift_(108).

clauses
    action__106_("row") = shift_(116).

clauses
    action__107_("preceding") = shift_(117).

clauses
    action__108_("preceding") = shift_(118).

clauses
    action__109_("andop_") = shift_(024) :-
        !.
    action__109_("ascDesc_") = shift_(120) :-
        !.
    action__109_("bitwise_") = shift_(025) :-
        !.
    action__109_("compare_") = shift_(026) :-
        !.
    action__109_("intdiv_") = shift_(027) :-
        !.
    action__109_("isIN_") = shift_(028) :-
        !.
    action__109_("mult_") = shift_(029) :-
        !.
    action__109_("orop_") = shift_(030) :-
        !.
    action__109_("plus_") = shift_(031) :-
        !.
    action__109_(_) = orderBy_r1_.

clauses
    action__110_("(") = shift_(007).
    action__110_("[") = shift_(008).
    action__110_("^") = shift_(009).
    action__110_("atId_") = shift_(010).
    action__110_("boolean_") = shift_(011).
    action__110_("if") = shift_(012).
    action__110_("isSubnodeOf_") = shift_(013).
    action__110_("lowercaseId_") = shift_(014).
    action__110_("not_") = shift_(015).
    action__110_("number_") = shift_(016).
    action__110_("plus_") = shift_(017).
    action__110_("string_") = shift_(018).
    action__110_("uppercaseId_") = shift_(019).

clauses
    action__111_("_and_") = shift_(122).

clauses
    action__112_("_and_") = shift_(123).

clauses
    action__113_("_and_") = shift_(124).

clauses
    action__114_("_and_") = shift_(125).

clauses
    action__115_("following") = shift_(126).
    action__115_("preceding") = shift_(117).

clauses
    action__116_(_) = currentRow_r1_.

clauses
    action__117_(_) = valuePreceding_r1_.

clauses
    action__118_(_) = unboundedPreceding_r1_.

clauses
    action__119_(",") = shift_(127) :-
        !.
    action__119_(_) = orderByOpt_r2_.

clauses
    action__120_(_) = orderBy_r2_.

clauses
    action__121_(",") = shift_(128) :-
        !.
    action__121_("andop_") = shift_(024) :-
        !.
    action__121_("bitwise_") = shift_(025) :-
        !.
    action__121_("compare_") = shift_(026) :-
        !.
    action__121_("intdiv_") = shift_(027) :-
        !.
    action__121_("isIN_") = shift_(028) :-
        !.
    action__121_("mult_") = shift_(029) :-
        !.
    action__121_("orop_") = shift_(030) :-
        !.
    action__121_("plus_") = shift_(031) :-
        !.
    action__121_(_) = partitionByOpt_r3_.

clauses
    action__122_("current") = shift_(106).
    action__122_("number_") = shift_(132).
    action__122_("unbounded") = shift_(133).

clauses
    action__123_("current") = shift_(106).
    action__123_("number_") = shift_(115).
    action__123_("unbounded") = shift_(133).

clauses
    action__124_("number_") = shift_(132).
    action__124_("unbounded") = shift_(133).

clauses
    action__125_("current") = shift_(106).
    action__125_("number_") = shift_(115).
    action__125_("unbounded") = shift_(133).

clauses
    action__126_(_) = valueFollowing_r1_.

clauses
    action__127_("(") = shift_(007).
    action__127_("[") = shift_(008).
    action__127_("^") = shift_(009).
    action__127_("atId_") = shift_(010).
    action__127_("boolean_") = shift_(011).
    action__127_("if") = shift_(012).
    action__127_("isSubnodeOf_") = shift_(013).
    action__127_("lowercaseId_") = shift_(014).
    action__127_("not_") = shift_(015).
    action__127_("number_") = shift_(016).
    action__127_("plus_") = shift_(017).
    action__127_("string_") = shift_(018).
    action__127_("uppercaseId_") = shift_(019).

clauses
    action__128_("(") = shift_(007).
    action__128_("[") = shift_(008).
    action__128_("^") = shift_(009).
    action__128_("atId_") = shift_(010).
    action__128_("boolean_") = shift_(011).
    action__128_("if") = shift_(012).
    action__128_("isSubnodeOf_") = shift_(013).
    action__128_("lowercaseId_") = shift_(014).
    action__128_("not_") = shift_(015).
    action__128_("number_") = shift_(016).
    action__128_("plus_") = shift_(017).
    action__128_("string_") = shift_(018).
    action__128_("uppercaseId_") = shift_(019).

clauses
    action__129_(_) = rowsOrRangeOpt_r13_.

clauses
    action__130_(_) = rowsOrRangeOpt_r14_.

clauses
    action__131_(_) = rowsOrRangeOpt_r15_.

clauses
    action__132_("following") = shift_(126).

clauses
    action__133_("following") = shift_(146).

clauses
    action__134_(_) = rowsOrRangeOpt_r6_.

clauses
    action__135_(_) = rowsOrRangeOpt_r7_.

clauses
    action__136_(_) = rowsOrRangeOpt_r8_.

clauses
    action__137_(_) = rowsOrRangeOpt_r5_.

clauses
    action__138_(_) = rowsOrRangeOpt_r17_.

clauses
    action__139_(_) = rowsOrRangeOpt_r16_.

clauses
    action__140_(_) = rowsOrRangeOpt_r10_.

clauses
    action__141_(_) = rowsOrRangeOpt_r11_.

clauses
    action__142_(_) = rowsOrRangeOpt_r12_.

clauses
    action__143_(_) = rowsOrRangeOpt_r9_.

clauses
    action__144_("andop_") = shift_(024) :-
        !.
    action__144_("ascDesc_") = shift_(120) :-
        !.
    action__144_("bitwise_") = shift_(025) :-
        !.
    action__144_("compare_") = shift_(026) :-
        !.
    action__144_("intdiv_") = shift_(027) :-
        !.
    action__144_("isIN_") = shift_(028) :-
        !.
    action__144_("mult_") = shift_(029) :-
        !.
    action__144_("orop_") = shift_(030) :-
        !.
    action__144_("plus_") = shift_(031) :-
        !.
    action__144_(_) = orderBy_r1_.

clauses
    action__145_(",") = shift_(148) :-
        !.
    action__145_("andop_") = shift_(024) :-
        !.
    action__145_("bitwise_") = shift_(025) :-
        !.
    action__145_("compare_") = shift_(026) :-
        !.
    action__145_("intdiv_") = shift_(027) :-
        !.
    action__145_("isIN_") = shift_(028) :-
        !.
    action__145_("mult_") = shift_(029) :-
        !.
    action__145_("orop_") = shift_(030) :-
        !.
    action__145_("plus_") = shift_(031) :-
        !.
    action__145_(_) = partitionByOpt_r4_.

clauses
    action__146_(_) = unboundedFollowing_r1_.

clauses
    action__147_(",") = shift_(149) :-
        !.
    action__147_(_) = orderByOpt_r3_.

clauses
    action__148_("(") = shift_(007).
    action__148_("[") = shift_(008).
    action__148_("^") = shift_(009).
    action__148_("atId_") = shift_(010).
    action__148_("boolean_") = shift_(011).
    action__148_("if") = shift_(012).
    action__148_("isSubnodeOf_") = shift_(013).
    action__148_("lowercaseId_") = shift_(014).
    action__148_("not_") = shift_(015).
    action__148_("number_") = shift_(016).
    action__148_("plus_") = shift_(017).
    action__148_("string_") = shift_(018).
    action__148_("uppercaseId_") = shift_(019).

clauses
    action__149_("(") = shift_(007).
    action__149_("[") = shift_(008).
    action__149_("^") = shift_(009).
    action__149_("atId_") = shift_(010).
    action__149_("boolean_") = shift_(011).
    action__149_("if") = shift_(012).
    action__149_("isSubnodeOf_") = shift_(013).
    action__149_("lowercaseId_") = shift_(014).
    action__149_("not_") = shift_(015).
    action__149_("number_") = shift_(016).
    action__149_("plus_") = shift_(017).
    action__149_("string_") = shift_(018).
    action__149_("uppercaseId_") = shift_(019).

clauses
    action__150_("andop_") = shift_(024) :-
        !.
    action__150_("bitwise_") = shift_(025) :-
        !.
    action__150_("compare_") = shift_(026) :-
        !.
    action__150_("intdiv_") = shift_(027) :-
        !.
    action__150_("isIN_") = shift_(028) :-
        !.
    action__150_("mult_") = shift_(029) :-
        !.
    action__150_("orop_") = shift_(030) :-
        !.
    action__150_("plus_") = shift_(031) :-
        !.
    action__150_(_) = partitionByOpt_r5_.

clauses
    action__151_("andop_") = shift_(024) :-
        !.
    action__151_("ascDesc_") = shift_(120) :-
        !.
    action__151_("bitwise_") = shift_(025) :-
        !.
    action__151_("compare_") = shift_(026) :-
        !.
    action__151_("intdiv_") = shift_(027) :-
        !.
    action__151_("isIN_") = shift_(028) :-
        !.
    action__151_("mult_") = shift_(029) :-
        !.
    action__151_("orop_") = shift_(030) :-
        !.
    action__151_("plus_") = shift_(031) :-
        !.
    action__151_(_) = orderBy_r1_.

clauses
    action__152_(",") = shift_(153) :-
        !.
    action__152_(_) = orderByOpt_r4_.

clauses
    action__153_("(") = shift_(007).
    action__153_("[") = shift_(008).
    action__153_("^") = shift_(009).
    action__153_("atId_") = shift_(010).
    action__153_("boolean_") = shift_(011).
    action__153_("if") = shift_(012).
    action__153_("isSubnodeOf_") = shift_(013).
    action__153_("lowercaseId_") = shift_(014).
    action__153_("not_") = shift_(015).
    action__153_("number_") = shift_(016).
    action__153_("plus_") = shift_(017).
    action__153_("string_") = shift_(018).
    action__153_("uppercaseId_") = shift_(019).

clauses
    action__154_("andop_") = shift_(024) :-
        !.
    action__154_("ascDesc_") = shift_(120) :-
        !.
    action__154_("bitwise_") = shift_(025) :-
        !.
    action__154_("compare_") = shift_(026) :-
        !.
    action__154_("intdiv_") = shift_(027) :-
        !.
    action__154_("isIN_") = shift_(028) :-
        !.
    action__154_("mult_") = shift_(029) :-
        !.
    action__154_("orop_") = shift_(030) :-
        !.
    action__154_("plus_") = shift_(031) :-
        !.
    action__154_(_) = orderBy_r1_.

clauses
    action__155_(_) = orderByOpt_r5_.

end implement expressionGrm
