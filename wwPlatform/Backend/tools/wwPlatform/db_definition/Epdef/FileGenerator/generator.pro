implement generator
    open core, commonToken

 facts
    sys : systemToken := erroneous.
    db : optional{databaseToken} := none.
    grp : optional{groupToken} := none.
    obj : optional{objectToken} := none.
    reference:optional{referenceToken} := none.
    referenceFieldPair :optional{referenceFieldPairToken} := none.
    field:optional{fieldToken} := none.
    pp:optional{ppToken} := none.
    slice:optional{sliceToken} := none.
    enum:optional{enumToken} := none.
    enumfield:optional{enumFieldToken} := none.
    index:optional{indexToken} := none.
    indexfield:optional{indexFieldToken} := none.

    src : string := erroneous.
    dest : string := erroneous.
    destfolder : string := erroneous.
    out : outputStream_string := erroneous.

constructors
    new:(generator). % set of line - to generate internal

clauses
    new(Generator) :-
        src := Generator:src,
        dest := Generator:dest,
        destfolder := Generator:destfolder,

        sys := Generator:sys,
        db := Generator:db,
        grp := Generator:grp,
        obj := Generator:obj,
        out := Generator:out.


clauses
    newFile(Src, Dest, DestFolder) :-
        src := Src,
        dest := Dest,
        destfolder := DestFolder.

predicates
    evalConstraint_dt:(string Constraint, string* ExtentedProperties) determ.
    evalConstraintElement_dt:(string SingleConstraint, string ExtentedProperty) determ.

clauses
    evalConstraint_dt(Constraint, _) :-
        string::trim(Constraint) = "",
        !.
    evalConstraint_dt(Constraint, ExtentedProperties) :-
        C = list::getMember_nd(string::split_delimiter(Constraint, ",")),
            P = list::getMember_nd(ExtentedProperties),
            evalConstraintElement_dt(C,P),
            !.
clauses
    evalConstraintElement_dt(SingleConstraint, ExtentedProperty) :-
    %stdio::write("evalConstraintElement_dt(", SingleConstraint, "  - ", ExtentedProperty, ")\n"),
        string::compareIgnoreCase(SingleConstraint, ExtentedProperty) = equal,
        !.
    evalConstraintElement_dt(SingleConstraint, ExtentedProperty) :-
        string::rear(SingleConstraint, 1)= "%", % like
        string::front(SingleConstraint, string::length(SingleConstraint)-1, SingleConstraint1, _),
        string::tryFront(ExtentedProperty, string::length(SingleConstraint)-1, ExtentedProperty1, _),
        string::compareIgnoreCase(SingleConstraint1, ExtentedProperty1) = equal,
        !.
    evalConstraintElement_dt(SingleConstraint, ExtentedProperty) :-
        Pos = string::searchChar(SingleConstraint, '%'),
        string::front(SingleConstraint, Pos, SingleConstraint1, S1),
        string::tryFront(ExtentedProperty, Pos, ExtentedProperty1, ExtentedPropertyRest),
        evalConstraintElement_dt(SingleConstraint1, ExtentedProperty1), % equal in front of first %
        string::frontChar(S1, _, SC1), % skip the %
        if Pos2 = string::searchChar(SC1,  '%') then % 2 pct
            string::front(SC1, Pos2, Front, _),
            _ = string::search(ExtentedPropertyRest, Front, string::caseInsensitive)
        else
            string::compareIgnoreCase(SC1, string::rear(ExtentedProperty, string::length(SC1))) = equal
        end if.


predicates
    parseLines:(line*) -> fileDom.
    parseLines_inner:(line*) -> fileDom*.
clauses
    parseLines(Lines) = linelist(FileDomList) :-
        FileDomList = parseLines_inner(Lines).

clauses
    parseLines_inner([]) = [] :-
        !.
    parseLines_inner(Lines) = [Head | Tail] :-
        TailLines = parseLines([], "", [],  Lines, Head),
        Used2=   list::length(Lines) - list::length(TailLines) -2,
        if Used2 > 0  then
            L2 = list::take(2, list::drop(convert(positive, Used2), Lines))
        else
            L2 = []
        end if,
        tmp:write(predicate_name(), L2, list::take(3, TailLines), "\n"),
        Tail = parseLines_inner(TailLines).

predicates
    parseLines:(line* ParseStack, string Stop, string* OtherStop, line*, fileDom [out]) -> line* Unparsed.
    parseLine:(line* ParseStack, string Stop, string* OtherStop, line*, fileDom [out]) -> line* Unparsed.
    parseIf:(line* ParseStack,  line* FirstLineIsIf, fileDom [out]) -> line* Unparsed.
    parseLoop:(line* ParseStack,  line* FirstLineIsLoop, fileDom [out]) -> line* Unparsed.

