% Copyright PDC

namespace wwPlatform

implement callPredefined

/*
    , json, aql, entityModel, entity, attribute, pfc\log\

clauses
    getResults(_OdbcConnection, EntityModel, EntityName, AttributeReferenceList, Filter, Params, GroupSpecs, Limit, Distinct, _TimeOut) =
            tuple(Result, TypeList) :-
        Entity = EntityModel:getEntity(EntityName),
        Attributes = Entity:attributes,
        CallBack = Entity:predefinedEntityCallBack,
        tuple(AllAttribNames, ReferredAttribNames, TypeList) = getReferredAttribs(EntityName, AttributeReferenceList, Attributes),
        Indexes =
            [ Index ||
                Attrib in ReferredAttribNames,
                if Index = list::tryGetIndex(Attrib, AllAttribNames) then
                    succeed
                else
                    serviceException::userError("Error in referring attributes for: ", EntityName)
                end if
            ],
        IntVar = varM_integer::new(),
        Result1 =
            [ a(L) ||
                StackMark = programControl::getBackTrack(),
                LL = CallBack(),
                filter(LL, Filter, Params, AllAttribNames),
                IntVar:inc(),
                if Limit >< 0 and IntVar:value >= Limit then
                    programControl::cutBackTrack(StackMark)
                end if,
                L = selectCols(EntityName, Indexes, LL)
            ],
        Result2 = groupAndAggregate(Result1, AttributeReferenceList, GroupSpecs),
        Result = if Distinct = true then list::removeDuplicates(Result2) else Result2 end if.

class predicates
    getReferredAttribs : (string EntityName, attributeReferenceParsed* AttributeReferenceList, attributeMap Attributes)
        -> tuple{string* AllAttribNames, string* ReferredAttribs, attributetype* TypeList}.
clauses
    getReferredAttribs(EntityName, AttributeReferenceList, Attributes) = tuple(AllAttribNames, ReferredAttribs, TypeList) :-
        ReferredAttribs = [ Attrib || attrRef([EntityName, Attrib], _) in AttributeReferenceList ],
        TypeList =
            [ Type ||
                AttribName in ReferredAttribs,
                if Attribute = Attributes:tryGet(AttribName) then
                    Type = Attribute:type
                else
                    serviceException::userError("Error in referring attributes for: ", EntityName)
                end if
            ],
        AllAttribNames = [ AttributeName || tuple(AttributeName, _) in Attributes ].

class predicates
    selectCols : (string EntityName, integer* Indexes, jsonValue* ListOfValues) -> jsonValue* ReturnedListOfValues.
clauses
    selectCols(EntityName, Indexes, ListOfValues) = ReturnedListOfValues :-
        ReturnedListOfValues =
            [ Value ||
                Index in Indexes,
                if Value = list::tryGetNth(Index, ListOfValues) then
                    succeed
                else
                    serviceException::userError("Error in referring attributes for: ", EntityName)
                end if
            ].

class predicates
    groupAndAggregate : (jsonValue* List, attributeReferenceParsed* AttributeReferences, groupSpecParsed* GroupSpecs)
        -> jsonValue* GroupedAndAggregated.
clauses
    groupAndAggregate(List, _AttributeReferences, []) = List :-
        !.

    groupAndAggregate(_List, _AttributeReferences, _GroupSpecs) = [].

class predicates
    filter : (jsonValue* List, filter FilterList, aql::value* Params, string* AllAttribNames) determ.
clauses
    filter(List, FilterList, Params, AllAttribNames) :-
        list::all(FilterList, { (FilterElem) :- filterElem(List, FilterElem, Params, AllAttribNames) }).

class predicates
    filterElem : (jsonValue* List, filter Filter, aql::value* Params, string* AllAttribNames) determ.
clauses
    filterElem(List, relation([_Entity, Attrib], getLinkedValue, Relation, Index), Params, AllAttribNames) :-
        !,
        JsonValue = getAttributeFromList(List, Attrib, AllAttribNames),
        JsonParam = getParam(Params, Index),
        if json::r(Real) = JsonValue then
            json::r(CompReal) = JsonParam,
            op(Relation, Real, CompReal)
        elseif json::s(String) = JsonValue then
            json::s(CompString) = JsonParam,
            stringOp(Relation, String, CompString)
        elseif json::t = JsonValue or json::f = JsonValue then
            booleanOp(Relation, JsonValue, JsonParam)
        end if.

    filterElem(_List, period(_From, _To), _Params, _AllAttribNames) :-
        !,
        serviceException::internalError("Not implemented yet").

    filterElem(List, like([_Entity, Attrib], getLinkedValue, Index, NOT), Params, AllAttribNames) :-
        !,
        json::s(Value) = getAttributeFromList(List, Attrib, AllAttribNames),
        json::s(PatternSqlLike) = getParam(Params, Index),
        PatternRegex = string::replaceAll(PatternSqlLike, "%", ".*"),
        if NOT = true then
            not(regEx::search(PatternRegex, Value, _FoundPos, _FoundLen))
        else
            regEx::search(PatternRegex, Value, _FoundPos, _FoundLen)
        end if,
        succeed.

    filterElem(List, in_([_Entity, Attrib], getLinkedValue, Indices, NOT), Params, AllAttribNames) :-
        !,
        Value = getAttributeFromList(List, Attrib, AllAttribNames),
        Group =
            [ G ||
                Index in Indices,
                G = getParam(Params, Index)
            ],
        if NOT = true then
            not(Value in Group)
        else
            Value in Group
        end if.

    filterElem(List, or_(Left, Right), Params, AllAttribNames) :-
        !,
        if filter(List, Left, Params, AllAttribNames) then
            succeed
        else
            filter(List, Right, Params, AllAttribNames)
        end if.

    filterElem(List, isnull(AttributeList, getLinkedValue, NOT), _Params, AllAttribNames) :-
        !,
        if NOT = true then
            list::all(AttributeList, { (Attrib) :- json::n <> getAttributeFromList(List, Attrib, AllAttribNames) })
        else
            list::all(AttributeList, { (Attrib) :- json::n = getAttributeFromList(List, Attrib, AllAttribNames) })
        end if.

class predicates
    getAttributeFromList : (jsonValue* List, string Attrib, string* AllAttribNames) -> jsonValue Attribute.
clauses
    getAttributeFromList(List, Attrib, AllAttribNames) = Attribute :-
        if Attribute = list::tryGetNth(list::tryGetIndex(Attrib, AllAttribNames), List) then
            succeed
        else
            serviceException::userErrorf("Could not find the attribute % in %.", Attrib, List)
        end if.

class predicates
    getParam : (tuple{integer, aql::filterValue}* Params, integer Index) -> jsonValue Param.
clauses
    getParam(Params, Index) = Param :-
        if tuple(_ParamNo, AqlParam) = list::exists(Params, { (tuple(ParamNo, _Value)) :- ParamNo = Index }) then
            Param = filterValueToJsonValue(AqlParam)
        else
            serviceException::userErrorf("Could not find parameter with index % in %", Index, Params)
        end if.

class predicates
    filterValueToJsonValue : (aql::filterValue) -> jsonValue.
clauses
    filterValueToJsonValue(aql::s(String)) = json::s(String).

    filterValueToJsonValue(aql::r(Real)) = json::r(Real).

    filterValueToJsonValue(aql::b(true)) = json::t.

    filterValueToJsonValue(aql::b(false)) = json::f.

    filterValueToJsonValue(aql::list(RealList)) = json::a(JSONValueList) :-
        JSONValueList = [ json::r(X) || X in RealList ].

class predicates
    op : (relationOp, real X, real Y) determ.
clauses
    op(lt, X, Y) :-
        X < Y.

    op(le, X, Y) :-
        X <= Y.

    op(eq, X, Y) :-
        X = Y.

    op(ne, X, Y) :-
        X <> Y.

    op(ge, X, Y) :-
        X >= Y.

    op(gt, X, Y) :-
        X > Y.

class predicates
    stringOp : (relationOp, string S, string T) determ.
clauses
    stringOp(lt, S, T) :-
        string::compareString(S, T) = less.

    stringOp(le, S, T) :-
        not(string::compareString(S, T) = greater).

    stringOp(eq, S, T) :-
        S = T.

    stringOp(ne, S, T) :-
        S <> T.

    stringOp(ge, S, T) :-
        not(string::compareString(S, T) = less).

    stringOp(gt, S, T) :-
        string::compareString(S, T) = greater.

class predicates
    booleanOp : (relationOp, jsonValue X, jsonValue Y) determ.
clauses
    booleanOp(eq, json::t, json::t).
    booleanOp(eq, json::f, json::f).
    booleanOp(ne, json::t, json::f).
    booleanOp(ne, json::f, json::t).
*/
clauses
    getResults(OdbcConnection, AqlQuery, ParamValueMap, Callback) = Result :-
        Result = Callback(OdbcConnection, AQLQuery, ParamValueMap),
        !.

end implement callPredefined