clauses
    parseLoop(ParseStack,[tuple(Line, LineNo) | Rest], Loop) = LoopRest2 :-
        hasLoop(Line, _, Arg, Constraint, Delim),
        !,
        LoopRest = parseLines([tuple(Line, LineNo)|ParseStack], vEndLoopLine, [], Rest, Body),
        LoopRest == [tuple(EndLine, _EndLineNo) | LoopRest2],
        string::trim(EndLine) == vEndLoopLine,
        Loop = loop(Arg, Constraint, Delim, Body, LineNo).
    parseLoop(ParseStack,Lines,_) = _ :-
        exception::raise_error("loop:", parseStackStr(list::take(2, Lines)), "\n stack: ", parseStackStr(ParseStack)).

clauses
    parseIf(ParseStack,[tuple(Line, LineNo) | Rest], If) = IfRestLines :-
        hasIf(Line, true, _,_,_, Arg, Constraint),
        !,
        IfRest = parseLines([tuple(Line, LineNo)|ParseStack], vElseIfToken, [vElseLine, vEndIFLine], Rest, Body),
        IfRest == [tuple(EndLine, EndLineNo) | IfRest2],
        if string::trim(EndLine) = vEndIFLine then
            If = ifelse(Arg, LineNo, Constraint, Body, linelist([])),
            IfRestLines = IfRest2
        elseif string::trim(EndLine) = vElseLine then
            ElseRest = parseLines([tuple(Line, LineNo)|ParseStack], vEndIFLine, [], IfRest2, ElseBody),
            ElseRest == [tuple(EndIfLine, _) | IfRest3],
            string::trim(EndIfLine) == vEndIFLine,
            If = ifelse(Arg, LineNo, Constraint, Body, ElseBody),
            IfRestLines = IfRest3
        elseif string::hasPrefix(string::trimFront(EndLine), vElseIfPrefix, ElseIfRestLine) then
            NewIfLine = string::concat(vIfPrefix, ElseIfRestLine),
            ElseIfRest = parseLines([tuple(Line, EndLineNo)|ParseStack], "", [], [tuple(NewIfLine,EndLineNo) |IfRest2], ElseIfBody),
            If = ifelse(Arg, LineNo, Constraint, Body, ElseIfBody),
            IfRestLines = ElseIfRest
        else
            exception::raise_error("wrong end", tuple(EndLine, EndLineNo), " stack: ", parseStackStr(ParseStack))
        end if.
    parseIf(ParseStack,Lines,_) = _ :-
        exception::raise_error("if:", parseStackStr(list::take(2, Lines)), "\n stack: ", parseStackStr(ParseStack)).

clauses
%    parseLines(ParseStack,  Lines, _,_) = _ :-
%        tmp2:write("parseLines:\n", tuple(EndTokenList, OptToken), "\n", parseStackStr(list::take(12, Lines)), "\nparseStackStr:\n", parseStackStr(ParseStack), "\n\n"),
%        fail.
    parseLine(ParseStack,  _, _,[tuple(Line, LineNo) | Rest], Loop) = LoopRest:-
        hasLoop(Line, _,_,_,_),
        !,
        LoopRest = parseLoop(ParseStack,  [tuple(Line, LineNo) | Rest], Loop).
    parseLine(ParseStack,  _,_,[tuple(Line, LineNo) | Rest], If) = IfRest :-
        % if --- elseif
        hasIf(Line, true, _,_,_,_,_),
        !,
        IfRest = parseIf(ParseStack,  [tuple(Line, LineNo) | Rest], If).
    parseLine(_,  _,_,[Head| Rest], line(Head)) = Rest :- !.
    parseLine(_,  _,_,[], linelist([])) = [].

clauses
    parseLines(_,  "",_, [], linelist([])) = [] :-
        !.
    parseLines(ParseStack,  Stop, OtherStop, [], _) = _ :-
        !,
        exception::raise_error("end of data -searching for ", Stop, OtherStop, " stack: ", parseStackStr(ParseStack)).
    parseLines(_,  Stop, OtherStop,[tuple(Line, LineNo) | Rest], linelist([])) = [tuple(Line, LineNo) | Rest] :-
        not(Stop = ""),
        (Stop = string::trim(Line) or list::isMember(string::trim(Line), OtherStop) or (Stop = vElseIfToken and string::hasPrefix(string::trimFront(Line), vElseIfPrefix, _))),
        !.
    parseLines(ParseStack,  Stop, OtherStop,List, OutData) = Rest2 :-
        Rest1= parseLine(ParseStack,  Stop, OtherStop, List, OutData1),
        Rest2 =parseLines(ParseStack,  Stop, OtherStop, Rest1, OutData2),
        if OutData2 = linelist(L) then
            OutData= linelist([OutData1 |L])
        else
            OutData= linelist([OutData1 |[OutData2]])
        end if.

predicates
    parseStackStr:(tuple{string Line, integer LineNo}*) -> string.
clauses
    parseStackStr(ParseStackList) = Str :-
        Str = string::concatWithDelimiter([string::format("%-4d: %s", LineNo, Line)|| tuple(Line, LineNo)= list::getMember_nd(ParseStackList)], "\n").

predicates
    hasLoop:(string Line, string EndToken [out], loop_arg Arg [out], string Constraint[out], string Delim[out]) determ.

clauses
    hasLoop(Line, EndToken, Arg, Constraint, Delim) :-
        hasToken(Line, _, _, EndToken, Token, ArgStr, Constraint, Delim),
        Token = vLoopToken,
        Arg = tryToTerm(string::concat(string::toLowerCase(ArgStr), "_")).

predicates
    hasIf:(string Line, boolean If, string ElseIf [out], string ElseToken [out], string EndToken [out], loop_arg Arg[out], string Constraint[out]) determ.
    % If = flalse = endif
clauses
    hasIf(Line, true, ElseIf, ElseLine, EndToken, Arg, Constraint) :-
        hasToken(Line, ElseIF, ElseLine, EndToken, Token, ArgStr, Constraint, _),
        Token = vIfToken,
        Arg = tryToTerm(string::concat(string::toLowerCase(ArgStr), "_")).
    hasIf(Line, false, ElseIf, ElseLine, EndToken, Arg, Constraint) :-
        hasToken(Line, ElseIf, ElseLine, EndToken, Token, ArgStr, Constraint, _),
        Token = vElseIfToken,
        Arg = tryToTerm(string::concat(string::toLowerCase(ArgStr), "_")).

facts
    prefixToken:(string PrefixToken, string Token, string ELSEIFToken, string ELSEToken, string EndToken).  %(LOOP:OBJECT:, )
clauses
    prefixToken(vLoopPrefix, vLoopToken, "", "", vEndLoopLine). % "(LOOP:","LOOP",  "(ENDLOOP)"
    prefixToken(vIfPrefix, vIfToken, vElseIfToken, vElseLine, vEndIFLine). % "(IF:","IF",  "(ELSE)" "(ENDIF)" (IF:OBJECT:<constraint>)
    prefixToken(vElseIfPrefix, vElseIfToken, vElseIfToken, vElseLine, vEndIFLine). % "IF:","IF",  "(ELSE)" "(ENDIF)" (IF:OBJECT:<constraint>)

predicates
    hasToken:(string Line, string ELSEIfToken [out], string ELSEToken [out], string EndToken [out], string Token [out], string Arg [out], string Constraint[out], string Delim[out]) determ.
clauses
    hasToken(Line, ElseifToken, ElseToken,  EndToken, Token, Arg, Constraint, Delim) :-
        prefixToken(PrefixToken, Token, ElseifToken, ElseToken, EndToken),
        PrefixToken = vLoopPrefix,
        string::hasPrefix(string::trimFront(Line), PrefixToken, RestLine),
        !,
        [Arg, Constraint, DelimLine| _] == string::split_delimiter(RestLine, ":"),
        [Delim| _] == string::split_delimiter(DelimLine, ")").
    hasToken(Line, ElseifToken, ElseToken,  EndToken, Token, Arg, Constraint, "") :-
        prefixToken(PrefixToken, Token, ElseifToken, ElseToken, EndToken),
        PrefixToken = vIfPrefix,
        string::hasPrefix(string::trimFront(Line), PrefixToken, RestLine),
        !,
        [Arg, RestLineX|_] == string::split_delimiter(RestLine, ":"),
        [Constraint| _] == string::split_delimiter(RestLineX, ")").
    hasToken(Line, ElseifToken, ElseToken,  EndToken, Token, Arg, Constraint, "") :-
        prefixToken(PrefixToken, Token, ElseifToken, ElseToken, EndToken),
        PrefixToken = vElseIfPrefix,
        string::hasPrefix(string::trimFront(Line), PrefixToken, RestLine),
        !,
        [Arg, RestLineX|_] == string::split_delimiter(RestLine, ":"),
        [Constraint| _] == string::split_delimiter(RestLineX, ")").
class facts
facts
    tmp : outputStream_string := outputStream_string::new().
    tmp2 : outputStream_string := outputStream_string::new().
clauses
    generate() :-
        SrcFileStr = file::readString(src, _),
        Lines = [tuple(Line, LineNumber0+1) || list::memberIndex_nd(Line, LineNumber0, string::split_delimiter(SrcFileStr, "\n"))],
        try
            FileDom = parseLines(Lines)
        catch Tr2 do
            F2 = outputStream_file::create("generate_fejl.txt"),
            F2:write(tmp2:getString()),
            F2:close(),
            exception::continue_unknown(Tr2, "Src:", src, "\nDest:", dest,"\n", tuple(sys, db, grp, obj, field, reference, enum, enumfield))
        end try,
        out := outputStream_string::new(),
        try
            generate(FIleDom)
        catch Tr do
            file::writeString("error.txt", string::write("Src:", src, "\nDest:", dest,"\n")),
            if isErroneous(sys) then
                Sys = "isErroneous"
            else
                Sys = sys:name
            end if,
            exception::continue_unknown(Tr, "Src:", src, "\nDest:", dest,"\n", tuple(Sys, db, grp, obj, field, reference, enum, enumfield))
        end try,
        fileGenerator::updateFile(out:getString(), dest, string::length(SrcFileStr)).


clauses
    generate(line(Line)) :-
        generateLine(Line).
    generate(linelist(LineList)) :-
         foreach Line = list::getMember_nd(LineList) do
            try
                generate(Line)
            catch Tr do
                exception::continue_unknown(Tr, Line)
            end try
        end foreach.
    generate(loop(Arg, Constraint, Delim, FileDom, LineNo)) :-
        generateLoop(Arg, LineNo, Constraint, Delim, FileDom).
    generate(ifelse(Arg, LineNoIf, Constraint,  FDIf, FDElse)) :-
        generateIfElse(Arg, LineNoIf, Constraint,  FDIf, FDElse).

predicates
    generateIfElse:(loop_arg, integer LineNoIf, string Constraint, fileDom If, filedom Else).

predicates
    generateLoop:(loop_arg, integer LineNo, string Constraint, string Delim, fileDom).

clauses
    generateIfElse(group_, LineNo, _,_,_) :-
        grp = none,
        exception::raise_error("Error at ", LineNo, "  cant make if - group not set").
    generateIfElse(OT, LineNo, _,_,_) :-
        list::isMember(OT, [object_,  virtualobject_, table_,localtable_]),
        obj = none,
        exception::raise_error( "Error at ", LineNo, "  cant make if - object/table/virtualobject/localtable nor set").
    generateIfElse(field_, LineNo, _,_,_) :-
        field = none,
        exception::raise_error("Error at ", LineNo, "  cant make if - field nor set").
    generateIfElse(property_, LineNo, _,_,_) :-
        pp = none,
        exception::raise_error("Error at ", LineNo, "  cant make if - property nor set").
    generateIfElse(allField_, LineNo, _,_,_) :-
        field = none,
        exception::raise_error("Error at ", LineNo, "  cant make if - field nor set").
    generateIfElse(virtualfield_, LineNo, _,_,_) :-
        field = none,
        exception::raise_error("Error at ", LineNo, "  cant make if - field nor set").
    generateIfElse(slice_, LineNo, _,_,_) :-
        field = none,
        exception::raise_error("Error at ", LineNo, "  cant make if - slice nor set").
    generateIfElse(reference_, LineNo, _,_,_) :-
        reference = none,
        exception::raise_error( "Error at ", LineNo, "  cant make if - reference nor set").
    generateIfElse(enum_, LineNo, _,_,_) :-
        enum = none,
        exception::raise_error( "Error at ", LineNo, "  cant make if - enum nor set").
    generateIfElse(enumelement_, LineNo, _,_,_) :-
        enumfield = none,
        exception::raise_error("Error at ", LineNo, "  cant make if - enumelement nor set").
    generateIfElse(index_, LineNo, _,_,_) :-
        index = none,
        exception::raise_error("Error at ", LineNo, "  cant make if - index nor set").
    generateIfElse(pkindex_, LineNo, _,_,_) :-
        index = none,
        exception::raise_error("Error at ", LineNo, "  cant make if - (pk)index nor set").
    generateIfElse(indexfield_, LineNo, _,_,_) :-
        indexfield = none,
        exception::raise_error("Error at ", LineNo, "  cant make if - indexfield nor set").

    generateIfElse(Arg,LineNo, Constraint, If, Else) :-
        if Arg = group_ and grp = some(Grp) then
            if evalConstraint_dt(Constraint, Grp:extentedProperties) then
                generate(If)
            else
                generate(Else)
            end if
        elseif list::isMember(Arg, [object_, virtualobject_, table_,localtable_]) and obj = some(Field) then
            if evalConstraint_dt(Constraint, Field:extentedProperties) then
                generate(If)
            else
                generate(Else)
            end if
        elseif Arg = slice_ and reference = some(Slice) then
            if evalConstraint_dt(Constraint, Slice:extentedProperties) then
                generate(If)
            else
                generate(Else)
            end if
        elseif Arg = reference_ and reference = some(Reference) then
            if evalConstraint_dt(Constraint, Reference:extentedProperties) then
                generate(If)
            else
                generate(Else)
            end if
        elseif Arg = field_ and field = some(Field) then
            if evalConstraint_dt(Constraint, Field:extentedProperties) then
                generate(If)
            else
                generate(Else)
            end if
        elseif Arg = property_ and pp = some(PP) then
            if evalConstraint_dt(Constraint, PP:extentedProperties) then
                generate(If)
            else
                generate(Else)
            end if
        elseif Arg = virtualfield_ and field = some(Field) then
            if evalConstraint_dt(Constraint, Field:extentedProperties) then
                generate(If)
            else
                generate(Else)
            end if
        elseif Arg = allField_ and field = some(Field) then
            if evalConstraint_dt(Constraint, Field:extentedProperties) then
                generate(If)
            else
                generate(Else)
            end if
        else
            exception::raise_error("Error at ", LineNo, "  if else endif not implemented for ", Arg)
        end if.


facts
    delim : string :="".
clauses
    generateLoop(group_, LineNo, _,_,_) :-
        grp = some(ObjGrp),
        exception::raise_error("Error at ", LineNo, "  cant make group loop group already set - ", ObjGrp:name).
    generateLoop(ObjectOrTable, LineNo, _,_,_) :-
        list::isMember(ObjectOrTable, [group_, table_]),
        obj = some(ObjObj),
        exception::raise_error("Error at ", LineNo, "  cant make group loop object/table already set - ", ObjObj:name).
    generateLoop(field_, LineNo, _,_,_) :-
         field = some(FieldObj),
        exception::raise_error("Error at ", LineNo, "  cant make field loop field already set - ", FieldObj:name).
    generateLoop(property_, LineNo, _,_,_) :-
         pp = some(PP),
        exception::raise_error("Error at ", LineNo, "  cant make property loop field already set - ", PP:name).
    generateLoop(pkindex_, LineNo, _,_,_) :-
         field = some(FieldObj),
        exception::raise_error("Error at ", LineNo, "  cant make index loop field already set - ", FieldObj:name).
    generateLoop(allField_, LineNo, _,_,_) :-
         field = some(FieldObj),
        exception::raise_error("Error at ", LineNo, "  cant make field loop field already set - ", FieldObj:name).
    generateLoop(virtualfield_, LineNo, _,_,_) :-
         field = some(FieldObj),
        exception::raise_error("Error at ", LineNo, "  cant make field loop field already set - ", FieldObj:name).
    generateLoop(slice_, LineNo, _,_,_) :-
         field = some(FieldObj),
        exception::raise_error("Error at ", LineNo, "  cant make slice loop field already set - ", FieldObj:name).
    generateLoop(reference_, LineNo, _,_,_) :-
         reference = some(ReferenceObj),
        exception::raise_error("Error at ", LineNo, "  cant make group loop field already set - ", ReferenceObj:name).
%    generateLoop(field_, LineNo, _,_,_) :-
%         reference = some(Reference),
%        exception::raise_error("Error at ", LineNo, "  cant make group loop field already set - ", FieldObj:reference).

    generateLoop(group_, _, Constraint, Delim, FileDom) :-
        !,
        delim:="",
        GrpList = [ GrpObjX ||
                    parse::group_nd(GrpNameX, GrpCommentX, PropertiesX),
                    GrpObjX = groupToken::new(GrpNameX, GrpCommentX, PropertiesX),
                    evalConstraint_dt(Constraint, GrpObjX:extentedProperties)
                ],
        foreach GrpObj = list::getMember_nd(GrpList) do
            out:write(delim),
            delim := Delim,
            Generator = generator::new(This),
            Generator:grp := some(GrpObj),
            Generator:generate(FileDom)
        end foreach.
    generateLoop(ObjectOrTable, _, Constraint, Delim, FileDom) :-
        list::isMember(ObjectOrTable, [object_, table_]),
        !,
        delim:="",
        if grp = some(GrpObj) then
            FindGroupName = GrpObj:name
        else
            FindGroupName = ""
        end if,
        ObjectList =
                [ObjectObjX ||
                    parse::table_nd(TableNameX, ResponsibleX,ObjectNameX, GroupNameX,  ReferencesX, TablePropertiesX, ValidityX, SliceFieldList, PPLX, FielddefListX, VirtualFielddefListX),
                    list::isMember(FindGroupName, ["", GroupNameX]),
                    ObjectObjX = objectToken::new(ObjectNameX, ResponsibleX, TableNameX, ReferencesX, TablePropertiesX, ValidityX, SliceFieldList, PPLX, FielddefListX, VirtualFielddefListX),
                    if ObjectOrTable = object_ and  ObjectNameX = "" then
                        fail
                    end if,
                    evalConstraint_dt(Constraint, ObjectObjX:extentedProperties)
                ],
        foreach ObjectObj = list::getMember_nd(ObjectList) do
            out:write(delim),
            delim := Delim,
            Generator = generator::new(This),
            Generator:obj := some(ObjectObj),
            Generator:generate(FileDom)
        end foreach.
    generateLoop(virtualobject_, _, Constraint, Delim, FileDom) :-
        !,
        delim:="",
        if grp = some(GrpObj) then
            FindGroupName = GrpObj:name
        else
            FindGroupName = ""
        end if,
        ObjectList =
                [ObjectObjX ||
                    parse::object_nd(ObjectNameX,  ResponsibleX,GroupNameX,  ReferenceList, ObjectPropertiesX,ValidityX, PPLX, FielddefListX, VirtualFielddefListX),
                    list::isMember(FindGroupName, ["", GroupNameX]),
                    ObjectObjX = objectToken::newVirtualObject(ObjectNameX,  ResponsibleX, ReferenceList, ObjectPropertiesX, ValidityX, PPLX, FielddefListX, VirtualFielddefListX),
                    evalConstraint_dt(Constraint, ObjectObjX:extentedProperties)
                ],
        foreach ObjectObj = list::getMember_nd(ObjectList) do
            out:write(delim),
            delim := Delim,
            Generator = generator::new(This),
            Generator:obj := some(ObjectObj),
            Generator:generate(FileDom)
        end foreach.
    generateLoop(reference_, LineNo, Constraint, Delim, FileDom) :-
        !,
        delim := "",
        if obj = some(ObjObj) then
            ReferenceObjList = [ReferenceObjX ||
                    Reference = list::getMember_nd(ObjObj:references), (Reference = dbtools::foreignkeylist(_,_,_,_,_) or Reference = dbtools::foreignkeylisttime(_,_,_, _,_,_, _,_)),
                    ReferenceObjX = referenceToken::new(ObjObj:name, ObjObj:tableName, Reference),
                    evalConstraint_dt(Constraint, ReferenceObjX:referenceProperties)
                ],
            foreach ReferenceObj = list::getMember_nd(ReferenceObjList) do
                out:write(delim),
                delim := Delim,
                Generator = generator::new(This),
                Generator:reference := some(ReferenceObj),
                Generator:generate(FileDom)
            end foreach
        else
            exception::raise_error("Error at ", LineNo, " object not set for reference loop")
        end if.
    generateLoop(referenceelement_, LineNo, Constraint, Delim, FileDom) :-
        !,
        delim := "",
        if reference = some(RefObj) then
            RefPairList = [RefPairObjX ||
                    RefPair = list::getMember_nd(RefObj:fields),
                    RefPairObjX = referenceFieldPairToken::new(RefPair),
                    evalConstraint_dt(Constraint, RefPairObjX:rpProperties)
                ],
            foreach RefPairObj = list::getMember_nd(RefPairList) do
                out:write(delim),
                delim := Delim,
                Generator = generator::new(This),
                Generator:referenceFieldPair := some(RefPairObj),
                Generator:generate(FileDom)
            end foreach
        else
            exception::raise_error("Error at ", LineNo, " object not set for reference loop")
        end if.
   generateLoop(allField_, LineNo, Constraint, Delim, FileDom) :-
        !,
        delim := "",
        if db = some(DbObj) then
            OptFormat = some(DbObj:databaseFormat)
        else
            OptFormat = none
        end if,
        if obj = some(ObjObj) then
            FieldObjList = [FieldObjX || list::memberIndex_nd(FieldDefX, IndexX,  list::append(ObjObj:fdl, ObjObj:virtualFdl)),
                    FieldObjX = fieldToken::new(OptFormat, ObjObj:tablename, ObjObj:name, FieldDefX),
                    FieldObjX:addVarSet([tuple(vINDEX, toString(IndexX+1)), tuple(vINDEX0, toString(IndexX))]),
                    evalConstraint_dt(Constraint, FieldObjX:extentedProperties)
                ],
            foreach FieldObj = list::getMember_nd(FieldObjList) do
                out:write(delim),
                delim := Delim,
                Generator = generator::new(This),
                Generator:field := some(FieldObj),
                Generator:generate(FileDom)
            end foreach
        else
            exception::raise_error("Error at ", LineNo, " object not set for field loop")
        end if.
   generateLoop(virtualfield_, LineNo, Constraint, Delim, FileDom) :-
        !,
        delim := "",
        if db = some(DbObj) then
            OptFormat = some(DbObj:databaseFormat)
        else
            OptFormat = none
        end if,
        if obj = some(ObjObj) then
            FieldObjList = [FieldObjX || list::memberIndex_nd(FieldDefX, IndexX,  ObjObj:virtualFdl),
                    FieldObjX = fieldToken::new(OptFormat, ObjObj:tablename, ObjObj:name, FieldDefX),
                    FieldObjX:addVarSet([tuple(vINDEX, toString(IndexX+1)), tuple(vINDEX0, toString(IndexX))]),
                    evalConstraint_dt(Constraint, FieldObjX:extentedProperties)
                ],
            foreach FieldObj = list::getMember_nd(FieldObjList) do
                out:write(delim),
                delim := Delim,
                Generator = generator::new(This),
                Generator:field := some(FieldObj),
                Generator:generate(FileDom)
            end foreach
        else
            exception::raise_error("Error at ", LineNo, " object not set for field loop")
        end if.
   generateLoop(field_, LineNo, Constraint, Delim, FileDom) :-
        !,
        delim := "",
        if db = some(DbObj) then
            OptFormat = some(DbObj:databaseFormat)
        else
            OptFormat = none
        end if,
        if obj = some(ObjObj) then
            FieldObjList = [FieldObjX || list::memberIndex_nd(FieldDefX, IndexX,  ObjObj:fdl),
                    FieldObjX = fieldToken::new(OptFormat, ObjObj:tablename, ObjObj:name, FieldDefX),
                    FieldObjX:addVarSet([tuple(vINDEX, toString(IndexX+1)), tuple(vINDEX0, toString(IndexX))]),
                    evalConstraint_dt(Constraint, FieldObjX:extentedProperties)
                ],
            foreach FieldObj = list::getMember_nd(FieldObjList) do
                out:write(delim),
                delim := Delim,
                Generator = generator::new(This),
                Generator:field := some(FieldObj),
                Generator:generate(FileDom)
            end foreach
        else
            exception::raise_error("Error at ", LineNo, " object not set for field loop")
        end if.
   generateLoop(property_, LineNo, Constraint, Delim, FileDom) :-
        !,
        delim := "",
        if obj = some(ObjObj) then
            foreach parse::pp(Name, Type, TableList, Comment, FieldPropertyList) in ObjObj:ppl and PPObj = ppToken::new(Name, Type, TableList, Comment, FieldPropertyList) and evalConstraint_dt(Constraint, PPObj:extentedProperties) do
                out:write(delim),
                delim := Delim,
                Generator = generator::new(This),
                Generator:pp := some(PPObj),
                Generator:generate(FileDom)
            end foreach
        else
            exception::raise_error("Error at ", LineNo, " object not set for property loop")
        end if.
   generateLoop(slice_, LineNo, Constraint, Delim, FileDom) :-
        !,
        delim := "",
        if obj = some(ObjObj) then
            SliceObjList = [SliceObjX || list::memberIndex_nd(SliceList , Index, ObjObj:realSliceList),
                    SliceObjX = sliceToken::new(ObjObj:tableName, Index, SliceList),
                    evalConstraint_dt(Constraint,  SliceObjX:extentedProperties)
                ],
            foreach SliceObj in SliceObjList do
                out:write(delim),
                delim := Delim,
                Generator = generator::new(This),
                Generator:slice := some(SliceObj),
                Generator:generate(FileDom)
            end foreach
        else
            exception::raise_error("Error at ", LineNo, " object not set for slice loop")
        end if.
    generateLoop(slicefield_, LineNo, _Constraint, Delim, FileDom) :-
        !,
        if db = some(DbObj) then
            OptFormat = some(DbObj:databaseFormat)
        else
            OptFormat = none
        end if,
        delim := "",
        if slice = some(SliceObj) then
            foreach SliceField  in SliceObj:fields do
                if parse::table_nd(SliceObj:table, _,ObjName,_,_,_,_,_, _, FDL,_), FD in FDL, dbtools::getFieldName(FD) = SliceField then
                    out:write(delim),
                    delim := Delim,
                    FieldObj = fieldToken::new(OptFormat, SliceObj:table, ObjName, FD),
                    Generator = generator::new(This),
                    Generator:field := some(FieldObj),
                    Generator:generate(FileDom)
                else
                    exception::raise_error("Error at ", LineNo, " slicefield not in table loop")
                end if
            end foreach
        else
            exception::raise_error("Error at ", LineNo, " slice not set for slicefield loop")
        end if.
   generateLoop(pkindex_, LineNo, Constraint, Delim, FileDom) :-
        !,
        delim := "",
        if db = some(DbObj) then
            OptFormat = some(DbObj:databaseFormat)
        else
            OptFormat = none
        end if,
        if obj = some(ObjObj) and  parse::index_nd(ObjObj:tablename, _, IsPrimary, IndexFieldNameList), IsPrimary = true, ! then
            FieldObjList = [FieldObjX || IndexFieldName = list::getMember_nd(IndexFieldNameList),
                    FieldDefX = list::getMember_nd(ObjObj:fdl),
                        dbtools::getFieldname(FieldDefX) = IndexFieldName,
                        FieldObjX = fieldToken::new(OptFormat, ObjObj:tablename, ObjObj:name, FieldDefX),
                        evalConstraint_dt(Constraint, FieldObjX:extentedProperties)
                ],
            foreach FieldObj = list::getMember_nd(FieldObjList) do
                out:write(delim),
                delim := Delim,
                Generator = generator::new(This),
                Generator:field := some(FieldObj),
                Generator:generate(FileDom)
            end foreach
        else
                if grp = some(EG)  then EGName =EG:name  else EGName = "unknown group" end if,
            if obj = some(EO) then EOName = toString(tuple(EO:name, EO:tablename)) else EOName = "unknown object" end if,
            exception::raise_error("Error at ", LineNo, " object not set for pkindex loop", tuple(Constraint, Delim), tuple(EGNAme, EONAme))
        end if.
    generateLoop(Arg, LineNo, _,_,_) :-
            exception::raise_error("Error at ", LineNo, " missing implentation for ", Arg).

predicates
    generateLine:(line). % substitute and write Line

facts
    tmpLine : string := "".
    skipNextLine : boolean := false.

clauses
    generateLine(tuple(Line,_)) :-
        tmpLine := string::replaceAll(Line, "(FOLDERNAME)", destfolder),
        tmpLine := sys:replace(tmpLine),
        if db = some(Db) then
            tmpLine := Db:replace(tmpLine)
        end if,
        if grp = some(Grp) then
            tmpLine := Grp :replace(tmpLine)
        end if,
        if obj = some(Obj) then
            tmpLine := Obj:replace(tmpLine)
        end if,
        if reference = some(Reference) then
            tmpLine := Reference:replace(tmpLine)
        end if,
        if referenceFieldPair = some(ReferenceFieldPair) then
            tmpLine := ReferenceFieldPair:replace(tmpLine)
        end if,
        if field = some(Field) then
            tmpLine := Field:replace(tmpLine)
        end if,
        if pp = some(PP) then
            tmpLine := PP:replace(tmpLine)
        end if,
        if slice = some(Slice) then
            tmpLine := Slice:replace(tmpLine)
        end if,
        if enum = some(Enum) then
            tmpLine := Enum:replace(tmpLine)
        end if,
        if enumfield = some(Enumfield) then
            tmpLine := Enumfield:replace(tmpLine)
        end if,
        if index = some(Index) then
            tmpLine := Index:replace(tmpLine)
        end if,
        if indexfield = some(Indexfield) then
            tmpLine := Indexfield:replace(tmpLine)
        end if,
        if  string::hasPrefix(string::trimFront(tmpLine), vSKIPLINE, _) and string::rear(tmpLine, 2) = @"\c" then
            skipNextLine := true
            % skip line
        elseif skipNextLine = true then
            if not(string::rear(tmpLine, 2) = @"\c") then
                skipNextLine :=  false
            end if
        else
            if  string::rear(tmpLine, 2) = @"\c" then
                string::front(tmpLine, string::length(tmpLine)-2, Front, _),
                out:write(string::replaceAll(Front, replaceTag, ""))
            else
                out:write(string::trimRear(string::replaceAll(tmpLine, replaceTag, "")),"\n")
            end if
        end if,
    succeed.

end implement generator
