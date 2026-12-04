
% Copyright PDC

namespace wwPlatform

implement genSQL
    open core, entityModel, aql, attribute, dbManagement, aqlTools

facts
    odbcConn : odbcConnection.
    entityModel : entityModel [constant].
    sqlServerType : sqlServerType [constant].
    dbZoneID : integer [constant].
    dbZoneName : string [constant].
    longFieldSize : integer [constant].
    userID : integer [constant].
    addToCache : boolean := true.
    usedParams : setM{integer} := setM_redBlack::new().

%=====================================================================================================
% Important Domains used in GenSQL
%=====================================================================================================
domains
    % We carry some parameters down in the predicates
    exprEnvironment =
        env(
            dataset DataSet,
            string TimeZone,
            integer FirstDayInWeek,
            integer FirstMonthOfFiscalYear,
            functionArgumentsMAP FunctionArgumentsMAP,
            nullHandling NullHandling,
            string EnumerateDatesPeriodType,
            string EnumerateDatesPeriodAttribute,
            paramTypeMap ParamTypeMap,
            paramValueMap ParamValueMap,
            expression Filter,
            groupingExpression* GroupingExpressions,
            boolean IsInsideFilter,
            boolean NoLock,
            string CommonRoot).
    groupingExpression = g(expression, string Alias).

% A DataSet is basically the FROM part; the entities from where cols must be returned.
% We can add Entities to this by Left Join if it will not result in multiple rows for the Aggregations.
domains
    dataSet = mapM{string* EntityRef, dataSetNode}.
    dataSetNode = tuple{string EntityName, string TableAlias}.

% Identify the references in SELECT: T2."name" V_2, T3."name" V_3, Count(*) V_1
domains
    colNameMap = mapM{integer QueryColNo, string ColName}.

constants
    % max number of list elements for WHERE ... IN (<List>)  SQL clause
    maxListLenForOracle = 1000.

%=====================================================================================================
% New - each Query generates a new object, just one thread pr. object
%=====================================================================================================
clauses
    new(ODBCConnection, Model, TZDataSource, SQLServerType, LongFieldSize, UserID) :-
        odbcConn := ODBCConnection,
        entityModel := Model,
        dbZoneId := timeZones::getTimeZoneIdFromIANNAName(TZDataSource),
        dbZoneName := TZDataSource,
        sqlServerType := SQLServerType,
        longFieldSize := LongFieldSize,
        userID := UserID,
        entityModel:prepareForGenSQL().

%=====================================================================================================
% Generate SQL statement for INSERT
%INSERT INTO table_name (column1,column2,column3,...)
%VALUES (value1,value2,value3,...);
%=====================================================================================================
clauses
    genInsertSQLStatement(Entity, NewAttributeNames, NewValueList) = tuple(SQLStatement, NewAttributeNamesNorm, NewValues, NewTypes) :-
        if entityModel:hasIdentityCol(Entity) then
            if tuple(KeyAttribute, _KeySQLCol) = entityModel:tryGetKeyAttribute(Entity) then
                if list::length(NewAttributeNames) = list::length(NewValueList) then
                    LL = list::zip(NewAttributeNames, NewValueList),
                    LL1 =
                        [ tuple(AttrName, AttrValue) ||
                            tuple(AttrName, AttrValue) in LL,
                            AttrName <> KeyAttribute
                        ],
                    list::unzip(LL1, NewAttributeNamesNorm1, NewValueList1)
                else
                    NewAttributeNamesNorm1 = list::remove(NewAttributeNames, KeyAttribute),
                    NewValueList1 = NewValueList
                end if
            else
                NewAttributeNamesNorm1 = NewAttributeNames,
                NewValueList1 = NewValueList
            end if,
            if list::length(NewAttributeNamesNorm1) <> list::length(NewValueList1) then
                serviceException::userError("Values are missing for some attributes. Check configuration.")
            end if,
            L =
                [ tuple(AttrNameNorm, AttrValue) ||
                    tuple(AttrName, AttrValue) in list::zip(NewAttributeNamesNorm1, NewValueList1),
                    Attr = entityModel:tryGetAttribute(Entity, AttrName),
                    if Attr:sqlCol <> "" then
                        AttrNameNorm = AttrName
                    elseif Attr:referEntity <> "" and Attr:multiColJoin = [join(_SrcAttr, _DestAttr)] then
                        AttrNameNorm = AttrName %SrcAttr
                    else
                        fail
                    end if
                ],
            list::unzip(L, NewAttributeNamesNorm, NewValues),
            NewTypes = getAttributeTypesForUpdateAndDeleteSQL(Entity, NewAttributeNamesNorm)
        else
            checkPrimaryKeyPresent(Entity, NewAttributeNames),
            NewAttributeNamesNorm1 = NewAttributeNames,
            NewValues1 =
                if list::length(NewAttributeNamesNorm1) <> list::length(NewValueList) then
                    if tuple(KeyAttr, _) = entityModel:tryGetKeyAttribute(Entity) and
                        tuple(s, _) = entityModel:getAttribType(odbcConn, Entity, KeyAttr)
                    then
                        [json::s("") | NewValueList]
                    else
                        NewValueList
                    end if
                else
                    NewValueList
                    %%%serviceException::userError("Values are missing for some attributes. Check configuration.")
                end if,
            AttrNames = setM_redBlack::new(),
            LL =
                [ tuple(AttrName, AttrValue) ||
                    tuple(AttrName, AttrValue) in list::zip(NewAttributeNamesNorm1, NewValues1),
                    if not(AttrNames:contains(AttrName)) then
                        AttrNames:insert(AttrName)
                    else
                        fail
                    end if
                ],
            list::unzip(LL, NewAttributeNamesNorm, NewValues),
            NewTypes = getAttributeTypesForUpdateAndDeleteSQL(Entity, NewAttributeNamesNorm)
        end if,
        TableName = entityModel:getSQLTableName(Entity),
        ColNameList =
            string::concatWithDelimiter([ quoteIfNeeded(entityModel:getSQLColName(Entity, Attribute)) || Attribute in NewAttributeNamesNorm ], ", "),
        ParameterValueList = string::concatWithDelimiter([ "?" || _ in NewAttributeNamesNorm ], ", "),
        SQLStatement = string::format("INSERT INTO \"%\" (%)\nVALUES (%)", TableName, ColNameList, ParameterValueList).

%=====================================================================================================
% Generate SQL statement for UPDATE of single Row  (Primary Key MUST be present!)
%UPDATE table
%SET
%    column1 = expression1,
%    column2 = expression2,
%    ...
%WHERE
%    column1 = expression1 AND
%    column2 = expression2 AND
%    ...
%=====================================================================================================
clauses
    genUpdateSQLStatement(Entity, OldAttributeNames, OldValueList, NewAttributeNames) = tuple(SQLStatement, OldTypes, NewTypes) :-
        OldTypes = getAttributeTypesForUpdateAndDeleteSQL(Entity, OldAttributeNames),
        NewTypes = getAttributeTypesForUpdateAndDeleteSQL(Entity, NewAttributeNames),
        checkPrimaryKeyPresent(Entity, OldAttributeNames),
        TableName = entityModel:getSQLTableName(Entity),
        ColNameList =
            string::concatWithDelimiter(
                [ string::concat(quoteIfNeeded(entityModel:getSQLColName(Entity, Attribute)), "=(?)") || Attribute in NewAttributeNames ], ", "),
        Filters =
            string::concatWithDelimiter(
                [ Filter ||
                    tuple(Attribute, Value) in list::zip(OldAttributeNames, OldValueList),
                    SQLColName = entityModel:getSQLColName(Entity, Attribute),
                    tuple(Type, _) = entityModel:getAttribType(odbcConn, Entity, Attribute),
                    if Value = json::n then
                        if SQLColName = "" then
                            serviceException::internalError()
                        end if,
                        Filter = string::format("  % IS NULL", quoteIfNeeded(SQLColName))
                    elseif Type = date then
                        %2DO: Finish genUpdateSQLStatement
                        if sqlServerType = oracle then
                            if Value = json::s(Val) then
                                Filter =
                                    string::format("  % = (to_date('%', 'YYYY-MM-DD'))", quoteIfNeeded(SQLColName),
                                        string::replaceAll(Val, "'", "''"))
                            else
                                serviceException::internalError()
                            end if
                        elseif sqlServerType = postgreSql then
                            Filter = string::format("  % = CAST(? AS date)", quoteIfNeeded(SQLColName))
                        else
                            Filter = string::format("  % = convert(date,(?))", quoteIfNeeded(SQLColName))
                        end if
                    elseif Type = r then
                        Filter = string::format("  abs(% - (?)) <= 0.00000001", quoteIfNeeded(SQLColName))
                    elseif Type = s and sqlServertype = ms_sql then
                        Filter = string::format("  convert(nvarchar(max),%) = (convert(nvarchar(max),?))", quoteIfNeeded(SQLColName))
                    else
                        Filter = string::format("  % = (?)", quoteIfNeeded(SQLColName))
                    end if
                ],
                "\n  AND "),
        SQLStatement = string::format("UPDATE % SET % WHERE%", quoteIfNeeded(TableName), ColNameList, Filters).

%=====================================================================================================
% Generate SQL statement for DELETE of single Row  (Primary Key MUST be present!)
% DELETE FROM table
% WHERE
%    column1 = expression1 AND
%    column2 = expression2 AND
%    ...
%=====================================================================================================
clauses
    genDeleteSQLStatement(Entity, IsSysDeletedExists, Attributes, Values) = tuple(SQLStatement, Types) :-
        Types = getAttributeTypesForUpdateAndDeleteSQL(Entity, Attributes),
        checkPrimaryKeyPresent(Entity, Attributes),
        TableName = entityModel:getSQLTableName(Entity),
        Filters =
            string::concatWithDelimiter(
                [ Filter ||
                    tuple(Attribute, Value) in list::zip(Attributes, Values),
                    SQLColName = entityModel:getSQLColName(Entity, Attribute),
                    if tuple(Typ, _) = entityModel:getAttribType(odbcConn, Entity, Attribute) and Typ = date then
                        if sqlServerType = oracle then
                            if Value = json::s(Val) then
                                Filter = string::format("  % = (to_date('%', 'YYYY-MM-DD'))", SQLColName, string::replaceAll(Val, "'", "''"))
                            else
                                serviceException::internalError()
                            end if
                        elseif sqlServerType = postgreSql then
                            Filter = string::format("  % = CAST(? AS date)", quoteIfNeeded(SQLColName))
                        else
                            Filter = string::format("  % = convert(date,(?))", quoteIfNeeded(SQLColName))
                        end if
                    else
                        Filter = string::format("  % = (?)", quoteIfNeeded(SQLColName))
                    end if
                ],
                " AND\n"),
        SQLStatement =
            % REVISIT: for wwTables we should delete! Do not use Delete in Data Edit for wwTables now.
            if IsSysDeletedExists = true then
                string::format("UPDATE % SET SysDeleted=1 WHERE %", quoteIfNeeded(TableName), Filters)
            else
                string::format("DELETE FROM % WHERE %", quoteIfNeeded(TableName), Filters)
            end if.

predicates
    getAttributeTypesForUpdateAndDeleteSQL : (string Entity, string* Attributes) -> attributetype* AttributeTypes.
clauses
    getAttributeTypesForUpdateAndDeleteSQL(Entity, Attributes) =
        [ Type ||
            Attribute in Attributes,
            tuple(Type, _) = entityModel:getAttribType(odbcConn, Entity, Attribute)
        ].

class predicates
    quoteIfNeeded : (string ColName) -> string QuotedColName.
clauses
    quoteIfNeeded(ColName) = string::concat("\"", string::replaceAll(ColName, "\"", "\"\""), "\"").

predicates
    checkPrimaryKeyPresent : (string Entity, string* Attributes).
clauses
    checkPrimaryKeyPresent(Entity, Attributes) :-
        (tuple(KeyAttribute, _) = entityModel:tryGetKeyAttribute(Entity)
            orelse serviceException::frontendError("KeyAttribute must be exist for Entities in Update operations")),
        if not(KeyAttribute in Attributes) then
            serviceException::frontendError("KeyAttribute must be present in Attributes for Update operations")
        end if.

%=====================================================================================================
% getEditValueSet2
%=====================================================================================================
clauses
    genReadForEditSQLStatement2(aql::aqlQuery(ColSpecsInput, QueryRootEntity, FilterInput, Limit, Distinct, NULLHandling, ContinousScroll, TZ,
                FirstDayInWeek, FirstMonthOfFiscalYear, ParamTypeList, DoSpecialMainGroupHandling, NoLock, ReturnKeyValuePairForEditing),
            ParamValueMap, ParamTypeMap, ParameterizedSQL) =
            tuple(SQLStatement, ResultTypes, ResultSizes, ConvertToKeyValuePair, IsLongFieldList, addToCache, UsedParams) :-
%2DO:        checkPrimaryKeyPresent(Entity, Attributes),
        List =
            [ tuple(NewExpr, IsKey, Sort) ||
                col(_, Expr, _, SortInput) in ColSpecsInput,
                (NewExpr = Expr and IsKey = false and Sort = SortInput
                    or Expr = aql::attrRef([Entity, Attribute], _) and entityModel:isEntityRef(Entity, Attribute) and
                    NewExpr = aql::attrRef([Entity, Attribute], getKey) and IsKey = true and Sort = aql::none)
            ],
        ColSpecList =
            [ col(N, AttrRef, aql::none, Sort) ||
                ColSpecCounter = varM_integer::new(1),
                tuple(AttrRef, _, Sort) in List,
                N = ColSpecCounter:value,
                ColSpecCounter:inc()
            ],
        ConvertToKeyValuePair = [ IsKey || tuple(_, IsKey, _) in List ],
        tuple(SQLStatement, ResultTypes, ResultSizes, IsLongFieldList, _, UsedParams) =
            genReadSQLStatement(
                aql::aqlQuery(ColSpecList, QueryRootEntity, FilterInput, Limit, Distinct, NULLHandling, ContinousScroll, TZ, FirstDayInWeek,
                    FirstMonthOfFiscalYear, ParamTypeList, DoSpecialMainGroupHandling, NoLock, ReturnKeyValuePairForEditing),
                ParamValueMap, ParamTypeMap, ParameterizedSQL).

%=====================================================================================================
% getReferredEntityList
%=====================================================================================================
clauses
    getReferredEntityList(ColSpecsInput) = EntityList :-
        CommonRoot = findCommonRootEntityFromColspecs(ColSpecsInput),
        %
        ColSpecs = if CommonRoot = "" then ColSpecsInput else expandAttributeReferences(CommonRoot, ColSpecsInput) end if,
        DataSet = createDataSetFromColSpecs(CommonRoot, ColSpecs),
        EntityList = [ Entity || tuple(_, tuple(Entity, _)) in DataSet ].

%=====================================================================================================
% extractSystemVersionedFilter
%=====================================================================================================
clauses
    extractSystemVersionedFilter(ColSpecs) = Filter :-
        FilterList =
            [ F ||
                if col(_, asof(E1, E2), _, _) in ColSpecs then
                    F = asof(E1, E2)
                elseif col(_, all(E), _, _) in ColSpecs then
                    F = all(E)
                elseif col(_, containedin(E1, E2, E3), _, _) in ColSpecs then
                    F = containedin(E1, E2, E3)
                else
                    fail
                end if
            ],
        if FilterList = [] then
            Filter = aql::null
        elseif FilterList = [F] then
            Filter = F
        else
            serviceexception::userError("Several 'as of' and/or 'all' specified")
        end if.

%=====================================================================================================
% Main predicate for SQL generation from AQL
%=====================================================================================================
clauses
    genReadSQLStatement(aql::aqlQuery(ColSpecsInput, QueryRootEntity, FilterInput, Limit, Distinct, NULLHandling, ContinousScroll, TZ,
                FirstDayInWeek, FirstMonthOfFiscalYear, _ParamTypeList, DoSpecialMainGroupHandling, NoLock, _ReturnKeyValuePairForEditing),
            ParamValueMap, ParamTypeMap, ParameterizedSQL) = tuple(SQLStatement, ResultTypes, ResultSizes, IsLongFieldList, addToCache, usedParams) :-
        %
        % Validate Grouping and agregation in input
        if aql::col(_, _, aql::group, _) in ColSpecsInput then
            if aql::col(_, SomeOtherExpression, aql::none, _) in ColSpecsInput and attrref(_, _) = SomeOtherExpression then
                serviceException::userError("If Group is used for an attribute, then you MUST specify  aggregation for ALL other attributes")
            end if
        end if,
        %
        % 2DO: ADD Error checkings
        %   - Aggregations cannot contain Aggregation
        %   - Groupings cannot contain Aggregations
        %
        %Convert all agregations to agregation functions
        ColSpecsInput1 =
            [ col(ColNo, NewExpression, NewAggregation, Sort) ||
                col(ColNo, Expression, Aggregation, Sort) in ColSpecsInput,
                if Aggregation = aql::group or Aggregation = aql::none then
                    NewExpression = Expression,
                    NewAggregation = Aggregation
                else
                    NewExpression = aggregate(Aggregation, [Expression]),
                    NewAggregation = aql::none
                end if
            ],
        %
        if some(CommonRoot) = QueryRootEntity then
        else
            CommonRoot = findCommonRootEntityFromColspecs(ColSpecsInput1)
        end if,
        %
        ColSpecs = expandAttributeReferences(CommonRoot, ColSpecsInput1),
        DataSet = createDataSetFromColSpecs(CommonRoot, ColSpecs),
        %
        tuple(FilterWithoutFunctionArguments, FunctionArgumentsMAP) = retrieveFunctionArguments(DataSet, FilterInput),
        FilterWithFullPath = expandFiltersToFullPath(CommonRoot, FilterWithoutFunctionArguments),
        Filter = skipNotDeepFiltersOutsideDataSet(DataSet, FilterWithFullPath),
        if CommonRoot >< "" then
            addReferentialRefsInFilterToDataSet(DataSet, Filter)
        end if,
        %
        if tuple(EnumerateDatesPeriodType, EnumerateDatesPeriodLength, EnumerateDatesPeriodAttribute) = getEnumerateDatesInfo(DataSet, ColSpecs) then
            DoEnumerateDates = true
        else
            DoEnumerateDates = false,
            EnumerateDatesPeriodType = "",
            EnumerateDatesPeriodLength = 1,
            EnumerateDatesPeriodAttribute = ""
        end if,
        %
        ColTypeSizes = calcColSpecTypes(ColSpecs, ParamTypeMap),
        list::unzip(ColTypeSizes, ResultTypes, ResultSizes),
        IsLongFieldList = calculateODBCLongFieldList(ResultSizes, longFieldSize),
        ENV =
            env(DataSet, TZ, FirstDayInWeek, FirstMonthOfFiscalYear, FunctionArgumentsMAP, NULLHandling, EnumerateDatesPeriodType,
                EnumerateDatesPeriodAttribute, ParamTypeMap, ParamValueMap, FilterWithoutFunctionArguments, [], false, NoLock, CommonRoot),
        MainSQL = genSQLForLongSizeReorder(ENV, ColSpecs, Filter, Limit, Distinct, IsLongFieldList, DoSpecialMainGroupHandling),
        %
        if DoEnumerateDates = true then
            genSQLEnumerateDates(ENV, Filter, EnumerateDatesPeriodType, EnumerateDatesPeriodLength)
        end if,
        %
        if ContinousScroll = continousScrollSpec(OffSet, Fetch) then
            ContinousScrollSQL = string::format("\nOFFSET % ROWS FETCH NEXT % ROWS ONLY", genSQLExpr(ENV, Offset), Fetch)
        else
            ContinousScrollSQL = ""
        end if,
        %
        % Before getCTESQL: on PostgreSQL the parameters become a CTE
        DeclareSQL = genSQLDeclareParamStatements(ParamTypeMap, ParamValueMap, ParameterizedSQL),
        %
        tuple(CTETables, OptionForCTE) = getCTESQL(),
        %
        % after the DECLAREs, which the temp table statements read, and before the CTE prefix
        SQLStatement = string::concat(DeclareSQL, getTempTableSQL(), CTETables, MainSQL, ContinousScrollSQL, OptionForCTE).

%=====================================================================================================
% Reorder Arguments for ODBC LongSizeOrder; long Fields must come last in Select Statement
% SELECT V_1, V_2, V_3 FROM (
%   ---- INNER SQL
%)
%=====================================================================================================
predicates
    genSQLForLongSizeReorder : (exprEnvironment, colspec*, expression, integer Limit, boolean Distinct, boolean* IsLongFieldList,
        boolean DoSpecialMainGroupHandling) -> string SQLResultString.
clauses
    genSQLForLongSizeReorder(ENV, ColSpecs, Filter, Limit, Distinct, IsLongFieldList, DoSpecialMainGroupHandling) = Result :-
        if IsLongFieldList = [] then
            tuple(Result, _) = genSQLSort(ENV, ColSpecs, Filter, Limit, Distinct, DoSpecialMainGroupHandling)
        else
            ReorderedColSpecs = callODBC::reorderToLongFieldsLast(ColSpecs, IsLongFieldList),
            RenumberedColSpecs =
                [ col(ColNo, E, A, S) ||
                    ColCounter = varM_integer::new(0),
                    col(_, E, A, S) in ReorderedColSpecs,
                    ColNo = ColCounter:inc()
                ],
            tuple(Result, _) = genSQLSort(ENV, RenumberedColSpecs, Filter, Limit, Distinct, DoSpecialMainGroupHandling)
        end if.

%=====================================================================================================
% Handle sorting
%
% There are two issues:
% 1) ORER BY can not take an expression; so INNER SQL is needed to add a temporary column, and use this for sorting
%
% 2) Handle SortByValues functionality; which actually means two different things:
%    a) Sorting on Specified Sort Attribute for an entity
%    b) For an expression; Sort on the underlying attributes
% The solution is to Add an extra 'internal' temporary colloumn with the sort Expression, and do the sorting on this.
%
% ( The added extra Temp cols for Inner SQL have negative ColNo's. )
%=====================================================================================================
predicates
    genSQLSort : (exprEnvironment, colspec*, expression, integer Limit, boolean Distinct, boolean DoSpecialMainGroupHandling)
        -> tuple{string SQLResultString, colNameMap}.
clauses
    genSQLSort(ENV, ColSpecs, Filter, Limit, Distinct, DoSpecialMainGroupHandling) = Result :-
        % The filter in the environment has the function arguments resolved, the argument has not, and
        % both are used further down.
        ENV = env(:Filter = EnvFilter | Environment),
        NewColCounter = varM_integer::new(0),
        ColSpecsForSortOnValues =
            [ NewCol ||
                Col in ColSpecs,
                if Col = col(ColNo, attrRef(AttrRef, REFKIND), Aggregation, sortSpec(ColOrderNo, SortDesc, true)) and
                    Aggregation in [aql::group, aql::none] and AttributeName = getAttributeNameFromPath(AttrRef) and
                    EntityRef = getEntityRefFromPath(AttrRef) and EntityName = entityModel:getReferredEntityNameFromEntityPath(EntityRef) and
                    Entity = entityModel:getEntity(EntityName) and AttributeName = Entity:defaultAttributeName and
                    AttributeName >< Entity:sortAttributeName and Entity:sortAttributeName >< ""
                then
                    % Add a  column for the SortOnValues col, and use this for sorting
                    RefToSortAttribute = list::append(EntityRef, [Entity:sortAttributeName]),
                    NewColNo = NewColCounter:dec(),
                    NewCol = col(NewColNo, attrRef(RefToSortAttribute, REFKIND), Aggregation, sortSpec(ColOrderNo, SortDesc, true))
                    or
                    % And then the original Coloumn, but without sorting
                    NewCol = col(ColNo, attrRef(AttrRef, REFKIND), Aggregation, aql::none)
                elseif COL = col(ColNo, E, Aggregation, sortSpec(ColOrderNo, SortDesc, true)) and not((E = attrref(_, _) or E = aggregate(_, _))) then
                    % ORER BY can not take an expression; so INNER SQL is needed
                    %
                    % This forces inner SQL to be generated; so it is possible to sort expressions.
                    NewColNo = NewColCounter:dec(),
                    %
                    if E = intervals(InnerExpression, _, _) then
                        % Add a new Col to sort on Inner Expression
                        NewCol = col(NewColNo, aggregate(aql::max, [InnerExpression]), aql::none, sortSpec(ColOrderNo, SortDesc, true))
                        or
                        % And then the original Coloumn, but without sorting
                        NewCol = col(ColNo, E, Aggregation, aql::none)
                    else
                        NewCol = Col
                    end if
                else
                    NewCol = Col
                end if
            ],
        %
        % A condition over an aggregate belongs to the grouped result, not to the rows it is computed
        % from, so it cannot be part of the WHERE clause. Each aggregate in it becomes an extra
        % temporary column, and the condition is applied to those columns from the outside.
        if aql::col(_, _, aql::group, _) in ColSpecs then
            tuple(RowFilter, _) = splitFilterIntoRowAndAggregateParts(Filter),
            tuple(EnvRowFilter, AggregateFilter) = splitFilterIntoRowAndAggregateParts(EnvFilter)
        else
            RowFilter = Filter,
            EnvRowFilter = EnvFilter,
            AggregateFilter = aql::null
        end if,
        AggregateColSpecs =
            [ col(NewColNo, E, aql::none, aql::none) ||
                E in getAggregatesInExpression(AggregateFilter),
                not(col(_, E, _, _) in ColSpecsForSortOnValues),
                NewColNo = NewColCounter:dec()
            ],
        AllColSpecs = list::append(ColSpecsForSortOnValues, AggregateColSpecs),
        ENVForRows = env(:Filter = EnvRowFilter | Environment),
        %
        tuple(SQLResultWithoutOrdering, ColNameMap, XTraSortFromMainGroup, LimitDoneForMainGroup) =
            genSQLSpecialMainGroup(ENVForRows, AllColSpecs, RowFilter, Limit, DoSpecialMainGroupHandling),
        %
        AggregateFilterStr = genSQLFilterOnAggregates(ENVForRows, AggregateFilter, AllColSpecs, ColNameMap),
        OuterWhereStr = if AggregateFilterStr = "" or AggregateFilterStr = "1=1" then "" else string::concat("\nWHERE\n  ", AggregateFilterStr) end if,
        %
        RegularOrderingStr = genSQLOrderByList(ENVForRows, ColSpecsForSortOnValues, ColNameMap),
        SQLOrdering =
            if XTraSortFromMainGroup = "" then
                RegularOrderingStr
            elseif RegularOrderingStr = "" then
                XTraSortFromMainGroup
            else
                string::concat(XTraSortFromMainGroup, ", ", RegularOrderingStr)
            end if,
        %
        LimitHere = if LimitDoneForMainGroup = true then 0 else Limit end if,
        IsQueryWithGrouping = if aql::col(_, _, aql::group, _) in Colspecs then true else false end if,
        DistinctStr = if Distinct = true and IsQueryWithGrouping = false then " DISTINCT " else "" end if,
        %
        if SQLOrdering >< "" and NewColCounter:value = 0 and XTraSortFromMainGroup = "" and OuterWhereStr = "" then
            SQLResult1 = string::concat(SQLResultWithoutOrdering, "\nORDER BY ", SQLOrdering),
            DistinctForOuther = DistinctStr
        elseif SQLOrdering = "" and OuterWhereStr = "" then
            SQLResult1 = SQLResultWithoutOrdering,
            DistinctForOuther = DistinctStr
        else
            ReturnColsSTR =
                string::concatWithDelimiter(
                    [ X ||
                        tuple(No, X) in ColNameMap,
                        No > 0
                    ],
                    ", "),
            OrderByStr = if SQLOrdering = "" then "" else string::concat("\nORDER BY ", SQLOrdering) end if,
            SQLResult1 =
                string::write(ReturnColsSTR, " FROM\n(SELECT", DistinctStr, " ", SQLResultWithoutOrdering, ") ", getNewTableAlias(), OuterWhereStr,
                    OrderByStr),
            DistinctForOuther = ""
        end if,
        %
        SQLSelectBegin =
            if LimitHere >< 0 then
                if sqlServerType = oracle then
                    string::concat("SELECT * FROM (SELECT ", DistinctForOuther)
                elseif sqlServerType = postgreSql then
                    % PostgreSQL has no TOP; LIMIT is added at the end below
                    string::concat("SELECT ", DistinctForOuther)
                else
                    string::format("SELECT% TOP % ", DistinctForOuther, LimitHere)
                end if
            else
                string::concat("SELECT ", DistinctForOuther)
            end if,
        SQLResult2 = string::write(SQLSelectBegin, SQLResult1),
        SQLResult3 =
            if LimitHere >< 0 and sqlServerType = oracle then
                string::format("%) WHERE rownum <= %", SQLResult2, LimitHere)
            elseif LimitHere >< 0 and sqlServerType = postgreSql then
                string::format("%\nLIMIT %", SQLResult2, LimitHere)
            else
                SQLResult2
            end if,
        Result = tuple(SQLResult3, ColNameMap).

%=====================================================================================================
% Condition on the grouped result: every aggregate in it is a column of the query, so the condition
% is rewritten to refer to those columns and becomes a plain WHERE outside it.
%
% SELECT V_1, V_2 FROM (SELECT T1.owner AS V_1, count(T1.wSID) AS V_2
%                       FROM wwWorkspaces T1 GROUP BY T1.owner) T2
% WHERE V_2 > @P1
%=====================================================================================================
predicates
    genSQLFilterOnAggregates : (exprEnvironment, expression AggregateFilter, colSpec*, colNameMap) -> string.
clauses
    genSQLFilterOnAggregates(_, aql::null, _, _) = "" :-
        !.
    genSQLFilterOnAggregates(_, and_([]), _, _) = "" :-
        !.
    genSQLFilterOnAggregates(ENV, AggregateFilter, ColSpecs, ColNameMap) =
        genSQLExpr(ENV, getExpressionFromInnerCols(AggregateFilter, ColSpecs, ColNameMap)).

%=====================================================================================================
% Special handling of Sort and Limit on Main Grouping
%
% It means that the Limit and the Sort must be done on SQL for main group attribute, and then afterwards Left Join the other attributes
%=====================================================================================================
predicates
    genSQLSpecialMainGroup : (exprEnvironment, colspec*, expression, integer Limit, boolean DoSpecialMainGroupHandling)
        -> tuple{string SQLResultString, colNameMap, string XTraSortFromMainGroup, boolean LimitDoneForMainGroup}.
clauses
    genSQLSpecialMainGroup(ENV, ColSpecs, Filter, Limit, DoSpecialMainGroupHandling) = Result :-
        if DoSpecialMainGroupHandling = true and tuple(AggregateCol, GroupCol) = isSortLimitForMainGroup(ColSpecs) then
            Result = genSQLSortLimitONMainGroup(ENV, ColSpecs, Filter, Limit, AggregateCol, GroupCol)
        elseif DoSpecialMainGroupHandling = true and Limit > 0 and GroupCol = isLimitForMainGroupNoSort(ColSpecs) then
            tuple(SQLStr, ColNameMap) = genSQLLimitONMainGroupNoSort(ENV, ColSpecs, Filter, Limit, GroupCOl),
            Result = tuple(SQLStr, ColNameMap, "", true)
        else
            tuple(SQLStr, ColNameMap) = genExpressionWithNestedAggregationsOutsideDataset(ENV, ColSpecs, Filter),
            Result = tuple(SQLStr, ColNameMap, "", false)
        end if.

class predicates
    isSortLimitForMainGroup : (colspec*) -> tuple{colspec AggregateCol, colspec GroupCol} determ.
clauses
    isSortLimitForMainGroup(ColSpecs) = tuple(AggregateCol, GroupCol) :-
        GroupList =
            [ Col ||
                Col in ColSpecs,
                Col = col(_, _, group, _)
            ],
        list::length(GroupList) > 1,
        AggregateCol in ColSpecs,
        AggregateCol = col(ColNo, _, Aggregation, sortSpec(1, _, _)),
        ColNo > 0,
        Aggregation >< group,
        !,
        GroupList = [GroupCol | _].

class predicates
    isLimitForMainGroupNoSort : (colspec*) -> colspec GroupCol determ.
clauses
    isLimitForMainGroupNoSort(ColSpecs) = GroupCol :-
        GroupList =
            [ Col ||
                Col in ColSpecs,
                Col = col(ColNo, _, group, _),
                ColNo > 0
            ],
        list::length(GroupList) > 1,
        GroupList = [GroupCol | _].

predicates
    genSQLSortLimitONMainGroup : (exprEnvironment, colspec*, expression, integer Limit, colspec AggregateCol, colspec GroupCol)
        -> tuple{string SQLResultString, colNameMap, string XTraSortFromMainGroup, boolean LimitDoneForMainGroup}.
clauses
    genSQLSortLimitONMainGroup(ENV, ColSpecs, Filter, Limit, AggregateCol, GroupCol) = tuple(Result, ColNameMap, XTraSortFromMainGroup, true) :-
        GroupCol = col(GroupColNo, _, _, _),
        col(_, AggregateExpression, Aggregation, SortSpec) == AggregateCol,
        sortSpec(_, SortDesc, _) == SortSpec,
        NewAggregateColNo = -999,
        NewAggregateCol = col(NewAggregateColNo, AggregateExpression, Aggregation, SortSpec),
        if Limit >< 0 then
            tuple(PartASQL, PartAColNameMap) = genSQLSort(ENV, [NewAggregateCol, GroupCol], Filter, Limit, false, false)
        else
            tuple(PartATmpSQL, PartAColNameMap) = genExpressionWithNestedAggregationsOutsideDataset(ENV, [NewAggregateCol, GroupCol], Filter),
            PartASQL = string::concat("SELECT ", PartATmpSQL)
        end if,
        tuple(PartBSQL, ColNameMap) = genExpressionWithNestedAggregationsOutsideDataset(ENV, ColSpecs, Filter),
        ColAliasForSort = PartAColNameMap:get(NewAggregateColNo),
        ColAliasForGroupInPartA = PartAColNameMap:get(GroupColNo),
        ColAliasForGroupInPartB = ColNameMap:get(GroupColNo),
        SortOrderSTR = if SortDesc = true then "DESC" else "" end if,
        InnerReturnColsSTR = string::concatWithDelimiter([ X || tuple(_, X) in ColNameMap ], ", "),
        Result = string::format(@"%, %
FROM   (%) %
LEFT JOIN (SELECT %) %
ON % = %",
                InnerReturnColsSTR, ColAliasForSort, PartASQL, getNewTableAlias(), PartBSQL, getNewTableAlias(), ColAliasForGroupInPartA,
                ColAliasForGroupInPartB),
        XTraSortFromMainGroup = string::concat(ColAliasForSort, " ", SortOrderSTR, " ").

predicates
    genSQLLimitONMainGroupNoSort : (exprEnvironment, colspec*, expression, integer Limit, colspec GroupCol)
        -> tuple{string SQLResultString, colNameMap}.
clauses
    genSQLLimitONMainGroupNoSort(ENV, ColSpecs, Filter, Limit, GroupCol) = tuple(Result, ColNameMap) :-
        GroupCol = col(GroupColNo, _, _, _),
        if Limit >< 0 then
            tuple(PartASQL, PartAColNameMap) = genSQLSort(ENV, [GroupCol], Filter, Limit, false, false)
        else
            tuple(PartATmpSQL, PartAColNameMap) = genExpressionWithNestedAggregationsOutsideDataset(ENV, [GroupCol], Filter),
            PartASQL = string::concat("SELECT ", PartATmpSQL)
        end if,
        tuple(PartBSQL, ColNameMap) = genExpressionWithNestedAggregationsOutsideDataset(ENV, ColSpecs, Filter),
        ColAliasForGroupInPartA = PartAColNameMap:get(GroupColNo),
        ColAliasForGroupInPartB = ColNameMap:get(GroupColNo),
        InnerReturnColsSTR = string::concatWithDelimiter([ X || tuple(_, X) in ColNameMap ], ", "),
        %
        Result = string::format(@"%
FROM   (%) %
LEFT JOIN (SELECT %) %
ON % = %",
                InnerReturnColsSTR, PartASQL, getNewTableAlias(), PartBSQL, getNewTableAlias(), ColAliasForGroupInPartA, ColAliasForGroupInPartB).

%=====================================================================================================
% Type of Queries(We need to be aware of)
%    - One or more Groupings (+ Aggregations)
%    - A ‘Dataset’ with entity references (+ Aggregations)
%    - Empty Dataset; only a list of Aggregations
%
% Conditions in expressions with references outside the Dataset
%   If ConditionWithSomeRefOutsideDataSet then Exp1 else Exp2 end
% We cannot allow the evaluation of the Condition to ‘Spoil’ the dataset(=Wrong aggregation results or multiple rows); so we must do this in a Subquery.
%
% We fight with restrictions in SQL server; where Agregations in SubQueries can't handle combinations of Inner and outher references
%   See: https://www.itprotoday.com/aggregates-outer-reference for a good explanation of this.
% For this purpose we pass the grouping expression in the Environment: env(:GroupingExpressions = GroupingExpressions | Environment)
%=====================================================================================================
%
%
%=====================================================================================================
% genNestedAggregationEspressions
%
%	Split Expressions with Multiple ‘Incompatible’ Nested Aggregations with aggregations outside dataset into Separate Expressions before Grouping
%    – Assemble Expression afterwards.
%
% Example: count(Messages)/count(Issues), groupBy(Customer)
%=====================================================================================================
predicates
    genExpressionWithNestedAggregationsOutsideDataset : (exprEnvironment, colspec*, expression Filter) -> tuple{string SQLResultString, colNameMap}.
clauses
    genExpressionWithNestedAggregationsOutsideDataset(ENV, ColSpecs, Filter) = tuple(SQLResultString, ColNameMap) :-
        ENV = env(:DataSet = DataSet | _),
        IsQueryWithGrouping = if aql::col(_, _, aql::group, _) in Colspecs then true else false end if,
        if IsQueryWithGrouping = true and aql::col(_, SomeExpression, SomeAggregation, _) in ColSpecs and SomeAggregation >< aql::group and
            expressionWithNestedAggregationsOutsideDataset(SomeExpression, DataSet)
        then
            %
            InnerExpressionSet = setM_redBlack::new(),
            foreach col(_, Expression, Aggregation, _) in ColSpecs do
                if Aggregation >< aql::group and expressionWithNestedAggregationsOutsideDataset(Expression, DataSet) then
                    insertExpressionWithNestedAggregationsOutsideDataset(Expression, InnerExpressionSet, DataSet)
                else
                    InnerExpressionSet:insert(Expression)
                end if
            end foreach,
            %
            NewColCounter = varM_integer::new(-1000),
            ColSpecsForInnerQuery =
                [ col(NewColNo, E, Group, aql::none) ||
                    col(NewColNo, E, Group, _) in ColSpecs,
                    not((col(ColNo1, E, Group, _) in ColSpecs and ColNo1 < NewColNo)),
                    InnerExpressionSet:contains(E)
                    or
                    E in InnerExpressionSet,
                    not(col(_, E, _, _) in ColSpecs),
                    Group = aql::none,
                    NewColNo = NewColCounter:dec()
                ],
            %
            tuple(INNERSQL, InnerColNameMap) = genAggregationAsSeparateJoins(ENV, ColSpecsForInnerQuery, Filter),
            %
            ColNameMap = mapM_redBlack::new(),
            SelectExpressionsForOutherSQL =
                string::concatWithDelimiter(
                    [ SQLPart ||
                        col(ColNo, Expression, Aggregation, _) in ColSpecs,
                        if InnerColAlias = InnerColNameMap:tryGet(ColNo) then
                            ColAlias = InnerColAlias,
                            SQLPart = ColAlias
                        else
                            ConvertedExpression = getExpressionFromInnerCols(Expression, ColSpecsForInnerQuery, InnerColNameMap),
                            ExprStr = genSQLExpr(ENV, ConvertedExpression),
                            ExprStr1 =
                                if Aggregation >< aql::none and Aggregation >< aql::group then
                                    getAggregationStr(Aggregation, 1, [EXPRSTR])
                                else
                                    ExprStr
                                end if,
                            ColAlias = getNewColAliasExp(ConvertedExpression, ENV),
                            SQLPart = string::concat(ExprStr1, " AS ", ColAlias)
                        end if,
                        ColNameMap:set(ColNo, ColAlias)
                    ],
                    ", "),
            %
            SQLResultString = string::write(SelectExpressionsForOutherSQL, "\nFROM\n( SELECT ", INNERSQL, ") ", getNewTableAlias())
        else
            tuple(SQLResultString, ColNameMap) = genAggregationAsSeparateJoins(ENV, ColSpecs, Filter)
        end if.

%=====================================================================================================
% genAggregationAsSeparateJoins
%
% Handle Multiple not ‘compatible’ Aggregations in same Grouping Query
%    Example: count(Issues), count(Messages), GroupBy(Customer)
%
% We do the incompatiple aggregations separate Queries where we do join for each, and Join the results afterwards.
%=====================================================================================================
predicates
    genAggregationAsSeparateJoins : (exprEnvironment, colspec*, expression Filter) -> tuple{string SQLResultString, colNameMap}.
clauses
    genAggregationAsSeparateJoins(ENV, ColSpecs, Filter) = tuple(SQLResultString, ColNameMap) :-
        ENV = env(:DataSet = DataSet | Environment),
        IsQueryWithGrouping = if aql::col(_, _, aql::group, _) in Colspecs then true else false end if,
        if IsQueryWithGrouping = true and colSpecsWithMultipleAgregationAndOutsideDataSet(ColSpecs, DataSet) then
            if tuple(PreAggSQL, PreAggColNameMap) = tryGenAggregationAsPreAggregatedJoins(ENV, ColSpecs) then
                SQLResultString = PreAggSQL,
                ColNameMap = PreAggColNameMap
            else
                GroupingCols =
                    [ Col ||
                        Col in ColSpecs,
                        Col = aql::col(_, _, aql::group, _)
                    ],
                AggregationCols =
                    [ Col ||
                        Col in ColSpecs,
                        not(Col = aql::col(_, _, aql::group, _))
                    ],
                LL =
                    [ tuple(INNERSQL, InnerColNameMap) ||
                        OneAggregationCol in AggregationCols,
                        OneColSpecs = list::append(GroupingCols, [OneAggregationCol]),
                        aql::col(_, OneAggregationColExp, _, _) == OneAggregationCol,
                        if expressionContainsRefsOutsideDataset(OneAggregationColExp, DataSet) and
                            not(expressionWithNestedAggregationsOutsideDataset(OneAggregationColExp, DataSet))
                        then
                            NewDataSet = DataSet:clone(),
                            foreach
                                AttrRef = extractAttributeRefsFromExpression_nd(OneAggregationColExp, include_Aggregation) and
                                NewEntityRef = getEntityRefFromPath(AttrRef)
                            do
                                insertEntityRefRecursive(NewDataSet, NewEntityRef)
                            end foreach,
                            ENV1 = env(:DataSet = NewDataSet | Environment),
                            tuple(INNERSQL, InnerColNameMap) = genInnerSQLForSubQueriesInGroupingsAndAggregations(ENV1, OneColSpecs, Filter)
                        else
                            tuple(INNERSQL, InnerColNameMap) = genInnerSQLForSubQueriesInGroupingsAndAggregations(ENV, OneColSpecs, Filter)
                        end if
                    ],
                LL == [First | Rest],
                tuple(SQLResultString, ColNameMap) = genOuterJoins(First, Rest)
            end if
        else
            tuple(SQLResultString, ColNameMap) = genInnerSQLForSubQueriesInGroupingsAndAggregations(ENV, ColSpecs, Filter)
        end if.

%=====================================================================================================
% tryGenAggregationAsPreAggregatedJoins
%
% Single-pass alternative to the separate queries + FULL OUTER JOIN of genAggregationAsSeparateJoins:
% each aggregation over a path outside the dataset is pre-aggregated per link key in a derived
% table, LEFT JOINed to the base dataset, and re-aggregated in the main GROUP BY.
%
%    SELECT T_5."name" AS V_1, COUNT(*) AS V_2, SUM(isnull(T_10.V_4, 0)) AS V_3
%    FROM "wactivity" T_6 ...
%      LEFT JOIN
%      (SELECT T_8."activityid" AS V_5, COUNT(T_8."createdate") AS V_4
%       FROM "wwtimereport" T_8 GROUP BY T_8."activityid") T_10 ON T_10.V_5=T_6."id"
%    GROUP BY T_5."name"
%
% The derived table is unique on its GROUP BY key, so it matches at most one row per base row and
% cannot change what the other aggregations count. Aggregations over the same outside path share
% one derived table.
%
% A row-filter conjunct whose references all lie under one pre-aggregated root is pushed into that
% derived table's WHERE clause - the same conjunct the separate query for that aggregation applied
% to its joined rows, and dropped by the separate queries for every other aggregation:
%
%      LEFT JOIN
%      (SELECT T_8."invoiceitemkeyseqno" AS V_5, SUM(T_8."defaultCurrencyPrice") AS V_4
%       FROM "contractpriceitem" T_8 WHERE T_8."isinsidecontract"=@Param04
%       GROUP BY T_8."invoiceitemkeyseqno") T_10 ON T_10.V_5=T_6."seqno"
%
% Fails - and the caller falls back to the separate joins - when the rewrite is not equivalent:
%    - an outside aggregation that does not decompose (avg, count_distinct, string_agg)
%    - an aggregated expression mixing references inside and outside the dataset
%    - outside references that do not all hang below a single entity of the dataset
%    - a row-filter conjunct mixing base references with pre-aggregated ones, or spanning two paths
%    - a pushed conjunct that can hold on an all-NULL row (IS NULL and the like): below the LEFT
%      JOIN there is no NULL-extended row for it to hold on
%    - every path filtered and no base aggregation: the separate queries would have lost a group
%      that only filtered-away rows produced, and the base query here still delivers it
%    - a period filter whose conditions would not land exclusively on base entities
% All checks run before any table/column alias is allocated, so the fallback SQL is unchanged.
%=====================================================================================================
predicates
    tryGenAggregationAsPreAggregatedJoins : (exprEnvironment, colspec* ColSpecs) -> tuple{string SQLResultString, colNameMap} determ.
clauses
    tryGenAggregationAsPreAggregatedJoins(ENV, ColSpecs) = tuple(SQLResultString, ColNameMap) :-
        ENV =
            env(:DataSet = DataSet, :Filter = FilterInput, :CommonRoot = CommonRoot, :EnumerateDatesPeriodAttribute = EnumerateDatesPeriodAttribute |
                Environment),
        % the LEFT JOINs are appended after the base joins, so the base FROM must be a single join tree
        [_] = splitIntoDatasetGroups([ X || X in DataSet ]),
        not((col(_, GroupExpr, aql::group, _) in ColSpecs and not(attrRef(_, _) = GroupExpr))),
        % the base part must qualify for a plain flat GROUP BY (mirrors the last branch of
        % genInnerSQLForSubQueriesInGroupingsAndAggregations)
        not(
            (ColB in ColSpecs and ColB = col(_, EB, AB, _) and AB >< aql::group and not(expressionContainsRefsOutsideDataset(EB, DataSet)) and
                expressionWithAggregationsWithSubQuery(ENV, EB, DataSet))),
        %
        OutsideAggCols =
            [ tuple(Key, ColNo, Kind, Param, E) ||
                Col in ColSpecs,
                Col = col(ColNo, E, Aggregation1, _),
                Aggregation1 >< aql::group,
                expressionContainsRefsOutsideDataset(E, DataSet),
                tuple(Kind, Param) = tryDecomposeOutsideAggregate(DataSet, E, Aggregation1),
                Key = list::sort(getEntityRefsInExpressions([Param]))
            ],
        OutsideAggCols = [_ | _],
        % every aggregation with refs outside the dataset must have decomposed
        NoOfOutsideCols =
            list::length(
                [ ColO ||
                    ColO in ColSpecs,
                    ColO = col(_, EO, AO, _),
                    AO >< aql::group,
                    expressionContainsRefsOutsideDataset(EO, DataSet)
                ]),
        list::length(OutsideAggCols) = NoOfOutsideCols,
        %
        UniqueKeys = list::removeDuplicates([ Key1 || tuple(Key1, _, _, _, _) in OutsideAggCols ]),
        KeySpecs =
            [ tuple(Key2, RootRef, ParentTableAlias, JOINLIST) ||
                Key2 in UniqueKeys,
                [RootRef] =
                    list::removeDuplicates(
                        [ RR ||
                            EntityRef2 in Key2,
                            RR = getOutsideRootRef(DataSet, EntityRef2)
                        ]),
                ParentRef = getEntityRefFromPath(RootRef),
                tuple(ParentEntityName, ParentTableAlias) = DataSet:tryGet(ParentRef),
                ParentAttribute = entityModel:getAttribute(ParentEntityName, getAttributeNameFromPath(RootRef)),
                if JL = ParentAttribute:multiColJoin and JL >< [] then
                    JOINLIST = JL
                else
                    ChildEntityName = entityModel:getReferredEntityNameFromEntityPath(RootRef),
                    ChildEntity = entityModel:getEntity(ChildEntityName),
                    ChildAttribute = entityModel:getAttribute(ChildEntityName, ChildEntity:keyAttributeName),
                    JOINLIST = [join(ParentAttribute:sqlCol, ChildAttribute:sqlCol)]
                end if
            ],
        list::length(KeySpecs) = list::length(UniqueKeys),
        %
        % Route the row filter: the same classification the separate queries got from applying
        % skipNotDeepFiltersOutsideDataSet against each of their extended datasets. The comparison
        % datasets carry no aliases - they exist only for the skip decision and are never rendered.
        KeyRouting =
            [ tuple(KeyR, RootRefR, CombinedSkipDS) ||
                tuple(KeyR, RootRefR, _, _) in KeySpecs,
                CombinedSkipDS = DataSet:clone(),
                insertOutsidePrefixesWithoutAlias(CombinedSkipDS, DataSet, KeyR)
            ],
        tuple(RowFilter, _) = splitFilterIntoRowAndAggregateParts(FilterInput),
        RowFilterExpanded = expandFiltersToFullPathForSubQuery(ENV, CommonRoot, RowFilter),
        RowConjuncts = if and_(ConjunctList) = RowFilterExpanded then ConjunctList else [RowFilterExpanded] end if,
        periodFilterLandsOnBaseOnly(DataSet, KeyRouting, EnumerateDatesPeriodAttribute, RowConjuncts),
        RoutedConjuncts =
            [ Routed ||
                Conjunct in RowConjuncts,
                Routed = tryRouteRowConjunct(DataSet, KeyRouting, Conjunct)
            ],
        % a conjunct that cannot be routed fails the classification, not just its own element
        list::length(RoutedConjuncts) = list::length(RowConjuncts),
        PushedConjuncts = [ tuple(KeyP, FormP) || core::some(tuple(KeyP, FormP)) in RoutedConjuncts ],
        % a pushed filter must not cost a group the FULL OUTER JOIN would still have delivered:
        % a base aggregation or an unfiltered path pins the group set to the base rows
        if PushedConjuncts = [] then
            succeed
        elseif ColIB in ColSpecs and ColIB = col(_, EIB, AIB, _) and AIB >< aql::group and not(expressionContainsRefsOutsideDataset(EIB, DataSet))
        then
            succeed
        else
            tuple(KeyU, _, _, _) in KeySpecs,
            not(tuple(KeyU, _) in PushedConjuncts),
            !
        end if,
        % qualification done - from here on everything succeeds
        SQLFrom = genSQLFrom(ENV, false),
        SQLWherePart = genSQLWhere(ENV, FilterInput, CommonRoot, "", true),
        %
        OutsideColNos = setM_redBlack::new(),
        foreach tuple(_, ColNoO, _, _, _) in OutsideAggCols do
            OutsideColNos:insert(ColNoO)
        end foreach,
        BaseCols =
            [ ColBase ||
                ColBase in ColSpecs,
                ColBase = col(ColNoBase, _, _, _),
                not(OutsideColNos:contains(ColNoBase))
            ],
        GroupingExpressions = [ g(GE, "") || col(_, GE, aql::group, _) in ColSpecs ],
        tuple(BaseSelect, ColNameMap) = genSQLSelectList(env(:GroupingExpressions = GroupingExpressions | Environment), BaseCols),
        %
        IsNULLFunc = if sqlServerType = oracle then "NVL(" elseif sqlServerType = postgreSql then "coalesce(" else "isnull(" end if,
        OutsideSelectParts = mapM_redBlack::new(),
        LEFTJOINList =
            [ LeftJoinStr ||
                tuple(Key4, RootRef4, ParentTableAlias4, JOINLIST4) in KeySpecs,
                tuple(NestedDataSet, _CombinedDataSet) = createNestedDataSet(DataSet, Key4),
                NestedENV = env(:DataSet = NestedDataSet | Environment),
                tuple(_, ChildTableAlias) = NestedDataSet:get(RootRef4),
                DerivedAlias = getNewTableAlias(),
                PushedForKey =
                    [ FormP4 ||
                        tuple(KeyP4, FormP4) in PushedConjuncts,
                        KeyP4 = Key4
                    ],
                LinkSpecs =
                    [ tuple(ParentSQLCol, ChildSQLCol, LinkAlias) ||
                        join(ParentSQLCol, ChildSQLCol) in JOINLIST4,
                        LinkAlias = getNewColAliasType(i)
                    ],
                AggSelectParts =
                    [ string::concat(InnerAggStr, " AS ", InnerAlias) ||
                        tuple(Key5, ColNo5, Kind5, Param5, E5) in OutsideAggCols,
                        Key5 = Key4,
                        InnerAggStr = getAggregationStr(Kind5, 1, [genSQLExpr(NestedENV, Param5)]),
                        InnerAlias = getNewColAliasType(i),
                        FinalAlias = getNewColAliasExp(E5, ENV),
                        OuterAggStr =
                            if Kind5 in [count, count_notnull] then
                                if PushedForKey = [] then
                                    string::write("SUM(", IsNULLFunc, DerivedAlias, '.', InnerAlias, ", 0))")
                                else
                                    % the filtered separate query lost the group instead of counting 0,
                                    % and the FULL OUTER JOIN delivered NULL for it
                                    string::write("SUM(", DerivedAlias, '.', InnerAlias, ")")
                                end if
                            elseif Kind5 = sum then
                                string::write("SUM(", DerivedAlias, '.', InnerAlias, ")")
                            elseif Kind5 = min then
                                string::write("MIN(", DerivedAlias, '.', InnerAlias, ")")
                            else
                                string::write("MAX(", DerivedAlias, '.', InnerAlias, ")")
                            end if,
                        OutsideSelectParts:set(ColNo5, string::concat(OuterAggStr, " AS ", FinalAlias)),
                        ColNameMap:set(ColNo5, FinalAlias)
                    ],
                NestedFromPart = genSQLFrom(NestedENV, false),
                NestedInsideENV = env(:DataSet = NestedDataSet, :IsInsideFilter = true | Environment),
                DerivedWherePart =
                    if PushedForKey = [] then
                        ""
                    else
                        % the last two steps of genSQLWhere; expansion and skipping already happened
                        % during routing, against this path's own dataset
                        genSQLWhereInner(NestedInsideENV, makeReferencesOutsideDatasetExplicit(NestedInsideENV, and_(PushedForKey)), "")
                    end if,
                LinkSelectStr =
                    string::concatWithDelimiter(
                        [ string::format("%.\"%\" AS %", ChildTableAlias, ChildSQLCol6, LinkAlias6) || tuple(_, ChildSQLCol6, LinkAlias6) in LinkSpecs
                        ],
                        ", "),
                GroupByLinkStr =
                    string::concatWithDelimiter(
                        [ string::format("%.\"%\"", ChildTableAlias, ChildSQLCol7) || tuple(_, ChildSQLCol7, _) in LinkSpecs ], ", "),
                ONStr =
                    string::concatWithDelimiter(
                        [ string::format("%.%=%.\"%\"", DerivedAlias, LinkAlias8, ParentTableAlias4, ParentSQLCol8) ||
                            tuple(ParentSQLCol8, _, LinkAlias8) in LinkSpecs
                        ],
                        "\n  AND "),
                LeftJoinStr =
                    string::write("LEFT JOIN\n(\nSELECT ", LinkSelectStr, ", ", string::concatWithDelimiter(AggSelectParts, ", "), NestedFromPart,
                        DerivedWherePart, "\nGROUP BY ", GroupByLinkStr, "\n) ", DerivedAlias, " ON ", ONStr)
            ],
        OutsideSelectSQL =
            string::concatWithDelimiter(
                [ Part ||
                    col(ColNo9, _, _, _) in ColSpecs,
                    Part = OutsideSelectParts:tryGet(ColNo9)
                ],
                ", "),
        GroupByList = [ genSQLExpr(ENV, GE2) || col(_, GE2, aql::group, _) in ColSpecs ],
        SQLResultString =
            string::write(BaseSelect, ", ", OutsideSelectSQL, SQLFrom, "\n  ", string::concatWithDelimiter(LEFTJOINList, "\n  "), SQLWherePart,
                "\nGROUP BY ", string::concatWithDelimiter(GroupByList, ", ")).

% count and sum re-aggregate as SUM over the pre-aggregated value, min/max as MIN/MAX.
% avg, count_distinct and string_agg cannot be computed from per-key partial results.
predicates
    tryDecomposeOutsideAggregate : (dataset, expression, aggregationKind ColAggregation) -> tuple{aggregationKind, expression Param} determ.
clauses
    tryDecomposeOutsideAggregate(DataSet, aggregate(Kind, [Param]), aql::none) = tuple(Kind, Param) :-
        Kind in [count, count_notnull, sum, min, max],
        not(expressionContainsAgregation(Param)),
        % the aggregated expression must be computable from the outside path alone
        not((EntityRefD in getEntityRefsInExpressions([Param]) and _ = DataSet:tryGet(EntityRefD))).

% the highest ancestor of EntityRef that is not in the dataset; its parent is the link entity
predicates
    getOutsideRootRef : (dataset, string* EntityRef) -> string* RootRef determ.
clauses
    getOutsideRootRef(DataSet, EntityRef) = RootRef :-
        EntityRef = [_, _ | _],
        ParentRef = getEntityRefFromPath(EntityRef),
        if _ = DataSet:tryGet(ParentRef) then
            RootRef = EntityRef
        else
            RootRef = getOutsideRootRef(DataSet, ParentRef)
        end if.

% EntityRefs and their ancestors down to the base dataset, with empty alias nodes: these datasets
% only answer tryGet during filter classification and are never rendered
predicates
    insertOutsidePrefixesWithoutAlias : (dataset CombinedSkipDS, dataset BaseDS, string** EntityRefs).
    insertOutsidePrefixWithoutAlias : (dataset CombinedSkipDS, dataset BaseDS, string* EntityRef).

clauses
    insertOutsidePrefixesWithoutAlias(CombinedSkipDS, BaseDS, EntityRefs) :-
        foreach EntityRef in EntityRefs do
            insertOutsidePrefixWithoutAlias(CombinedSkipDS, BaseDS, EntityRef)
        end foreach.

    insertOutsidePrefixWithoutAlias(CombinedSkipDS, BaseDS, EntityRef) :-
        if _ = BaseDS:tryGet(EntityRef) then
            succeed
        elseif EntityRef = [_, _ | _] then
            % the real entity name: the period-entity choice reads it; only the alias is fake
            CombinedSkipDS:set(EntityRef, tuple(entityModel:getReferredEntityNameFromEntityPath(EntityRef), "")),
            insertOutsidePrefixWithoutAlias(CombinedSkipDS, BaseDS, getEntityRefFromPath(EntityRef))
        end if.

%=====================================================================================================
% tryRouteRowConjunct
%
% Where a row-filter conjunct belongs in the single-pass query, mirroring what the separate queries
% did with it through skipNotDeepFiltersOutsideDataSet against their extended datasets:
%    - references all in the base dataset (or none at all): the base WHERE clause - none
%    - references all under one pre-aggregated root: what survives the skip against that path's
%      dataset goes into its derived table - some(tuple(Key, Form)); nothing survives - none
%    - references all on paths no aggregation uses: shallow terms are dropped and deep terms render
%      as the same EXISTS in every separate query, which the base WHERE reproduces - none
%    - anything else has no single-pass equivalent - the predicate fails and the caller falls back
%=====================================================================================================
predicates
    tryRouteRowConjunct : (dataset BaseDS, tuple{string** Key, string* RootRef, dataset CombinedSkipDS}* KeyRouting, expression Conjunct)
        -> optional{tuple{string** Key, expression PushedForm}} determ.
clauses
    tryRouteRowConjunct(BaseDS, KeyRouting, Conjunct) = Result :-
        if containsPeriodFilterTerm(Conjunct) then
            % periodFilterLandsOnBaseOnly has already pinned its conditions to base entities
            Result = core::none
        else
            Refs = getEntityRefsInExpressions([Conjunct]),
            if Refs = [] then
                Result = core::none
            elseif not((RefB in Refs and not(_ = BaseDS:tryGet(RefB)))) then
                Result = core::none
            else
                % all references outside the base - mixing would need base columns inside the derived table
                not((RefM in Refs and _ = BaseDS:tryGet(RefM))),
                RootsRaw =
                    [ RootOfRef ||
                        RefO in Refs,
                        RootOfRef = getOutsideRootRef(BaseDS, RefO)
                    ],
                list::length(RootsRaw) = list::length(Refs),
                [SingleRoot] = list::removeDuplicates(RootsRaw),
                % Aggregations at different depths below one link have different keys but the same
                % root, and each separate query applied this conjunct. Pushing it into whichever
                % derived table matched first would leave the others unfiltered, so fail instead.
                MatchingRouting =
                    [ tuple(KR, DSR) ||
                        tuple(KR, RootR, DSR) in KeyRouting,
                        RootR = SingleRoot
                    ],
                if [tuple(KeyC, CombinedSkipDS)] = MatchingRouting then
                    if PushedForm = tryConvToFilterInDataset(Conjunct, CombinedSkipDS, true) then
                        % below the LEFT JOIN there is no NULL-extended row, so a form that can hold
                        % on one (IS NULL and the like) has no equivalent there
                        isNullRejectingFilter(PushedForm),
                        Result = core::some(tuple(KeyC, PushedForm))
                    else
                        % the separate query for this path dropped it too
                        Result = core::none
                    end if
                elseif MatchingRouting = [] then
                    Result = core::none
                else
                    fail
                end if
            end if
        end if.

% Never TRUE on a row whose columns are all NULL. Comparisons, LIKE and IN are unknown on NULL;
% a conjunction rejects if one member does, a disjunction only if every branch does.
predicates
    isNullRejectingFilter : (expression) determ.
clauses
    isNullRejectingFilter(relation(_, _, _, _)).
    isNullRejectingFilter(like(_, _, _)).
    isNullRejectingFilter(in_(_, _, _)).
    isNullRejectingFilter(not_(isnull(_, _))).
    isNullRejectingFilter(and_(ExpressionList)) :-
        Expression in ExpressionList,
        isNullRejectingFilter(Expression),
        !.
    isNullRejectingFilter(or_(ExpressionList)) :-
        not((Expression in ExpressionList and not(isNullRejectingFilter(Expression)))).

predicates
    containsPeriodFilterTerm : (expression) determ.
clauses
    containsPeriodFilterTerm(Expression) :-
        Found = varM_boolean::new(false),
        traverseExpr(Expression,
            { (E) :-
                if E = periodFilter(_, _, _, _, _, _) then
                    Found:setTrue()
                else
                    fail
                end if
            }),
        Found:isTrue().

% convPeriodFilterToExpressions generates its conditions against the dataset it renders in: with an
% explicit control they land on the control's references, otherwise on the shortest dataset entity
% carrying period attributes. Both must resolve to base entities, or the separate queries would
% have filtered their aggregation rows in a way the single base WHERE cannot.
predicates
    periodFilterLandsOnBaseOnly : (dataset BaseDS, tuple{string** Key, string* RootRef, dataset CombinedSkipDS}* KeyRouting,
        string EnumerateDatesPeriodAttribute, expression* RowConjuncts) determ.
clauses
    periodFilterLandsOnBaseOnly(BaseDS, KeyRouting, EnumerateDatesPeriodAttribute, RowConjuncts) :-
        PeriodControls = setM_redBlack::new(),
        foreach Conjunct in RowConjuncts do
            traverseExpr(Conjunct,
                { (E) :-
                    if E = periodFilter(_, _, _, Control, _, _) then
                        PeriodControls:insert(Control)
                    else
                        fail
                    end if
                })
        end foreach,
        if PeriodControls:isEmpty() then
            succeed
        else
            EnumerateDatesPeriodAttribute = "",
            not(
                (Control1 in PeriodControls and Control1 = periodFilterControl(Items) and Item in Items and Item = expanded(ControlExpr, _) and
                    RefC in getEntityRefsInExpressions([ControlExpr]) and not(_ = BaseDS:tryGet(RefC)))),
            % with no explicit control the conversion picks the shortest dataset entity carrying
            % period attributes; the same entity must win for the base and for every extended
            % dataset, or the separate queries would have filtered differently among themselves
            not((aql::none in PeriodControls and tuple(_, _, CombinedSkipDS1) in KeyRouting and not(samePeriodEntityChosen(BaseDS, CombinedSkipDS1))))
        end if.

predicates
    samePeriodEntityChosen : (dataset BaseDS, dataset CombinedSkipDS) determ.
clauses
    samePeriodEntityChosen(BaseDS, CombinedSkipDS) :-
        if BaseChosen = tryGetChosenPeriodEntityRef(BaseDS) then
            BaseChosen = tryGetChosenPeriodEntityRef(CombinedSkipDS)
        else
            not(_ = tryGetChosenPeriodEntityRef(CombinedSkipDS))
        end if.

% first solution of the selection convPeriodFilterToExpr makes: shortest-first dataset entity
% that carries period attributes
predicates
    tryGetChosenPeriodEntityRef : (dataset) -> string* EntityRef determ.
clauses
    tryGetChosenPeriodEntityRef(DataSet) = EntityRef :-
        tuple(EntityRef, EntityName) = getEntitiesInDataSetShortestFirst_nd(DataSet),
        entityModel:getPeriodAttributes_nd(EntityName, _, _),
        !.

%=====================================================================================================
% genInnerSQLForSubQueriesInGroupingsAndAggregations
%
% Generate Inner SQL for
%    - 'GROUP BY' with Subqueries.
%    - SQL Aggregations with SubQueries
%=====================================================================================================
predicates
    genInnerSQLForSubQueriesInGroupingsAndAggregations : (exprEnvironment, colspec*, expression Filter) -> tuple{string SQLResultString, colNameMap}.
clauses
    genInnerSQLForSubQueriesInGroupingsAndAggregations(ENV, ColSpecs, _Filter) = tuple(SQLResultString, ColNameMap) :-
        IsQueryWithGrouping = if aql::col(_, _, aql::group, _) in Colspecs then true else false end if,
        ENV = env(:Filter = FilterInput, :DataSet = DataSet, :CommonRoot = CommonRoot | Environment),
        %
        if aql::col(_, SomeExpression, aql::group, _) in ColSpecs and not(attrref(_, _) = SomeExpression) and not(asof(_, _) = SomeExpression) and
            not(all(_) = SomeExpression) and not(containedin(_, _, _) = SomeExpression)
            or IsQueryWithGrouping = true and aql::col(_, SomeExpression, SomeAggregation, _) in ColSpecs and SomeAggregation >< aql::group and
            expressionWithAggregationsWithSubQuery(ENV, SomeExpression, DataSet)
        then
            SQLFrom = genSQLFrom(ENV, false),
            SQLWherePart = genSQLWhere(ENV, FilterInput, CommonRoot, "", true),
            InnerExpressionSet = setM_redBlack::new(),
            foreach col(_, Expression, Aggregation, _) in ColSpecs do
                if Aggregation = aql::group then
                    InnerExpressionSet:insert(Expression)
                elseif Expression = value(_) or Expression = parameter(_) then
                    % InnerExpression is not needed
                    succeed
                elseif Expression = aggregate(aql::count, [attrRef(AttrRef, _) | _]) and "*" = getAttributeNameFromPath(AttrRef) then
                    % InnerSQL is not needed for count(*)
                    succeed
                else
                    insertExpressionsWithAggregationsOrNestedQueries(Env, Expression, InnerExpressionSet, DataSet, isNotNested)
                end if
            end foreach,
            %
            NewColCounter = varM_integer::new(-2000),
            ColSpecsForInnerQuery =
                [ col(NewColNo, E, aql::none, aql::none) ||
                    col(NewColNo, E, _, _) in ColSpecs,
                    not((col(ColNo1, E, _, _) in ColSpecs and ColNo1 < NewColNo)),
                    InnerExpressionSet:contains(E)
                    or
                    E in InnerExpressionSet,
                    not(col(_, E, _, _) in ColSpecs),
                    NewColNo = NewColCounter:dec()
                ],
            %
            tuple(SelectExpressionsForInnerSQL, InnerColNameMap) = genSQLSelectList(ENV, ColSpecsForInnerQuery),
            %
            UniqueGroupColspecs =
                [ col(N, E, aql::group, S) ||
                    col(N, E, aql::group, S) in ColSpecs,
                    if col(N, E, aql::group, S) in ColSpecsForInnerQuery then
                    end if
                ],
            GroupingExpressions =
                [ g(E, InnerGroupName) ||
                    col(ColNo, E, _, _) in UniqueGroupColspecs,
                    InnerGroupName = InnerColNameMap:tryGet(ColNo)
                ],
            InnerGroupColNames = [ InnerGroupName || g(_, InnerGroupName) in GroupingExpressions ],
            GroupByStr =
                if InnerGroupColNames = [] then "" else string::concat("\nGROUP BY ", string::concatWithDelimiter(InnerGroupColNames, ", ")) end if,
            %
            ENVWithGrouping = env(:GroupingExpressions = GroupingExpressions | Environment),
            %
            ColNameMap = mapM_redBlack::new(),
            SelectExpressionsForOutherSQL =
                string::concatWithDelimiter(
                    [ SQLPart ||
                        col(ColNo, Expression, Aggregation, _) in ColSpecs,
                        if Expression = aggregate(aql::count, [attrRef(AttrRef, _) | _]) and "*" = getAttributeNameFromPath(AttrRef) then
                            ColAlias = getNewColAliasType(i),
                            SQLPart = string::concat("count(*)", " AS ", ColAlias)
                        elseif InnerColAlias = InnerColNameMap:tryGet(ColNo) then
                            ColAlias = InnerColAlias,
                            SQLPart = ColAlias
                        else
                            ConvertedExpression = getExpressionFromInnerCols(Expression, ColSpecsForInnerQuery, InnerColNameMap),
                            ExprStr = genSQLExpr(ENVWithGrouping, ConvertedExpression),
                            ExprStr1 =
                                if Aggregation >< aql::none and Aggregation >< aql::group then
                                    getAggregationStr(Aggregation, 1, [EXPRSTR])
                                else
                                    ExprStr
                                end if,
                            ColAlias = getNewColAliasExp(ConvertedExpression, ENV),
                            SQLPart = string::concat(ExprStr1, " AS ", ColAlias)
                        end if,
                        ColNameMap:set(ColNo, ColAlias)
                    ],
                    ", "),
            %
            SQLResultString =
                if sqlServerType = oracle and SQLFrom = "" then
                    string::write(SelectExpressionsForOutherSQL, "\nFROM\n( SELECT ", SelectExpressionsForInnerSQL, " FROM DUAL ", SQLWherePart,
                        ") ", getNewTableAlias(), GroupByStr)
                else
                    string::write(SelectExpressionsForOutherSQL, "\nFROM\n( SELECT ", SelectExpressionsForInnerSQL, SQLFrom, SQLWherePart, ") ",
                        getNewTableAlias(), GroupByStr)
                end if
        elseif DataSet:isEmpty and IsQueryWithGrouping = false and aql::col(_, SomeExpression, SomeAggregation, _) in ColSpecs and
            expressionWithAggregationsWithSubQuery(Env, SomeExpression, DataSet)
        then
            NewColCounter = varM_integer::new(-2000),
            ColNameMap = mapM_redBlack::new(),
            %
            SQLResultString =
                string::concatWithDelimiter(
                    [ string::concat(SQLPart, " AS ", ColAlias) ||
                        col(ColNo, Expression, Aggregation, _) in ColSpecs,
                        %
                        if Expression = aggregate(aql::count, [attrRef(AttrRef, _) | _]) and "*" = getAttributeNameFromPath(AttrRef) then
                            SQLPart = "count(*)",
                            ExprForColAlias = value(i(0))
                        elseif expressionWithAggregationsWithSubQuery(Env, Expression, DataSet) then
                            NestedDataSet = DataSet:clone(),
                            if expressionContainsRefsOutsideDataset(Expression, DataSet) then
                                foreach
                                    AttrRef = extractAttributeRefsFromExpression_nd(Expression, include_Aggregation) and
                                    NewEntityRef = getEntityRefFromPath(AttrRef)
                                do
                                    insertEntityRefRecursive(NestedDataSet, NewEntityRef)
                                end foreach
                            end if,
                            if CommonRoot = "" and tuple([QueryCommonRoot], _) in NestedDataSet then
                            else
                                QueryCommonRoot = CommonRoot
                            end if,
                            NestedENV = env(:DataSet = NestedDataSet | Environment),
                            SQLFrom = genSQLFrom(NestedENV, false),
                            SQLWherePart = genSQLWhere(NestedENV, FilterInput, QueryCommonRoot, "", true),
                            InnerExpressionSet = setM_redBlack::new(),
                            insertExpressionsWithAggregationsOrNestedQueries(NestedENV, Expression, InnerExpressionSet, NestedDataSet, isNotNested),
                            ColSpecsForInnerQuery =
                                [ col(NewColNo, E, aql::none, aql::none) ||
                                    E in InnerExpressionSet,
                                    NewColNo = NewColCounter:dec()
                                ],
                            tuple(SelectExpressionsForInnerSQL, InnerColNameMap) = genSQLSelectList(NestedENV, ColSpecsForInnerQuery),
                            ConvertedExpression = getExpressionFromInnerCols(Expression, ColSpecsForInnerQuery, InnerColNameMap),
                            ExprStr = genSQLExpr(NestedEnv, ConvertedExpression),
                            ExprStr1 = if Aggregation >< aql::none then getAggregationStr(Aggregation, 1, [EXPRSTR]) else ExprStr end if,
                            SQLPart =
                                string::write("( SELECT ", ExprStr1, "\nFROM\n( SELECT ", SelectExpressionsForInnerSQL, SQLFrom, SQLWherePart, ") ",
                                    getNewTableAlias(), ") "),
                            ExprForColAlias = ConvertedExpression
                        else
                            SQLPart = genSQLExpr(ENV, Expression),
                            ExprForColAlias = Expression
                        end if,
                        ColAlias = getNewColAliasExp(ExprForColAlias, ENV),
                        ColNameMap:set(ColNo, ColAlias)
                    ],
                    ", ")
        else
            % Simple Group By SQL without complex Inner Expressions or subqueries.
            SQLFrom0 = genSQLFrom(ENV, false),
            SQLWherePart = genSQLWhere(ENV, FilterInput, CommonRoot, "", true),
            GroupingExpressions = [ g(E, "") || aql::col(_, E, aql::group, _) in ColSpecs ],
            % An aggregate over a path outside an empty dataset becomes a scalar subquery of its own,
            % and the same one written in two columns is generated - and executed - twice. Compute
            % each once in the FROM instead: sum(a), sum(b), sum(a)-sum(b) goes from four passes over
            % the data to two.
            tuple(ColSpecs1, SharedAggregateFrom) = hoistSharedAggregates(ENV, ColSpecs, SQLFrom0),
            SQLFrom = if SharedAggregateFrom = "" then SQLFrom0 else SharedAggregateFrom end if,
            tuple(SQLExpr, ColNameMap) = genSQLSelectList(env(:GroupingExpressions = GroupingExpressions | Environment), ColSpecs1),
            L = [ genSQLExpr(ENV, Expression) || col(_, Expression, aql::group, _) in ColSpecs ],
            SQLGroup = if L = [] then "" else string::concat("\nGROUP BY ", string::concatWithDelimiter(L, ", ")) end if,
            SQLResultString =
                if sqlServerType = oracle and SQLFrom = "" then
                    string::write(SQLExpr, " FROM DUAL ", SQLWherePart, SQLGroup)
                else
                    string::write(SQLExpr, SQLFrom, SQLWherePart, SQLGroup)
                end if
        end if.

predicates
    genSQLSelectList : (exprEnvironment, colSpec*) -> tuple{string SQLString, colNameMap}.
clauses
    genSQLSelectList(ENV, ColSpecs) = tuple(SQLResult, ColNameMap) :-
        ENV = env(:DataSet = DataSet | _),
        ColNameMap = mapM_redBlack::new(),
        SQLResult =
            string::concatWithDelimiter(
                [ string::concat(ArgStr, " AS ", ColAlias) ||
                    col(ColNo, Expression, _, _) in ColSpecs,
                    ColAlias = getNewColAliasExp(Expression, ENV),
                    ColNameMap:set(ColNo, ColAlias),
                    if Expression = aql::aggregate(Aggregation, Params) and not(expressionContainsRefsOutsideDataset(Expression, DataSet)) then
                        ParamsAsStrList = [ genSQLExpr(ENV, E) || E in Params ],
                        ArgStr = getAggregationStr(Aggregation, list::length(Params), ParamsAsStrList)
                    else
                        ArgStr = genSQLExpr(ENV, Expression)
                    end if
                ],
                ", ").

%=====================================================================================================
% Utility predicates for the Select statement generations
%=====================================================================================================
predicates
    colSpecsWithMultipleAgregationAndOutsideDataSet : (colSpec* ColSpecs, dataSet) determ.
clauses
    colSpecsWithMultipleAgregationAndOutsideDataSet(ColSpecs, DataSet) :-
        Aggregation = setM_redBlack::new(),
        AggregationOfAttributesOutsideDataSet = varM_boolean::new(false),
        foreach aql::col(_, E, A, _) in ColSpecs and A >< aql::group do
            traverseExpr(E,
                { (Exp) :-
                    if Exp = aggregate(Kind, _) then
                        % Note Min, Max, Count_distinc does not change values if rows are duplicated...
                        if Kind in [sum, avg, count, count_notnull, string_agg] then
                            Aggregation:insert(Exp),
                            if expressionContainsRefsOutsideDataset(Exp, DataSet) then
                                AggregationOfAttributesOutsideDataSet:setTrue()
                            end if
                        end if
                    else
                        fail
                    end if
                })
        end foreach,
        AggregationOfAttributesOutsideDataSet:isTrue(),
        list::length(Aggregation:aslist) > 1.

predicates
    expressionWithNestedAggregationsOutsideDataset : (expression, dataSet) determ.
clauses
    expressionWithNestedAggregationsOutsideDataset(Expression, DataSet) :-
        Aggregation = setM_redBlack::new(),
        AggregationOfAttributesOutsideDataSet = varM_boolean::new(false),
        traverseExpr(Expression,
            { (E) :-
                if E = aggregate(Kind, _) then
                    % Note Min, Max, Count_distinc does not change values if rows are duplicated...
                    if Kind in [sum, avg, count, count_notnull, string_agg] then
                        Aggregation:insert(E),
                        if expressionContainsRefsOutsideDataset(E, DataSet) then
                            AggregationOfAttributesOutsideDataSet:setTrue()
                        end if
                    end if
                else
                    fail
                end if
            }),
        AggregationOfAttributesOutsideDataSet:isTrue(),
        list::length(Aggregation:aslist) > 1.

%
predicates
    insertExpressionWithNestedAggregationsOutsideDataset : (expression, setM{expression}, dataset).
clauses
    insertExpressionWithNestedAggregationsOutsideDataset(Expression, InnerExpressionSet, Dataset) :-
        traverseExpr(Expression,
            { (E) :-
                if E = aggregate(_, _) or not(expressionWithNestedAggregationsOutsideDataset(Expression, DataSet)) then
                    InnerExpressionSet:insert(E)
                else
                    fail
                end if
            }).

predicates
    expressionWithAggregationsWithSubQuery : (exprEnvironment, expression, dataSet) determ.
clauses
    expressionWithAggregationsWithSubQuery(Env, Expression, DataSet) :-
        ExpressionContainsAggregationsWithSubQuery = varM_boolean::new(false),
        traverseExpressionWithAggregationsWithSubQuery(Env, Expression, DataSet, isNotNested, ExpressionContainsAggregationsWithSubQuery),
        ExpressionContainsAggregationsWithSubQuery:isTrue().

% Insert Attribute references and subagregation in inner SQL
domains
    isNested = isNested; isNotNested.

predicates
    traverseExpressionWithAggregationsWithSubQuery : (exprEnvironment, expression, dataSet, isNested IsNested, varM_boolean).
clauses
    traverseExpressionWithAggregationsWithSubQuery(Env, Expression, DataSet, IsNested, ExpressionContainsAggregationsWithSubQuery) :-
        traverseExpr(Expression,
            { (E) :-
                if E = aggregate(_, Expressions) then
                    if IsNested = isNested then
                        serviceException::userError("It is not possible to do Aggregations inside other agregations")
                    else
                        foreach E1 in Expressions do
                            traverseExpressionWithAggregationsWithSubQuery(Env, E1, DataSet, isNested, ExpressionContainsAggregationsWithSubQuery)
                        end foreach
                    end if
                elseif E = if_then_else(C, _, _) and expressionContainsRefsOutsideDataset(C, DataSet) then
                    if IsNested = isNested then
                        ExpressionContainsAggregationsWithSubQuery:setTrue()
                    else
                        traverseExpressionWithAggregationsWithSubQuery(Env, C, DataSet, isNested, ExpressionContainsAggregationsWithSubQuery)
                    end if
                elseif E = setTimeZoneForInnerOperations(SubExpression, TZNew) and Env = env( | Environment) and
                    Env1 = env(:TimeZone = TZNew | Environment)
                then
                    if IsNested = isNested then
                        ExpressionContainsAggregationsWithSubQuery:setTrue()
                    else
                        traverseExpressionWithAggregationsWithSubQuery(Env1, SubExpression, DataSet, isNested,
                            ExpressionContainsAggregationsWithSubQuery)
                    end if
                elseif (E = timepart(_, _) or E = calendarPeriods(_, _, _)) and Env = env(:TimeZone = TZName | Environment) and
                    dbZoneID >< timeZones::getTimeZoneIdFromIANNAName(TZName)
                then
                    if IsNested = isNested then
                        ExpressionContainsAggregationsWithSubQuery:setTrue()
                    else
                        traverseExpressionWithAggregationsWithSubQuery(Env, E, DataSet, isNested, ExpressionContainsAggregationsWithSubQuery)
                    end if
                else
                    fail
                end if
            }).

predicates
    insertExpressionsWithAggregationsOrNestedQueries : (exprEnvironment, expression, setM{expression}, dataset, isNested).
clauses
    insertExpressionsWithAggregationsOrNestedQueries(Env, Expression, InnerExpressionSet, Dataset, IsNested) :-
        traverseExpr(Expression,
            { (E) :-
                if E = attrRef(AttrRef, _) and EntityRef = getEntityRefFromPath(AttrRef) and _ = DataSet:tryGet(EntityRef) then
                    InnerExpressionSet:insert(E)
                elseif E = aggregate(_, [SubExpression | _]) then
                    if IsNested = isNotNested then
                        insertExpressionsWithAggregationsOrNestedQueries(Env, SubExpression, InnerExpressionSet, DataSet, isNested)
                    else
                        InnerExpressionSet:insert(E)
                    end if
                elseif E = if_then_else(C, _, _) and IsNested = isNested and expressionContainsRefsOutsideDataset(C, DataSet) then
                    InnerExpressionSet:insert(E)
                elseif E = setTimeZoneForInnerOperations(SubExpression, TZNew) and Env = env( | Environment) and
                    Env1 = env(:TimeZone = TZNew | Environment)
                then
                    insertExpressionsWithAggregationsOrNestedQueries(Env1, SubExpression, InnerExpressionSet, DataSet, IsNested)
                elseif (E = timepart(_, _) or E = calendarPeriods(_, _, _)) and Env = env(:TimeZone = TZName | Environment) and
                    dbZoneID >< timeZones::getTimeZoneIdFromIANNAName(TZName)
                then
                    InnerExpressionSet:insert(E)
                else
                    fail
                end if
            }).

% If part of the Expression if found in a colloumn for the Inner SQL use this
class predicates
    getExpressionFromInnerCols : (expression, colSpec*, colNameMap) -> expression.
clauses
    getExpressionFromInnerCols(Expression, ColSpecsForInnerQuery, InnerColNameMap) = ConvertedExpression :-
        ConvertedExpression =
            convExpr(Expression,
                { (E) = Result :-
                    if col(NewColNo, E, _, _) in ColSpecsForInnerQuery then
                        Alias = InnerColNameMap:get(NewColNo),
                        Result = colAlias(Alias)
                    else
                        fail
                    end if
                }).

% Aggregates that appear in more than one column, rendered once each into the FROM clause and
% referenced by alias afterwards. Only for an empty dataset, where such an aggregate is an
% uncorrelated scalar subquery and so can be evaluated on its own; with a dataset it may depend on
% the surrounding row and cannot be lifted out. Each derived table is named once in the FROM, so it
% is evaluated once - unlike a CTE named twice, which SQL Server is free to run again.
predicates
    hoistSharedAggregates : (exprEnvironment, colSpec* ColSpecs, string SQLFrom) -> tuple{colSpec* RewrittenColSpecs, string SharedAggregateFrom}.
clauses
    hoistSharedAggregates(ENV, ColSpecs, SQLFrom) = Result :-
        ENV = env(:DataSet = DataSet | _),
        if DataSet:isEmpty() and SQLFrom = "" and sqlServerType <> oracle then
            Occurrences = mapM_redBlack::new(),
            foreach col(_, Expression, _, _) in ColSpecs do
                traverseExpr(Expression,
                    { (E) :-
                        if E = aggregate(_, _) then
                            Occurrences:set(E, 1 + (Occurrences:tryGet(E) otherwise 0))
                        else
                            fail
                        end if
                    })
            end foreach,
            SharedAggregates =
                [ E1 ||
                    tuple(E1, Count) in Occurrences,
                    Count > 1
                ],
            if SharedAggregates = [] then
                Result = tuple(ColSpecs, "")
            else
                HoistedColSpecs =
                    [ col(NewColNo, E2, aql::none, aql::none) ||
                        E2 in SharedAggregates,
                        NewColNo = getNewSharedAggregateColNo()
                    ],
                HoistedColNameMap = mapM_redBlack::new(),
                DerivedTables =
                    [ DerivedTable ||
                        col(ColNo3, E3, _, _) in HoistedColSpecs,
                        Alias3 = getNewColAliasExp(E3, ENV),
                        HoistedColNameMap:set(ColNo3, Alias3),
                        DerivedTable = string::write("(SELECT ", genSQLExpr(ENV, E3), " AS ", Alias3, ") ", getNewTableAlias())
                    ],
                RewrittenColSpecs =
                    [ col(ColNo4, getExpressionFromInnerCols(E4, HoistedColSpecs, HoistedColNameMap), A4, S4) || col(ColNo4, E4, A4, S4) in ColSpecs ],
                Result = tuple(RewrittenColSpecs, string::concat("\nFROM\n  ", string::concatWithDelimiter(DerivedTables, "\n  CROSS JOIN ")))
            end if
        else
            Result = tuple(ColSpecs, "")
        end if.

facts
    sharedAggregateColNo : integer := -3000.

predicates
    getNewSharedAggregateColNo : () -> integer.
clauses
    getNewSharedAggregateColNo() = sharedAggregateColNo :-
        sharedAggregateColNo := sharedAggregateColNo - 1.

% Join the separate Results in Outher Joins
predicates
    genOuterJoins : (tuple{string SQL, colNameMap}, tuple{string SQL, colNameMap}*) -> tuple{string SQLResultString, colNameMap}.
clauses
    genOuterJoins(Result, []) = Result.
    genOuterJoins(tuple(FirstSQL, FirstColNameMap), [tuple(SecondSQL, SecondColNameMap) | Rest]) = Result :-
        FirstTableAlias = getNewTableAlias(),
        SecondTableAlias = getNewTableAlias(),
        JoinCols =
            [ ColNo ||
                ColNo = FirstColNameMap:getKey_nd(),
                _ = SecondColNameMap:tryGet(ColNo)
            ],
        IsNULLFunc = if sqlServerType = oracle then "NVL(" elseif sqlServerType = postgreSql then "coalesce(" else "isnull(" end if,
        JoinSelects =
            [ tuple(
                    string::write(IsNULLFunc, FirstTableAlias, '.', FirstColAlias, ", ", SecondTableAlias, '.', SecondColAlias, ") AS ",
                        FirstColAlias),
                    ColNo, FirstColAlias)
            ||
                ColNo in JoinCols,
                FirstColAlias = FirstColNameMap:get(ColNo),
                SecondColAlias = SecondColNameMap:get(ColNo)
            ],
        OtherSelects =
            [ tuple(ColAlias, ColNo, COlAlias) ||
                tuple(ColNo, ColAlias) in FirstColNameMap,
                not(_ = SecondColNameMap:tryGet(ColNo))
                or
                tuple(ColNo, ColAlias) in SecondColNameMap,
                not(_ = FirstColNameMap:tryGet(ColNo))
            ],
        FullSelectList = list::append(JoinSelects, OtherSelects),
        ColNameMap = mapM_redBlack::new(),
        foreach tuple(_, ColNo, ColAlias) in FullSelectList do
            ColNameMap:set(ColNo, ColAlias)
        end foreach,
        Selectstring = string::concatWithDelimiter([ SQL || tuple(SQL, _, _) in FullSelectList ], ", "),
        %
        JOINS =
            [ string::write("(", FirstTableAlias, '.', FirstColAlias, '=', SecondTableAlias, '.', SecondColAlias, " OR ", FirstTableAlias, '.',
                    FirstColAlias, " IS NULL AND ", SecondTableAlias, '.', SecondColAlias, " is NULL)")
            ||
                ColNo in JoinCols,
                FirstColAlias = FirstColNameMap:get(ColNo),
                SecondColAlias = SecondColNameMap:get(ColNo)
            ],
        JOINSTR = string::concatWithDelimiter(JOINS, "\n  AND "),
        %
        INNERSQL =
            string::write(Selectstring, " FROM\n(\nSELECT ", FirstSQL, "\n) ", FirstTableAlias, "\nFULL OUTER JOIN\n(\nSELECT ", SecondSQL, "\n) ",
                SecondTableAlias, " ON ", JOINSTR),
        Result = genOuterJoins(tuple(INNERSQL, ColNameMap), Rest).

%=====================================================================================================
% FROM
%   issueview T1
%   LEFT JOIN enumIssueStatus T2 ON T1.issuestatusid=T2.id
%   LEFT JOIN products T3 ON T1.productid=T3.id
%=====================================================================================================
predicates
    genSQLFrom : (exprEnvironment, boolean UssageInExists) -> string Result.
clauses
    genSQLFrom(ENV, UssageInExists) = Result :-
        ENV = env(:DataSet = DataSet, :NoLock = NoLock, :Filter = Filter | _),
        DataSetList = [ X || X in DataSet ],
        if DataSetList = [] then
            Result = ""
        else
            DataSetGroups = splitIntoDatasetGroups(DataSetList),
            DataSetGroupsJOINS =
                [ SingleGroupJoins ||
                    tuple(Root, Childs) in DataSetGroups,
                    Root == tuple(_, tuple(RootEntityName, RootTableAlias)),
                    SystemVersionedPart =
                        if Entity = entityModel:tryGetEntity(RootEntityName) and Entity:isSystemVersioned = true then
                            genSystemVersionedPart(Filter)
                        else
                            ""
                        end if,
                    tuple(RootTableName, IsFunc) = genTableRefORFunctionCall(ENV, [RootEntityName], RootEntityName),
                    NoLockStr = if NoLock = true and sqlServerType = ms_sql and IsFunc = false then " WITH (NOLOCK)" else "" end if,
                    JOINLIST =
                        [ genSQLJoins(ENV, EntityRef, EntityName, TableAlias, NoLock, UssageInExists) ||
                            tuple(EntityRef, tuple(EntityName, TableAlias)) in Childs
                        ],
                    Newline = if JOINLIST = [] then "" else "\n  " end if,
                    SingleGroupJoins =
                        string::write(RootTableName, " ", SystemVersionedPart, RootTableAlias, NoLockStr, Newline,
                            string::concatWithDelimiter(JOINLIST, "\n  "))
                ],
            Result = string::write("\nFROM\n  ", string::concatWithDelimiter(DataSetGroupsJOINS, ",\n  "))
        end if.

class predicates
    genSystemVersionedPart : (expression Filter) -> string SystemVersionedPart.
clauses
    genSystemVersionedPart(and_(L)) = SystemVersionedPart :-
        asof(_, value(list([datetime(DT)]))) in L,
        !,
        SystemVersionedPart = string::format(" FOR SYSTEM_TIME AS OF '%s' ", iso8601::formatAsISO8601DateTime(DT)).
    genSystemVersionedPart(and_(L)) = " FOR SYSTEM_TIME ALL " :-
        all(_) in L,
        !.
    genSystemVersionedPart(and_(L)) = SystemVersionedPart :-
        containedin(_, value(list([datetime(FROM)])), value(list([datetime(TO)]))) in L,
        !,
        SystemVersionedPart =
            string::format(" FOR SYSTEM_TIME CONTAINED IN('%s', '%s') ", iso8601::formatAsISO8601DateTime(From), iso8601::formatAsISO8601DateTime(To)).
    genSystemVersionedPart(_) = "".

domains
    dataSetElem = tuple{string* EntityRef, dataSetNode}.

class predicates
    splitIntoDatasetGroups : (dataSetElem* DatasetList) -> tuple{dataSetElem Root, dataSetElem* Childs}*.
    splitIntoDependantDatasetGroups : (string* EntityRef, dataSetElem* Dataset) -> tuple{dataSetElem* Childs, dataSetElem* NotChilds}.
    isDependant : (X*, X*) determ.

clauses
    splitIntoDatasetGroups([]) = [] :-
        !.
    splitIntoDatasetGroups(DatasetList) = [tuple(First, Childs) | RestDataSetGroups] :-
        Sorted = list::sort(DatasetList),
        [First | Rest] == Sorted,
        First == tuple(EntityRef, _),
        tuple(Childs, NotChilds) = splitIntoDependantDatasetGroups(EntityRef, Rest),
        RestDataSetGroups = splitIntoDatasetGroups(NotChilds).

    splitIntoDependantDatasetGroups(_, []) = tuple([], []) :-
        !.
    splitIntoDependantDatasetGroups(GroupStartEntityRef, [First | RestDataSet]) = tuple([First | InputChildFromRest], InputNotChildFromRest) :-
        First == tuple(EntityRef, _),
        isDependant(GroupStartEntityRef, EntityRef),
        !,
        tuple(InputChildFromRest, InputNotChildFromRest) = splitIntoDependantDatasetGroups(GroupStartEntityRef, RestDataSet).
    splitIntoDependantDatasetGroups(GroupStartEntityRef, [First | RestDataSet]) = tuple(InputChildFromRest, [First | InputNotChildFromRest]) :-
        tuple(InputChildFromRest, InputNotChildFromRest) = splitIntoDependantDatasetGroups(GroupStartEntityRef, RestDataSet).

    isDependant([], _).
    isDependant([X | L1], [X | L2]) :-
        isDependant(L1, L2).

predicates
    genSQLJoins : (exprEnvironment, string* EntityRef, string EntityName, string TableAlias, boolean NoLock, boolean UssageInExists) -> string Result.
clauses
    genSQLJoins(ENV, EntityRef, EntityName, TableAlias, NoLock, UssageInExists) = Result :-
        ENV = env(:DataSet = DataSet | _),
        ParentEntityRef = dropLastListElem(EntityRef),
        ParentEntityName = entityModel:getReferredEntityNameFromEntityPath(ParentEntityRef),
        ParentAttributeName = getAttributeNameFromPath(EntityRef),
        ParentAttribute = entityModel:getAttribute(ParentEntityName, ParentAttributeName),
        tuple(_, ParentTableAlias) = DataSet:get(ParentEntityRef),
        JOINTYPE = if UssageInExists = true or isReferentialIntegrityJoin(EntityRef) then "INNER" else "LEFT" end if,
        Entity = entityModel:getEntity(EntityName),
        tuple(EntitySQLStr, IsFunc) = genTableRefORFunctionCall(ENV, EntityRef, EntityName),
        NoLockStr = if NoLock = true and sqlServerType = ms_sql and IsFunc = false then " WITH (NOLOCK)" else "" end if,
        if JOINLIST = ParentAttribute:multiColJoin and JOINLIST >< [] then
        else
            DestAttribute = entityModel:getAttribute(EntityName, Entity:keyAttributeName),
            JOINLIST = [join(ParentAttribute:sqlCol, DestAttribute:sqlCol)]
        end if,
        JOINS = [ string::format("%.\"%\"=%.\"%\"", ParentTableAlias, ParentSQLCol, TableAlias, SQLCol) || join(ParentSQLCol, SQLCol) in JOINLIST ],
        JOINSSTR = string::concatWithDelimiter(JOINS, "\n  AND "),
        Result = string::write(JOINTYPE, " JOIN ", EntitySQLStr, " ", TableAlias, NoLockStr, " ON ", JOINSSTR).

predicates
    isReferentialIntegrityJoin : (string* EntityRef) determ.
clauses
    isReferentialIntegrityJoin([]) :-
        !.
    isReferentialIntegrityJoin([_]) :-
        !.
    isReferentialIntegrityJoin([EntityName, AttributeName | Rest]) :-
        Attribute = entityModel:getAttribute(EntityName, AttributeName),
        Attribute:isNullable = false,
        Attribute:targetRowDoesAlwaysExists = true,
        Attribute:estimatedNoOfRowsForLink = 1,
        tuple(DestEntity, _) = entityModel:tryGetReferEntity(EntityName, AttributeName),
        isReferentialIntegrityJoin([DestEntity | Rest]).

predicates
    genTableRefORFunctionCall : (exprEnvironment, string* EntityRef, string EntityName) -> tuple{string Result, boolean IsFunc}.
clauses
    genTableRefORFunctionCall(ENV, EntityRef, EntityName) = tuple(Result, Entity:isFunc) :-
        Entity = entityModel:getEntity(EntityName),
        if Entity:isFunc = true then
            Attributes = Entity:attributes,
            ArgumentAttributes =
                [ tuple(Attribute:order, Attribute) ||
                    tuple(_, Attribute) in Attributes,
                    Attribute:isInput = true
                ],
            SortedArgumentAttributes = list::sort(ArgumentAttributes),
            ENV = env(:FunctionArgumentsMAP = FunctionArgumentsMAP | _),
            ArgumentValues =
                [ ValueAsString ||
                    tuple(_, Attribute) in SortedArgumentAttributes,
                    AttributeRef = list::append(EntityRef, [Attribute:name]),
                    ExpressionValue =
                        if Value = FunctionArgumentsMAP:tryGet(AttributeRef) then
                            Value
                        elseif Attribute:name = "@UserID" then
                            value(i(userID))
                        else
                            serviceException::userError(string::write("Function argument missing in filter: ", AttributeRef, "Entity: ", EntityName))
                        end if,
                    ValueAsString = genSQLExpr(ENV, ExpressionValue)
                ],
            FormatStr = if sqlServerType = oracle then "TABLE (\"%\"(%))" else "\"%\"(%)" end if,
            Result = string::format(FormatStr, Entity:sqlTable, string::concatWithDelimiter(ArgumentValues, ", "))
        else
            % HACK to support Simulation for PDC Aviation
            if sqlServerType = oracle and Entity:sqlTable = "_EnumerateDates" then
                Result = "EnumerateDates"
            else
                Result = string::concat("\"", Entity:sqlTable, "\"")
            end if
        end if.

%=====================================================================================================
% WHERE
%   T3.name = 'FlightOps' AND
%   T2.val <> 'Closed'
%=====================================================================================================
predicates
    genSQLWhere : (exprEnvironment, expression Filter, string CommonRoot, string ExtraConditions, boolean SkipOnlyDeepFiltering) -> string WherePart.
clauses
    genSQLWhere(ENV, FilterInput, CommonRoot, ExtraConditions, SkipOnlyDeepFiltering) = Result :-
        ENV = env(:DataSet = DataSet, :IsInsideFilter = IsInsideFilter | Environment),
        if IsInsideFilter = true then
            Filter = FilterInput,
            InsideFilterENV = ENV
        else
            FilterWithFullPath = expandFiltersToFullPathForSubQuery(ENV, CommonRoot, FilterInput),
            if SkipOnlyDeepFiltering = true then
                FilterSkippedOnly = skipNotDeepFiltersOutsideDataSet(DataSet, FilterWithFullPath),
                FilterSkipped = convPeriodFilterToExpressions(ENV, FilterSkippedOnly)
            else
                FilterSkipped = skipFiltersOutsideDataSet(DataSet, FilterWithFullPath)
            end if,
            InsideFilterENV = env(:IsInsideFilter = true | Environment),
            Filter = makeReferencesOutsideDatasetExplicit(InsideFilterENV, FilterSkipped)
        end if,
        Result = genSQLWhereInner(InsideFilterENV, Filter, ExtraConditions).

predicates
    genSQLWhereInner : (exprEnvironment, expression Filter, string ExtraConditions) -> string WherePart.
clauses
    genSQLWhereInner(ENV, WhereFilter, ExtraConditions) = WherePart :-
        ENV = env(:DataSet = DataSet | _),
        if DataSet:isEmpty() then
            WherePart = ""
        else
            WhereExprStr = genSQLExpr(ENV, WhereFilter),
            WhereFilterStr =
                if WhereExprStr = "" or WhereExprStr = "1=1" then
                    ExtraConditions
                elseif ExtraConditions = "" then
                    WhereExprStr
                else
                    string::concat(
                        if WhereFilter = or_(_) then
                            string::concat("(", WhereExprStr, ")")
                        else
                            WhereExprStr
                        end if,
                        "\n  AND ", ExtraConditions)
                end if,
            WherePart = if WhereFilterStr = "" or WhereFilterStr = "1=1" then "" else string::concat("\nWHERE\n  ", WhereFilterStr) end if
        end if.

% A condition over an aggregate is a condition on the grouped result, not on a row, so it cannot be
% part of the WHERE clause the rows are selected by. It is split off here and applied by
% genSQLFilterOnAggregates to the query as a whole.
class predicates
    splitFilterIntoRowAndAggregateParts : (expression Filter) -> tuple{expression RowFilter, expression AggregateFilter}.
clauses
    splitFilterIntoRowAndAggregateParts(and_(ANDList)) = tuple(and_(RowFilter), and_(AggregateFilter)) :-
        !,
        RowFilter =
            [ E ||
                E in ANDList,
                not(expressionContainsAgregation(E))
            ],
        AggregateFilter =
            [ E ||
                E in ANDList,
                expressionContainsAgregation(E)
            ].

    splitFilterIntoRowAndAggregateParts(Filter) = tuple(aql::null, Filter) :-
        expressionContainsAgregation(Filter),
        !.
    splitFilterIntoRowAndAggregateParts(FilterInput) = tuple(FilterInput, aql::null).

% The outermost aggregates of an expression; an aggregate's own arguments are not searched.
class predicates
    getAggregatesInExpression : (expression) -> expression*.
clauses
    getAggregatesInExpression(Expression) = Result :-
        AggregateSet = setM_redBlack::new(),
        traverseExpr(Expression,
            { (E) :-
                if E = aggregate(_, _) then
                    AggregateSet:insert(E)
                else
                    fail
                end if
            }),
        Result = [ E || E in AggregateSet ].

class predicates
    expressionContainsAgregation : (expression) determ.
clauses
    expressionContainsAgregation(Expression) :-
        ExpressionContainsAggregations = varM_boolean::new(false),
        traverseExpr(Expression,
            { (E) :-
                if E = aggregate(_, _) then
                    ExpressionContainsAggregations:setTrue()
                else
                    fail
                end if
            }),
        ExpressionContainsAggregations:isTrue().

%=====================================================================================================
% (ORDER BY)--> v_4 DESC, v_1 DESC
%=====================================================================================================
predicates
    genSQLOrderByList : (exprEnvironment, colSpec*, colNameMap) -> string SQL.
clauses
    genSQLOrderByList(ENV, ColSpecs, ColNameMap) = Result :-
        L = [ tuple(ColOrderNo, ColNo, E, SortDesc) || col(ColNo, E, _, sortSpec(ColOrderNo, SortDesc, _)) in Colspecs ],
        LStr =
            [ ColResult ||
                tuple(_, ColNo, E, SortDesc) in list::sort(L),
                if ExpTxt = ColNameMap:tryGet(ColNo) then
                else
                    ExpTxt = genSQLExpr(ENV, E)
                end if,
                ColResult = if SortDesc = true then string::concat(ExpTxt, " DESC") else ExpTxt end if
            ],
        Result = string::concatWithDelimiter(LStr, ", ").

%=====================================================================================================
% Generate SQL for Expressions
%=====================================================================================================
predicates
    genSQLExpr : (exprEnvironment, expression) -> string Result.
clauses
    % --------- Start of Value Producing Expressions
    genSQLExpr(env(:Dataset = Dataset | _), attrRef(AttributeRef, AccessKind)) = genSQLAttrRef(Dataset, AttributeRef, AccessKind).
    genSQLExpr(_, value(Val)) = genSQLValue(Val).
    genSQLExpr(_, parameter(ParamNo)) =
        if sqlServerType = oracle then
            string::concat(":Param", toParamString(ParamNo, true))
        elseif sqlServerType = postgreSql then
            % PostgreSQL has no DECLARE; the parameters are columns of the wwParams CTE (see genSQLDeclareParamStatements)
            string::format("(SELECT Param% FROM wwParams)", toParamString(ParamNo, true))
        else
            string::concat("@Param", toParamString(ParamNo, true))
        end if.
    genSQLExpr(_, colAlias(ColAlias)) = ColAlias.
    genSQLExpr(ENV, function(FunctionName, Arguments)) = genSQLExprFunction(ENV, string::toLowerCase(FunctionName), Arguments).
    genSQLExpr(ENV, aggregate(Aggregation, Arguments)) = genSQLExprAggregation(ENV, Arguments, Aggregation).
    genSQLExpr(ENV, intervals(E, ReturnValues, IntervalValues)) = genSQLExprUserDefIntervals(ENV, E, ReturnValues, IntervalValues).
    genSQLExpr(ENV, regularNumberIntervals(E, IntervalLength, NormValue, IntervalPoint)) =
        genSQLExprRegularNumberIntervals(genSQLExpr(ENV, E), IntervalLength, NormValue, IntervalPoint).
    genSQLExpr(ENV, regularTimeIntervals(E, TimepartKind, NumberOfPeriods, NormDate, Point)) = Result :-
        EXPR = genSQLExpr(ENV, E),
        NormDateStr = string::concat("'", timeZones::formatDateTimeForSQL(dbZoneID, NormDate), "'"),
        ENV = env(:ParamTypeMap = PTM | _),
        tuple(ExprType, _) = calcExprType(E, PTM),
        Result = genSQLRegularTimeIntervals(EXPR, TimepartKind, NumberOfPeriods, NormDateStr, Point, ExprType).
    genSQLExpr(ENV, calendarPeriods(E, TimepartKind, Point)) = Result :-
        ENV = env(:TimeZone = TZName, :FirstDayInWeek = FirstDayInWeek, :FirstMonthOfFiscalYear = FirstMonthOfFiscalYear | _),
        Result = genSQLExprCalendarPeriods(ENV, E, TimepartKind, Point, FirstDayInWeek, FirstMonthOfFiscalYear, TZName).
    genSQLExpr(ENV, timepart(E, TimepartKind)) = Result :-
        EXPR = genSQLExpr(ENV, E),
        ENV = env(:TimeZone = TZName, :FirstDayInWeek = FirstDayInWeek, :FirstMonthOfFiscalYear = FirstMonthOfFiscalYear, :ParamTypeMap = PTM | _),
        tuple(ExprType, _) = if E = aql::colAlias(_) then tuple(datetime, 0) else calcExprType(E, PTM) end if,
        tuple(EXPRForTimeParts, _ColAlias) = convertToNewTZ(ExprType, dbZoneName, TZName, EXPR),
        Result = genSQLtimepart(EXPRForTimeParts, TimepartKind, FirstDayInWeek, FirstMonthOfFiscalYear).
    genSQLExpr(env( | Environment), setTimeZoneForInnerOperations(E, Val)) = genSQLExpr(env(:TimeZone = Val | Environment), E).
    genSQLExpr(env( | Environment), setFirstWeekDayForInnerOperations(E, Val)) = genSQLExpr(env(:FirstDayInWeek = Val | Environment), E).
    genSQLExpr(env( | Environment), setFirstMonthOfFiscalYearForInnerOperations(E, Val)) =
        genSQLExpr(env(:FirstMonthOfFiscalYear = Val | Environment), E).
    genSQLExpr(ENV, if_then_else(C, E1, E2)) = genSQLif_then_else(ENV, C, E1, E2).
    genSQLExpr(ENV, over(Aggregation, PartitionByList, OrderByList, RowsRange)) = Result :-
        PList =
            [ PStr ||
                P in PartitionByList,
                PStr = genSQLExpr(ENV, P)
            ],
        PartitionStr1 = string::concatWithDelimiter(PList, ", "),
        PartitionStr = if PartitionStr1 = "" then "" else string::concat("partition by ", PartitionStr1) end if,
        list::split(list::length(OrderByList) div 2, OrderByList, Left, Right),
        OList1 = list::zip(Left, Right),
        OList =
            [ C ||
                tuple(EXP, ASCDESC) in OList1,
                A = genSQLExpr(ENV, EXP),
                B = if ASCDESC = value(s(OStr)) and string::toLowerCase(OStr) in ["asc", "desc"] then OStr else "" end if,
                C = string::trim(string::concat(A, " ", B))
            ],
        OrderStr1 = string::concatWithDelimiter(OList, ", "),
        OrderStr = if OrderStr1 = "" then "" else string::concat("order by ", OrderStr1) end if,
        RowsRange1 = checkWindowFrame(suppressSingleQuotes(genSQLExpr(ENV, RowsRange))),
        RowsRangeStr = string::replaceAll(RowsRange1, "_and_", "and"),
        Result = string::format("%s over(%s % %)", genSQLExpr(ENV, Aggregation), PartitionStr, OrderStr, RowsRangeStr).

    %
    % --------- Start of Determ(Filter) Expressions
    genSQLExpr(ENV, is_subnode_of(Attribute, ParentAttribute, Value, _)) = genSQLExprIsSubNodeOf(ENV, Attribute, ParentAttribute, Value).
    genSQLExpr(ENV, relation(Left, RelationOp, Right, _)) = genSQLExprRelation(ENV, Left, RelationOp, Right).
    genSQLExpr(ENV, like(StringExp, E, _)) = Result :-
        EXPR = genSQLExpr(ENV, E),
        LikeExpr = genSQLExpr(ENV, StringExp),
        Result = string::format("(% IS NOT NULL AND % LIKE %) ", EXPR, EXPR, LikeExpr).
    genSQLExpr(_ENV, isnull(value(aql::null), _)) = "1=1" :-
        !.
    genSQLExpr(_ENV, isnull(value(_), _)) = "1=0" :-
        !.
    genSQLExpr(ENV, isnull(parameter(N), _)) = Result :-
        ENV = env(:ParamValueMap = PVM | _),
        Result = if aql::null = PVM:tryGet(N) then "1=1" else "1=0" end if,
        !.
    genSQLExpr(ENV, isnull(E, _)) = genSQLIsNull(ENV, E, true).
    genSQLExpr(_ENV, not_(isnull(value(aql::null), _))) = "1=0" :-
        !.
    genSQLExpr(_ENV, not_(isnull(value(_), _))) = "1=1" :-
        !.
    genSQLExpr(ENV, not_(isnull(parameter(N), _))) = Result :-
        ENV = env(:ParamValueMap = PVM | _),
        Result = if aql::null = PVM:tryGet(N) then "1=0" else "1=1" end if,
        !.
    genSQLExpr(ENV, not_(isnull(E, _))) = genSQLIsNull(ENV, E, false) :-
        !.
    genSQLExpr(ENV, exists(E, _)) = genSQLExists(ENV, E, true).
    genSQLExpr(ENV, not_(exists(E, _))) = genSQLExists(ENV, E, false) :-
        !.
/*
    genSQLExpr(ENV, in_(LEFT, Right, _)) = Result :-
        Right in [value(list([])), value(aql::null)],
        E = genSQLExpr(ENV, LEFT),
        Result = string::format(" % != % ", E, E),
        !.
    genSQLExpr(_ENV, not_(in_(_, value(list([])), _))) = "" :-
        !.
*/
/*
        if E2 = value(list([])) or E2 = value(aql::null) then
            E = genSQLExpr(ENV, E1),
            Result = string::format(" % != % ", E, E)
        else
            Result =
                if E2 = value(list(_)) then
                    string::format(" % IN % ", genSQLExpr(ENV, E1), genSQLExpr(ENV, E2))
                else
                    string::format(" % IN (%) ", genSQLExpr(ENV, E1), genSQLExpr(ENV, E2))
                end if
        end if.
*/

    genSQLExpr(ENV, in_(Left, Right, _)) = genSQLInExpr(ENV, Left, " IN ", Right) :-
        !.
    genSQLExpr(ENV, not_(in_(Left, Right, _))) = genSQLInExpr(ENV, Left, " NOT IN ", Right) :-
        !.

    % "" means no constraint, i.e. TRUE; aql::null and periodFilter generate it.
    genSQLExpr(ENV, or_(ExprList)) = Result :-
        List =
            [ S ||
                E in ExprList,
                S = genSQLExpr(ENV, E),
                S >< "1=0"
            ],
        if "" in List or "1=1" in List then
            Result = "1=1"
        elseif List = [] then
            Result = "1=0"
        elseif List = [S] then
            Result = S
        else
            Result = string::concatWithDelimiter(List, "\n  OR ")
        end if.

    genSQLExpr(ENV, and_(ExprList)) = Result :-
        List =
            [ tuple(E, S) ||
                E in ExprList,
                S = genSQLExpr(ENV, E),
                S >< "1=1",
                S >< ""
            ],
        if List = [] then
            Result = "1=1"
        elseif List = [tuple(_, S)] then
            Result = S
        else
            SList =
                [ if E = or_(_) then
                        string::concat("(", SQL, ")")
                    else
                        SQL
                    end if
                || tuple(E, SQL) in List
                ],
            if "1=0" in SList then
                Result = "1=0"
            else
                Result = string::concatWithDelimiter(SList, "\n  AND ")
            end if
        end if.

    genSQLExpr(_, not_(aql::null)) = "1=0" :-
        !.
    genSQLExpr(ENV, not_(and_(ExprList))) = string::concat("NOT (", genSQLExpr(ENV, and_(ExprList)), ")") :-
        !.
    genSQLExpr(ENV, not_(or_(ExprList))) = string::concat("NOT (", genSQLExpr(ENV, or_(ExprList)), ")") :-
        !.
    genSQLExpr(ENV, not_(E)) = string::concat("NOT ", genSQLExpr(ENV, E)).

    genSQLExpr(ENV, aql::logicalExprWithReferencesOutsideDataSet(E, EntityRefsOutsideOutsideMainDataSet)) =
        genLogicalExprWithReferencesOutsideDataSet(ENV, E, EntityRefsOutsideOutsideMainDataSet).
    genSQLExpr(_, aql::null) = "".

    genSQLExpr(ENV, asof(E, _TimeStamp)) = genSQLExpr(ENV, E).
    genSQLExpr(ENV, all(E)) = genSQLExpr(ENV, E).
    genSQLExpr(ENV, containedin(E, _, _)) = genSQLExpr(ENV, E).

    genSQLExpr(_, periodFilter(_, _, _, _, _, _)) = "".

%=====================================================================================================
% Helpers
%=====================================================================================================
predicates
    genSQLInExpr : (exprEnvironment ENV, expression Left, string InOrNotIn, expression Right) -> string Result.
clauses
    genSQLInExpr(ENV, Left, InOrNotIn, Right) = Result :-
        if sqlServerType = oracle and Right = value(list(L)) and list::length(L) > maxListLenForOracle then
            % Generate for oracle: WHERE (x,0) in ((0,0)...(n,0)) (n can be > maxListLenForOracle)
            LeftPart = string::concat("(", genSQLExpr(ENV, Left), ", 0)"),
            Result = string::concat("(", LeftPart, InOrNotIn, genSQLExpr(ENV, Right), ")")
        elseif Right = parameter(N) then
            ENV = env(:ParamValueMap = PVM | _),
            if aql::s(ParamValue) = PVM:tryGet(N) then
                PVM:set(N, s(ParamValue)),
                ParamNumberStr = toParamString(N, true),
                if sqlServerType = oracle then
                    JsonValue = json::fromString(ParamValue),
                    ValueType =
                        if [H | _] = json::tryGetValueArray(JsonValue) and S = json::tryGetValueString(H) and
                            _ = iso8601::tryGetFromISO8601DateTime(S)
                        then
                            " TIMESTAMP "
                        else
                            " VARCHAR2(4000) "
                        end if,
                    % Do not use CTE tables for Oracle
                    ParametrizedList =
                        string::format("(SELECT jt.value AS Value FROM JSON_TABLE( :Param%s, '$[*]' COLUMNS (value %s PATH '$')) jt)",
                            ParamNumberStr, ValueType)
                elseif sqlServerType = postgreSql then
                    % The parameter holds the list as a JSON array; cast the elements to the type of the left side
                    ENV = env(:ParamTypeMap = PTM | _),
                    tuple(LeftType, _) = calcExprType(Left, PTM),
                    ParametrizedList =
                        string::format(
                            "(SELECT CAST(Value AS %) FROM jsonb_array_elements_text(CAST((SELECT Param% FROM wwParams) AS jsonb)) AS JsonItems(Value))",
                            attributeType2SQLType(LeftType, postgreSql), ParamNumberStr)
                elseif tuple(TempColumnType, MaxLength, IsString) = tryGetTempTableColumnType(Left) then
                    LengthGuard = if MaxLength > 0 then string::format("\n    WHERE LEN(Value) <= %", MaxLength) else "" end if,
                    CollateClause = if IsString = true then " COLLATE DATABASE_DEFAULT " else "" end if,
                    ParametrizedList = string::format("(SELECT Value %s FROM #initems%s)", CollateClause, ParamNumberStr),
                    registerTempTableForGeneration(string::format(@"IF OBJECT_ID('tempdb..#initems%s') IS NOT NULL DROP TABLE #initems%s
CREATE TABLE #initems%s (Value % %s NOT NULL PRIMARY KEY)
INSERT INTO #initems%s (Value) SELECT DISTINCT CONVERT(%, Value) FROM OpenJson(@Param%s)%",
                            ParamNumberStr, ParamNumberStr, ParamNumberStr, TempColumnType, CollateClause, ParamNumberStr, TempColumnType,
                            ParamNumberStr, LengthGuard))
                else
                    ParametrizedList = string::format("(SELECT Value FROM initems%s)", ParamNumberStr),
                    registerCTEforGeneration(string::format(@" initems%s AS ( SELECT Value FROM OpenJson(@Param%s))", ParamNumberStr, ParamNumberStr))
                end if,
                Result = string::concat("(", genSQLExpr(ENV, Left), InOrNotIn, ParametrizedList, ")")
            else
                serviceException::internalError("Internal error: in() construction has invalid parameter")
            end if
        else
            Result = string::concat("(", genSQLExpr(ENV, Left), InOrNotIn, genSQLExpr(ENV, Right), ")")
        end if.

class predicates
    suppressSingleQuotes : (string) -> string.
clauses
    suppressSingleQuotes(Input) =
        if FC1 = string::tryFrontChar(Input) and LC1 = string::tryLastChar(Input) and FC1 = '\'' and FC1 = LC1 then
            string::subString(Input, 1, string::length(Input) - 2)
        else
            Input
        end if.

% Security: window frame specifications are spliced into the generated SQL as raw text
% (suppressSingleQuotes strips the quoting that genSQLValue applies), and expressions nested
% in 'over' are not type-checked by calcExprType. Every frame the expression grammar can
% produce (expressionGrm::rowsOrRangeOpt_sa2_ .. _sa17_) consists only of the fixed literals
% 'rows'/'range'/'between'/'unbounded preceding'/'unbounded following'/'current row'/
% 'preceding'/'following'/'_and_' plus numeric offsets, so letters, digits, spaces and
% underscore are sufficient. Anything else is rejected rather than spliced.
class predicates
    checkWindowFrame : (string) -> string.
clauses
    checkWindowFrame(Input) = Input :-
        BadChars =
            [ 1 ||
                Ch in string::toCharList(string::toLowerCase(Input)),
                not(
                    Ch in
                        [
                            'a',
                            'b',
                            'c',
                            'd',
                            'e',
                            'f',
                            'g',
                            'h',
                            'i',
                            'j',
                            'k',
                            'l',
                            'm',
                            'n',
                            'o',
                            'p',
                            'q',
                            'r',
                            's',
                            't',
                            'u',
                            'v',
                            'w',
                            'x',
                            'y',
                            'z',
                            '0',
                            '1',
                            '2',
                            '3',
                            '4',
                            '5',
                            '6',
                            '7',
                            '8',
                            '9',
                            '_',
                            ' '
                        ])
            ],
        if BadChars <> [] then
            exception::raise_definiteUser(string::format("Invalid window frame specification in 'over': '%'", Input))
        end if.

%=====================================================================================================
% Gen references to Attributes
%=====================================================================================================
predicates
    genSQLif_then_else : (exprEnvironment, expression C, expression E1, expression E2) -> string Result.
clauses
    genSQLif_then_else(ENV, C, E1, E2) = Result :-
        ENV = env(:IsInsideFilter = IsInsideFilter | Environment),
        if IsInsideFilter = true then
            Cond = genSQLExpr(ENV, C)
        else
            InsideENV = env(:IsInsideFilter = true | Environment),
            CConverted = makeReferencesOutsideDatasetExplicit(InsideENV, C),
            Cond = genSQLExpr(InsideENV, CConverted)
        end if,
        True = genSQLExpr(ENV, E1),
        False = genSQLExpr(ENV, E2),
        if Cond = "1=1" then
            Result = True
        elseif False = "" then
            Result = string::format("CASE WHEN % THEN % END", Cond, True)
        else
            Result = string::format("CASE WHEN % THEN % ELSE % END", Cond, True, False)
        end if.

%=====================================================================================================
% Gen references to Attributes
%=====================================================================================================
predicates
    genSQLAttrRef : (dataSet, string* AttributeRef, attributeAccessKind AccessKind) -> string Result.
clauses
    genSQLAttrRef(DataSet, AttributeRef, _AccessKind) = Result :-
        EntityRef = getEntityRefFromPath(AttributeRef),
        EntityName = entityModel:getReferredEntityNameFromEntityPath(EntityRef),
        AttributeName = getAttributeNameFromPath(AttributeRef),
        if AttributeName = "*" then
            Result = "*"
        else
            Attribute = entityModel:getAttribute(EntityName, AttributeName),
            if SQLColName = Attribute:sqlCol and SQLColName >< "" then
            elseif Attribute:multiColJoin = [join(SQLColName, _)] then
            else
                serviceException::userError("SQL col name should NOT be empty string!")
            end if,
            tuple(_, TableAliasName) = DataSet:get(EntityRef),
            if sqlServerType = oracle and entityModel:isFunction(EntityName) then
                Result = string::concat(TableAliasName, ".\"", SQLColName, "\"")
            elseif sqlServerType <> ms_sql and EntityName = "#EnumerateDates" then
                Result = string::concat(TableAliasName, ".", SQLColName)
            else
                if SQLColName = "" then
                    serviceException::internalError()
                end if,
                Result = string::concat(TableAliasName, ".\"", SQLColName, "\"")
            end if
        end if.

%=====================================================================================================
% Aggregation Expressions will generate inner SQL like:
%    (SELECT count(*) FROM Pets AS T2 WHERE (T2."Owner"=T1."ID"))
% It is only string_agg and limit function that can have more than one argument; the first argument is always the Expression
%
% When there are groupings in the outher Query; we must do Filtering for the Grouping Expressions, so we
% link the outher Dataset with the inner expression on these Grouping values
%=====================================================================================================
predicates
    genSQLExprAggregation : (exprEnvironment, expression* Params, aggregationKind) -> string Result.
clauses
    genSQLExprAggregation(ENV, Params, Aggregation) = Result :-
        ENV = env(:Dataset = Dataset, :Filter = FilterInput, :GroupingExpressions = GroupingExpressions | Environment),
        NoOfParams = list::length(Params),
        EntityRefs = getEntityRefsInExpressions(Params),
        EntityRefsOutsideOutsideMainDataSet =
            [ EntityRef ||
                EntityRef in EntityRefs,
                not(_ = DataSet:tryGet(EntityRef))
            ],
        RootEntityForSubQuery = findCommonRootEntityFromExprList(Params, exclude_Aggregation),
        % The filter is re-applied inside the subquery so the aggregate counts only the rows the query
        % selects, but the term holding this very aggregate must not go in - it would land in the
        % subquery's own WHERE clause, where the reference is no longer outside the dataset.
        tuple(RowFilter, _) = splitFilterIntoRowAndAggregateParts(FilterInput),
        if EntityRefsOutsideOutsideMainDataSet >< [] then
            if DataSet:isEmpty then
                NestedDataSet = createDataSetFromRefList(EntityRefsOutsideOutsideMainDataSet),
                NestedENV = env(:Dataset = NestedDataSet, :IsInsideFilter = false | Environment),
                SQLFromPart = genSQLFrom(NestedENV, false),
                SQLWherePart = genSQLWhere(NestedENV, RowFilter, RootEntityForSubQuery, "", true),
                ParamsAsStrList = [ genSQLExpr(NestedENV, E) || E in Params ],
                EXPR = getAggregationStr(Aggregation, NoOfParams, ParamsAsStrList),
                Result = string::write("( SELECT ", EXPR, SQLFromPart, SQLWherePart, getLimitSuffix(Aggregation, ParamsAsStrList), ") ")
            elseif GroupingExpressions = [] then
                tuple(NestedDataSet, CombinedDataSet) = createNestedDataSet(DataSet, EntityRefsOutsideOutsideMainDataSet),
                CombinedENV = env(:Dataset = CombinedDataSet, :IsInsideFilter = false | Environment),
                NestedENV = env(:Dataset = NestedDataSet | Environment),
                JoinStr = genLinkingForNestedDataSet(DataSet, NestedDataSet),
                SQLFromPart = genSQLFrom(NestedENV, false),
                FilterWithFullPath = expandFiltersToFullPathForSubQuery(ENV, RootEntityForSubQuery, RowFilter),
                SQLWherePart = genSQLWhere(CombinedENV, FilterWithFullPath, RootEntityForSubQuery, JoinStr, true),
                ParamsAsStrList = [ genSQLExpr(CombinedENV, E) || E in Params ],
                EXPR = getAggregationStr(Aggregation, NoOfParams, ParamsAsStrList),
                Result = string::write("(SELECT ", EXPR, SQLFromPart, SQLWherePart, getLimitSuffix(Aggregation, ParamsAsStrList), ") ")
            else
                GroupingExpressionList = [ E || g(E, _) in GroupingExpressions ],
                EntityRefsInGroupings = getEntityRefsInExpressions(GroupingExpressionList),
                NestedDataSet = createDataSetFromRefList(list::append(EntityRefs, EntityRefsInGroupings)),
                NestedENV = env(:Dataset = NestedDataSet, :IsInsideFilter = false | Environment),
                SQLFromPart = genSQLFrom(NestedENV, false),
                JoinStr = genLinkingForGroupingExpressions(ENV, NestedENV, GroupingExpressions),
                NestedENVTst = env(:Dataset = NestedDataSet, :GroupingExpressions = [] | Environment),
                SQLWherePart = genSQLWhere(NestedENVTst, RowFilter, RootEntityForSubQuery, JoinStr, true),
                ParamsAsStrList = [ genSQLExpr(NestedENV, E) || E in Params ],
                EXPR = getAggregationStr(Aggregation, NoOfParams, ParamsAsStrList),
                Result = string::write("( SELECT ", EXPR, SQLFromPart, SQLWherePart, getLimitSuffix(Aggregation, ParamsAsStrList), ") ")
            end if
        else
            ParamsAsStrList = [ genSQLExpr(ENV, E) || E in Params ],
            Result = getAggregationStr(Aggregation, NoOfParams, ParamsAsStrList)
        end if.

%=====================================================================================================
% Surround Inner SQL by Aggregation
%=====================================================================================================
predicates
    getAggregationStr : (aql::aggregationKind, integer NoOfParams, string* ExprSList) -> string Str.
clauses
    getAggregationStr(limit, 2, [Exp, _N]) = Exp :-
        % PostgreSQL has no TOP; getLimitSuffix adds LIMIT at the end of the subquery
        sqlServerType = postgreSql,
        !.
    getAggregationStr(limit, 2, [Exp, N]) = string::format("top % %", N, Exp) :-
        !.
    getAggregationStr(Aggregation, N, List) = string::format(getAggregationSQLFormatStr(Aggregation, N, sqlServerType), ParamsAsStr) :-
        ParamsAsStr = string::concatWithDelimiter(List, ",").

predicates
    getLimitSuffix : (aql::aggregationKind, string* ExprSList) -> string Suffix.
clauses
    getLimitSuffix(limit, [_, N]) = string::concat("\nLIMIT ", N) :-
        sqlServerType = postgreSql,
        !.
    getLimitSuffix(_, _) = "".

class predicates
    getAggregationSQLFormatStr : (aql::aggregationKind, integer NoOfParams, sqlServerType SQLServerType) -> string FormatStr.
clauses
    getAggregationSQLFormatStr(count, _, _) = "COUNT(%)" :-
        !.
    getAggregationSQLFormatStr(count_distinct, _, _) = "COUNT(DISTINCT %)" :-
        !.
    getAggregationSQLFormatStr(count_notnull, _, _) = "COUNT(%)" :-
        !.
    getAggregationSQLFormatStr(sum, _, _) = "SUM(%)" :-
        !.
    getAggregationSQLFormatStr(sum_distinct, _, _) = "SUM(DISTINCT %)" :-
        !.
    getAggregationSQLFormatStr(avg, _, oracle) = "AVG(%)" :-
        !.
    getAggregationSQLFormatStr(avg, _, _) = "AVG(cast(% as float))" :-
        !.
    getAggregationSQLFormatStr(avg_distinct, _, oracle) = "AVG(DISTINCT %)" :-
        !.
    getAggregationSQLFormatStr(avg_distinct, _, _) = "AVG(DISTINCT cast(% as float))" :-
        !.
    getAggregationSQLFormatStr(min, _, _) = "MIN(%)" :-
        !.
    getAggregationSQLFormatStr(max, _, _) = "MAX(%)" :-
        !.
    getAggregationSQLFormatStr(string_agg, 1, oracle) = "listagg(%,',')" :-
        !.
    getAggregationSQLFormatStr(string_agg, 1, postgreSql) = "STRING_AGG(CAST(% AS text),',')" :-
        !.
    getAggregationSQLFormatStr(string_agg, 1, _) = "STRING_AGG(%,',')" :-
        !.
    getAggregationSQLFormatStr(string_agg, 2, oracle) = "listagg(%)" :-
        !.
    getAggregationSQLFormatStr(string_agg, 2, _) = "STRING_AGG(%)" :-
        !.
    getAggregationSQLFormatStr(_, _, _) = _ :-
        serviceException::internalError().

%=====================================================================================================
% makeReferencesOutsideDatasetExplicit
%  The purpose is to identify which subqueries to create with regards to references outside the dataset...
%=====================================================================================================
predicates
    makeReferencesOutsideDatasetExplicit : (exprEnvironment, expression E) -> expression Result.
clauses
    makeReferencesOutsideDatasetExplicit(ENV, EInp) = FinalResult :-
        E = reduce(EInp), % Just to be sure - Algorithm assumes a normalised FIlter...
        tuple(SubExpression, EntityRefsOutsideDataSet, _) = convLExp(ENV, E),
        if EntityRefsOutsideDataSet >< [] then
            Result = logicalExprWithReferencesOutsideDataSet(SubExpression, EntityRefsOutsideDataSet)
        else
            Result = SubExpression
        end if,
        FinalResult = reduce(Result).

domains
    allowSelectOutsideAbove = allowSelectOutsideAbove; doNotAllowSelectOutsideAbove.

% Convert the logical expressionwith
% insert: logicalExprWithReferencesOutsideDataSet(expression, string** ReferencesOutsideDataSet) inside the filter expression
% tree where needed.
% Take special care about Exist and isNul predicates!
predicates
    convLExp : (exprEnvironment, expression E) -> tuple{expression Result, string** EntityRefsOutsideDataSet, allowSelectOutsideAbove}.
clauses
    convLExp(ENV, and_(ANDList)) = Result :-
        ENV = env(:DataSet = DataSet | _),
        L =
            [ tuple(CommonRoot, EConverted, EntityRefsOutsideDataSet, ExistsIn) ||
                E in ANDList,
                tuple(EConverted, EntityRefsOutsideDataSet, ExistsIn) = convLExp(ENV, E),
                CommonRoot =
                    if EntityRefsOutsideDataSet = [] then
                        tuple("", [])
                    else
                        findRootForEntityRefsOutsideMainDataSet(DataSet, EntityRefsOutsideDataSet)
                    end if
            ],
        LL =
            list::sort(
                list::groupByEq(
                    { (tuple(CommonRoot, _, _, doNotAllowSelectOutsideAbove), tuple(CommonRoot, _, _, doNotAllowSelectOutsideAbove)) :- ! }, L)),
        ResultExistsIn =
            if SomeGroup in LL and tuple(_, _, _, allowSelectOutsideAbove) in SomeGroup then
                allowSelectOutsideAbove
            else
                doNotAllowSelectOutsideAbove
            end if,
        LLL =
            [ GroupExpr ||
                Group in LL,
                EntityRefsOutsideDataSet =
                    list::removeDuplicates(
                        [ EntityRef ||
                            tuple(_, _, OutSideLists, _) in Group,
                            EntityRef in OutSideLists
                        ]),
                ExprList = [ E || tuple(_, E, _, _) in Group ],
                if EntityRefsOutsideDataSet = [] then
                    GroupExpr = if ExprList = [Expr] then Expr else and_(ExprList) end if
                else
                    GroupExpr = logicalExprWithReferencesOutsideDataSet(and_(ExprList), EntityRefsOutsideDataSet)
                end if
            ],
        Result = tuple(and_(LLL), [], ResultExistsIn).

    convLExp(ENV, or_(ORList)) = Result :-
        ENV = env(:DataSet = DataSet | _),
        L =
            [ tuple(CommonRoot, EConverted, EntityRefsOutsideDataSet, ExistsIn) ||
                E in ORList,
                tuple(EConverted, EntityRefsOutsideDataSet, ExistsIn) = convLExp(ENV, E),
                CommonRoot =
                    if EntityRefsOutsideDataSet = [] then
                        tuple("", [])
                    else
                        findRootForEntityRefsOutsideMainDataSet(DataSet, EntityRefsOutsideDataSet)
                    end if
            ],
        LL =
            list::sort(
                list::groupByEq(
                    { (tuple(CommonRoot, _, EntityRefsOutsideDataSet, doNotAllowSelectOutsideAbove),
                            tuple(CommonRoot, _, EntityRefsOutsideDataSet, doNotAllowSelectOutsideAbove)) :-
                        !
                    },
                    L)),
        ResultExistsIn =
            if SomeGroup in LL and tuple(_, _, _, allowSelectOutsideAbove) in SomeGroup then
                allowSelectOutsideAbove
            else
                doNotAllowSelectOutsideAbove
            end if,
        LLL =
            [ GroupExpr ||
                Group in LL,
                EntityRefsOutsideDataSet =
                    list::removeDuplicates(
                        [ EntityRef ||
                            tuple(_, _, OutSideLists, _) in Group,
                            EntityRef in OutSideLists
                        ]),
                ExprList = [ E || tuple(_, E, _, _) in Group ],
                if EntityRefsOutsideDataSet = [] then
                    GroupExpr = if ExprList = [Expr] then Expr else or_(ExprList) end if
                else
                    GroupExpr = logicalExprWithReferencesOutsideDataSet(or_(ExprList), EntityRefsOutsideDataSet)
                end if
            ],
        Result = tuple(or_(LLL), [], ResultExistsIn).

    convLExp(ENV, exists(Term, D2)) = Result :-
        Term == attrRef(EntityOrAttributeRef, D1),
        if _ = entityModel:tryGetReferredEntityNameFromEntityPath(EntityOrAttributeRef) then
            EntityRef = EntityOrAttributeRef
        else
            EntityRef = getEntityRefFromPath(EntityOrAttributeRef)
        end if,
        ENV = env(:DataSet = DataSet | _),
        if _ = DataSet:tryGet(EntityRef) then
            if EntityRef = EntityOrAttributeRef then
                Result = tuple(aql::null, [], doNotAllowSelectOutsideAbove)
            else
                Result = tuple(not_(isnull(Term, D2)), [], doNotAllowSelectOutsideAbove)
            end if
        else
            Result = tuple(logicalExprWithReferencesOutsideDataSet(exists(attrRef(EntityRef, D1), D2), [EntityRef]), [], doNotAllowSelectOutsideAbove)
        end if.
/*
    convLExp(_, isnull(parameter(_), _)) = tuple(aql::null, [], allowSelectOutsideAbove) :-
        !.
    convLExp(_, isnull(value(_), _)) = tuple(aql::null, [], allowSelectOutsideAbove) :-
        !.
*/
    convLExp(ENV, isnull(ExprToTest, DeepFiltering)) = Result :-
        tuple(EConverted, EntityRefsOutsideDataSet, ExistsIn) = convLExp(ENV, ExprToTest),
        if EntityRefsOutsideDataSet = [] then
            Result = tuple(isnull(EConverted, DeepFiltering), [], ExistsIn)
        else
            ENV = env(:DataSet = DataSet | _),
            NullChecks =
                list::removeDuplicates(
                    [ isnull(attrRef(NullableAttribute, getKey), DeepFiltering) ||
                        EntityRef in EntityRefsOutsideDataSet,
                        NullableAttribute = getNullableAttributesWithinDataSet_nd(DataSet, EntityRef)
                    ]),
            Result =
                tuple(
                    or_(
                        list::append(NullChecks,
                            % The record in the final table might be missing, so here we just use exists
                            [logicalExprWithReferencesOutsideDataSet(not_(exists(EConverted, DeepFiltering)), EntityRefsOutsideDataSet)])),
                    [], ExistsIn)
        end if.

    convLExp(ENV, if_then_else(C, E1, E2)) = Result :-
        ENV = env(:IsInsideFilter = IsInsideFilter | Rest),
        CENV = env(:IsInsideFilter = true | Rest),
        tuple(CConverted, CEntityRefsOutsideDataSet, ExistsInC) = convLExp(CENV, C),
        tuple(E1Converted, E1EntityRefsOutsideDataSet, _) = convLExp(ENV, E1),
        tuple(E2Converted, E2EntityRefsOutsideDataSet, _) = convLExp(ENV, E2),
        if IsInsideFilter = true then
            EntityRefsOutsideDataSet =
                list::removeDuplicates(list::append(CEntityRefsOutsideDataSet, E1EntityRefsOutsideDataSet, E2EntityRefsOutsideDataSet)),
            Result = tuple(if_then_else(CConverted, E1Converted, E2Converted), EntityRefsOutsideDataSet, ExistsInC)
        elseif CEntityRefsOutsideDataSet >< [] then
            Result =
                tuple(if_then_else(logicalExprWithReferencesOutsideDataSet(CConverted, CEntityRefsOutsideDataSet), E1Converted, E2Converted), [],
                    ExistsInC)
        else
            Result = tuple(if_then_else(CConverted, E1Converted, E2Converted), [], ExistsInC)
        end if.

    convLExp(ENV, attrRef(AttrRef, AT)) = Result :-
        ENV = env(:DataSet = DataSet | _),
        EntityRef = getEntityRefFromPath(AttrRef),
        EntityRefsOutsideDataSet = if _ = DataSet:tryGet(EntityRef) then [] else [EntityRef] end if,
        Result = tuple(attrRef(AttrRef, AT), EntityRefsOutsideDataSet, doNotAllowSelectOutsideAbove).

    convLExp(_, value(Val)) = tuple(value(Val), [], doNotAllowSelectOutsideAbove).

    convLExp(_, colAlias(Alias)) = tuple(colAlias(Alias), [], doNotAllowSelectOutsideAbove).

    convLExp(_, parameter(ParmNo)) = tuple(parameter(ParmNo), [], doNotAllowSelectOutsideAbove).

    convLExp(ENV, function(Name, Expressions)) = Result :-
        L = [ convLExp(ENV, E) || E in Expressions ],
        EntityRefsOutsideDataSet =
            list::removeDuplicates(
                [ EntityRef ||
                    tuple(_, RefL, _) in L,
                    EntityRef in RefL
                ]),
        ExpressionsConverted = [ E || tuple(E, _, _) in L ],
        Result = tuple(function(Name, ExpressionsConverted), EntityRefsOutsideDataSet, doNotAllowSelectOutsideAbove).

    % genSQLExprAggregation renders an aggregate as a scalar subquery of its own, so it consumes its
    % references; reporting them upwards would wrap the enclosing condition in an EXISTS as well.
    convLExp(ENV, aggregate(Kind, Expressions)) = Result :-
        L = [ convLExp(ENV, E) || E in Expressions ],
        ExpressionsConverted = [ E || tuple(E, _, _) in L ],
        Result = tuple(aggregate(Kind, ExpressionsConverted), [], doNotAllowSelectOutsideAbove).

    convLExp(ENV, timepart(E, Kind)) = Result :-
        tuple(EConverted, EntityRefsOutsideDataSet, _) = convLExp(ENV, E),
        Result = tuple(timepart(EConverted, Kind), EntityRefsOutsideDataSet, doNotAllowSelectOutsideAbove).

    convLExp(ENV, intervals(E, IntervalValues, ReturnValues)) = Result :-
        tuple(EConverted, EntityRefsOutsideDataSet, _) = convLExp(ENV, E),
        Result = tuple(intervals(EConverted, IntervalValues, ReturnValues), EntityRefsOutsideDataSet, doNotAllowSelectOutsideAbove).

    convLExp(ENV, regularNumberIntervals(E, IL, NV, P)) = Result :-
        tuple(EConverted, EntityRefsOutsideDataSet, _) = convLExp(ENV, E),
        Result = tuple(regularNumberIntervals(EConverted, IL, NV, P), EntityRefsOutsideDataSet, doNotAllowSelectOutsideAbove).

    convLExp(ENV, regularTimeIntervals(E, TPK, NP, ND, P)) = Result :-
        tuple(EConverted, EntityRefsOutsideDataSet, _) = convLExp(ENV, E),
        Result = tuple(regularTimeIntervals(EConverted, TPK, NP, ND, P), EntityRefsOutsideDataSet, doNotAllowSelectOutsideAbove).

    convLExp(ENV, calendarPeriods(E, TPK, P)) = Result :-
        tuple(EConverted, EntityRefsOutsideDataSet, _) = convLExp(ENV, E),
        Result = tuple(calendarPeriods(EConverted, TPK, P), EntityRefsOutsideDataSet, doNotAllowSelectOutsideAbove).

    convLExp(ENV, setTimeZoneForInnerOperations(E, Val)) = Result :-
        tuple(EConverted, EntityRefsOutsideDataSet, _) = convLExp(ENV, E),
        Result = tuple(setTimeZoneForInnerOperations(EConverted, Val), EntityRefsOutsideDataSet, doNotAllowSelectOutsideAbove).

    convLExp(ENV, setFirstWeekDayForInnerOperations(E, Val)) = Result :-
        tuple(EConverted, EntityRefsOutsideDataSet, _) = convLExp(ENV, E),
        Result = tuple(setFirstWeekDayForInnerOperations(EConverted, Val), EntityRefsOutsideDataSet, doNotAllowSelectOutsideAbove).

    convLExp(ENV, setFirstMonthOfFiscalYearForInnerOperations(E, Val)) = Result :-
        tuple(EConverted, EntityRefsOutsideDataSet, _) = convLExp(ENV, E),
        Result = tuple(setFirstMonthOfFiscalYearForInnerOperations(EConverted, Val), EntityRefsOutsideDataSet, doNotAllowSelectOutsideAbove).

    convLExp(ENV, periodFIlter(From, To, TimeParts, PeriodFilterControl, FromDate, ToDate)) = Result :-
        tuple(FromConverted, E1EntityRefsOutsideDataSet, ExistsInE1) = convLExp(ENV, From),
        tuple(ToConverted, E2EntityRefsOutsideDataSet, ExistsInE2) = convLExp(ENV, To),
        EntityRefsOutsideDataSet = list::removeDuplicates(list::append(E1EntityRefsOutsideDataSet, E2EntityRefsOutsideDataSet)),
        ExistFound = if ExistsInE1 = allowSelectOutsideAbove then ExistsInE1 else ExistsInE2 end if,
        Result =
            tuple(periodFilter(FromConverted, ToConverted, TimeParts, PeriodFilterControl, FromDate, ToDate), EntityRefsOutsideDataSet, ExistFound).

    convLExp(ENV, relation(E1, Op, E2, DeepFiltering)) = Result :-
        tuple(E1Converted, E1EntityRefsOutsideDataSet, ExistsInE1) = convLExp(ENV, E1),
        tuple(E2Converted, E2EntityRefsOutsideDataSet, ExistsInE2) = convLExp(ENV, E2),
        EntityRefsOutsideDataSet = list::removeDuplicates(list::append(E1EntityRefsOutsideDataSet, E2EntityRefsOutsideDataSet)),
        ExistFound = if ExistsInE1 = allowSelectOutsideAbove then ExistsInE1 else ExistsInE2 end if,
        Result = tuple(relation(E1Converted, Op, E2Converted, DeepFiltering), EntityRefsOutsideDataSet, ExistFound).

    convLExp(ENV, like(Str, E, DeepFiltering)) = Result :-
        tuple(EConverted, EntityRefsOutsideDataSet, _) = convLExp(ENV, E),
        Result = tuple(like(Str, EConverted, DeepFiltering), EntityRefsOutsideDataSet, doNotAllowSelectOutsideAbove).

    convLExp(ENV, in_(E1, E2, DeepFiltering)) = Result :-
        tuple(E1Converted, E1EntityRefsOutsideDataSet, ExistsInE1) = convLExp(ENV, E1),
        tuple(E2Converted, E2EntityRefsOutsideDataSet, ExistsInE2) = convLExp(ENV, E2),
        EntityRefsOutsideDataSet = list::removeDuplicates(list::append(E1EntityRefsOutsideDataSet, E2EntityRefsOutsideDataSet)),
        ExistFound = if ExistsInE1 = allowSelectOutsideAbove then ExistsInE1 else ExistsInE2 end if,
        Result = tuple(in_(E1Converted, E2Converted, DeepFiltering), EntityRefsOutsideDataSet, ExistFound).

    convLExp(ENV, is_subnode_of(A, P, Val, DeepFiltering)) = Result :-
        tuple(AConverted, AEntityRefsOutsideDataSet, ExistsInA) = convLExp(ENV, A),
        tuple(PConverted, PEntityRefsOutsideDataSet, ExistsInP) = convLExp(ENV, P),
        tuple(ValConverted, ValEntityRefsOutsideDataSet, ExistsInVal) = convLExp(ENV, Val),
        EntityRefsOutsideDataSet =
            list::removeDuplicates(list::append(AEntityRefsOutsideDataSet, PEntityRefsOutsideDataSet, ValEntityRefsOutsideDataSet)),
        ExistFound =
            if ExistsInA = allowSelectOutsideAbove then ExistsInA elseif ExistsInP = allowSelectOutsideAbove then ExistsInP else ExistsInVal end if,
        Result = tuple(is_subnode_of(AConverted, PConverted, ValConverted, DeepFiltering), EntityRefsOutsideDataSet, ExistFound).

    convLExp(ENV, not_(E)) = Result :-
        tuple(EConverted, EntityRefsOutsideDataSet, ExistFound) = convLExp(ENV, E),
        % aql::null from 'exists' means trivially true, so the negation is false; from a skipped
        % filter it means unknown, and there the negation must be dropped.
        ResultE = if EConverted >< aql::null then not_(EConverted) elseif E = exists(_, _) then not_(aql::null) else EConverted end if,
        Result = tuple(ResultE, EntityRefsOutsideDataSet, ExistFound).

    convLExp(_, aql::null) = tuple(aql::null, [], doNotAllowSelectOutsideAbove).

    % REVISIT:
    convLExp(ENV, aql::over(Aggregation, PartitionByList, OrderByList, RowsRange)) = Result :-
        tuple(EConverted, EntityRefsOutsideDataSetAggr, _ExistFound) = convLExp(ENV, Aggregation),
        AggregationConverted = EConverted,
        L1 = [ convLExp(ENV, E) || E in PartitionByList ],
        EntityRefsOutsideDataSet1 =
            list::removeDuplicates(
                [ EntityRef ||
                    tuple(_, RefL, _) in L1,
                    EntityRef in RefL
                ]),
        PartitionByListConverted = [ E || tuple(E, _, _) in L1 ],
        L2 = [ convLExp(ENV, E) || E in OrderByList ],
        EntityRefsOutsideDataSet2 =
            list::removeDuplicates(
                [ EntityRef ||
                    tuple(_, RefL, _) in L2,
                    EntityRef in RefL
                ]),
        OrderByListConverted = [ E || tuple(E, _, _) in L2 ],
        EntityRefsOutsideDataSet =
            list::removeDuplicates(list::append(EntityRefsOutsideDataSetAggr, EntityRefsOutsideDataSet1, EntityRefsOutsideDataSet2)),
        Result =
            tuple(over(AggregationConverted, PartitionByListConverted, OrderByListConverted, RowsRange), EntityRefsOutsideDataSet,
                doNotAllowSelectOutsideAbove).

    convLExp(ENV, aql::asof(LeftExpr, RightExpr)) = Result :-
        Left = convLExp(ENV, LeftExpr),
        Right = convLExp(ENV, RightExpr),
        L = [Left, Right],
        EntityRefsOutsideDataSet =
            list::removeDuplicates(
                [ EntityRef ||
                    tuple(_, RefL, _) in L,
                    EntityRef in RefL
                ]),
        Left = tuple(ELeft, _, _),
        Right = tuple(ERight, _, _),
        Result = tuple(asof(ELeft, ERight), EntityRefsOutsideDataSet, allowSelectOutsideAbove).

    convLExp(_, aql::all(_LeftExpr)) = tuple(aql::null, [], allowSelectOutsideAbove).
    convLExp(_, aql::containedin(_, _, _)) = tuple(aql::null, [], allowSelectOutsideAbove).

    convLExp(_, logicalExprWithReferencesOutsideDataSet(_, _)) = _ :-
        serviceException::internalError().

predicates
    getNullableAttributesWithinDataSet_nd : (dataSet DataSet, string* EntityRef) -> string* NullableEntityRef nondeterm.
clauses
    getNullableAttributesWithinDataSet_nd(DataSet, AttrRef) = Reference :-
        Reference = getAllAttribReferences_nd(AttrRef),
        EntityRef = dropLastAttributeNameFromPath(Reference),
        _ = DataSet:tryGet(EntityRef),
        Attribute = entityModel:getAttributeFromPath(Reference),
        Attribute:isNullable = true.

class predicates
    getAllAttribReferences_nd : (string* AttributePath) -> string* AttributePath nondeterm.
clauses
    % We only want to return lists on at least length 2, and tryDropLast only work for ListLength>1
    getAllAttribReferences_nd([E, A | L]) = getAllAttribReferences_nd([E, A | dropLast(L)]).
    getAllAttribReferences_nd([E, A | L]) = [E, A | L].

class predicates
    dropLast : (Typ*) -> Typ* determ.
clauses
    dropLast([_]) = [] :-
        !.
    dropLast([E | Rest]) = [E | dropLast(Rest)].

%=====================================================================================================
% genLogicalExprWithReferencesOutsideDataSet
%=====================================================================================================
predicates
    genLogicalExprWithReferencesOutsideDataSet : (exprEnvironment, expression Filter, string** EntityRefsOutsideOutsideMainDataSet) -> string.
clauses
    genLogicalExprWithReferencesOutsideDataSet(ENV, Filter, EntityRefsOutsideOutsideMainDataSet) = Result :-
        ENV = env(:DataSet = DataSet, :GroupingExpressions = GroupingExpressions | Environment),
        if Filter = not_(exists(EE, DeepFiltering)) then
            NOTSTR = " NOT",
            Filter1 = exists(EE, DeepFiltering)
        else
            NOTSTR = "",
            Filter1 = Filter
        end if,
        if DataSet:isEmpty then
            % Special case when the expression don't refer t any attributes, but there are references from GLobal filter
            NestedDataSet = createDataSetFromRefList(EntityRefsOutsideOutsideMainDataSet),
            % Change by Leo Oct2025
            %NestedEnv = env(:DataSet = NestedDataSet | Environment),
            CombinedEnv = ENV,
            InsideFilterENV = env(:IsInsideFilter = true, :DataSet = NestedDataSet | Environment),
            WhereP = genSQLExpr(InsideFilterENV, Filter1),
            WherePart = if WhereP = "" or WhereP = "1=1" then "" else string::concat("\nWHERE\n  ", WhereP) end if,
            FromPart = genSQLFrom(InsideFilterENV, true)
        else
            tuple(NestedDataSet, CombinedDataSet) = createNestedDataSet(DataSet, EntityRefsOutsideOutsideMainDataSet),
            InsideFilterENV = env(:IsInsideFilter = true | Environment),
            CombinedEnv = env(:DataSet = CombinedDataSet | Environment),
            NestedEnv = env(:DataSet = NestedDataSet | Environment),
            if GroupingExpressions = [] then
                JoinStr = genLinkingForNestedDataSet(DataSet, NestedDataSet)
            else
                GroupingExpressionList = [ E || g(E, _) in GroupingExpressions ],
                EntityRefsInGroupings = getEntityRefsInExpressions(GroupingExpressionList),
                addRefsToNestedDataSet(NestedDataSet, EntityRefsInGroupings),
                JoinStr = genLinkingForGroupingExpressions(ENV, NestedENV, GroupingExpressions)
            end if,
            FromPart = genSQLFrom(NestedEnv, true),
            WherePart = genSQLWhereInner(CombinedEnv, Filter1, JoinStr)
        end if,
        if exists(attrRef(AttrRef, K), _) = Filter1 and Attribute = entityModel:tryGetAttributeFromPath(AttrRef) and Attribute:referEntity = "" then
            % Change by Leo Oct2025
            AttrRefPart = genSQLExpr(CombinedEnv, attrRef(AttrRef, K))
        else
            AttrRefPart = "*"
        end if,
        Result = string::write(NOTSTR, " EXISTS (\nSELECT ", AttrRefPart, " ", FromPart, WherePart, "\n) ").

%=====================================================================================================
% Link Nested Dataset with Main dataset - used both for Aggregation without groupings, and in Filtering where subquery is needed
%=====================================================================================================
predicates
    genLinkingForNestedDataSet : (dataSet DataSet, dataSet NestedDataSet) -> string JoinString.
clauses
    genLinkingForNestedDataSet(DataSet, NestedDataSet) = JoinStr :-
        DataSetGroups = splitIntoDatasetGroups([ X || X in NestedDataSet ]),
        JOINS =
            [ SingleJoin ||
                tuple(Root, _Childs) in DataSetGroups,
                Root == tuple(ChildEntityRef, tuple(ChildEntityName, ChildTableAlias)),
                try
                    ParentEntityRef = dropLastListElem(ChildEntityRef)
                catch _ do
                    fail
                end try,
                tuple(ParentEntityName, ParentTableAlias) = DataSet:get(ParentEntityRef),
                ParentAttributeName = getAttributeNameFromPath(ChildEntityRef),
                ParentAttribute = entityModel:getAttribute(ParentEntityName, ParentAttributeName),
                if JOINLIST = ParentAttribute:multiColJoin and JOINLIST >< [] then
                else
                    ChildEntity = entityModel:getEntity(ChildEntityName),
                    ChildAttributeName = ChildEntity:keyAttributeName,
                    ChildAttribute = entityModel:getAttribute(ChildEntityName, ChildAttributeName),
                    JOINLIST = [join(ParentAttribute:sqlCol, ChildAttribute:sqlCol)]
                end if,
                join(ParentSQLCol, ChildSQLCol) in JOINLIST,
                SingleJoin = string::format("%.\"%\"=%.\"%\"", ParentTableAlias, ParentSQLCol, ChildTableAlias, ChildSQLCol)
            ],
        JoinStr = string::concatWithDelimiter(JOINS, "\n  AND ").

%=====================================================================================================
% Link Nested Dataset with the expressions in the Groupings
% This is used  for Aggregation subqueries when Grouping is done.
%=====================================================================================================
predicates
    genLinkingForGroupingExpressions : (exprEnvironment MainENV, exprEnvironment NestedENV, groupingExpression* GroupingExpressions)
        -> string JoinString.
clauses
    genLinkingForGroupingExpressions(MainENV, NestedENV, GroupingExpressions) = Result :-
        JOINS =
            [ JoinStr ||
                g(E, Alias) in GroupingExpressions,
                MainExprStr = if Alias = "" then genSQLExpr(MainENV, E) else Alias end if,
                NestedExprStr = genSQLExpr(NestedENV, E),
                JoinStr =
                    if neverNull(E) then
                        string::format("%=%", MainExprStr, NestedExprStr)
                    else
                        string::format("(%=% OR % IS NULL AND % IS NULL)", MainExprStr, NestedExprStr, MainExprStr, NestedExprStr)
                    end if
            ],
        Result = string::concatWithDelimiter(JOINS, "\n  AND ").

predicates
    neverNull : (expression E) determ.
clauses
    neverNull(attrRef(AttributeReference, _)) :-
        Attribute = entityModel:tryGetAttributeFromPath(AttributeReference),
        Attribute:isNullable = false.
    neverNull(function("datepart", [E])) :-
        neverNull(E).
    neverNull(timepart(E, _)) :-
        neverNull(E).

%=====================================================================================================
% Find root entity in main dataset to use for linking the nested dataset
% This is used in case of Subquery, where no grouping is done.
%=====================================================================================================
predicates
    findRootForEntityRefsOutsideMainDataSet : (dataSet, string** EntityRefsOutsideMainDataSet) -> tuple{string Entity, string* EntityRef}.
clauses
    findRootForEntityRefsOutsideMainDataSet(DataSet, _) = tuple("", []) :-
        DataSet:isEmpty(),
        !.
    findRootForEntityRefsOutsideMainDataSet(DataSet, EntityRefsOutsideMainDataSet) = RootForNestedDataSet :-
        RootCandidatesForNestedDataSet =
            list::removeDuplicates(
                [ Root ||
                    EntityRef in EntityRefsOutsideMainDataSet,
                    Root = findRootForNestedDataset(DataSet, EntityRef)
                ]),
        if RootCandidatesForNestedDataSet = [] then
            RootForNestedDataSet = tuple("", [])
        else
            MinLength = list::minimum([ list::length(EntityRef) || tuple(_, EntityRef) in RootCandidatesForNestedDataSet ]),
            L =
                [ tuple(UpperEntityName, UpperENtityRef) ||
                    tuple(_, EntityRef) in RootCandidatesForNestedDataSet,
                    UpperENtityRef = list::take(MinLength, EntityRef),
                    UpperEntityName = entityModel:getReferredEntityNameFromEntityPath(UpperENtityRef)
                ],
            LL = list::removeDuplicates(L),
            RootForNestedDataSet = mergeRootCandidatesForNestedDataset(LL)
        end if.

predicates
    findRootForNestedDataset : (dataset, string* EntityRefOutside) -> tuple{string RootEntityName, string* RootEntityRef}.
clauses
    findRootForNestedDataset(DataSet, EntityRef) = tuple(entityModel:getReferredEntityNameFromEntityPath(EntityRef), EntityRef) :-
        _ = DataSet:tryGet(EntityRef),
        !.
    findRootForNestedDataset(DataSet, EntityRef) = findRootForNestedDataset(DataSet, ReducedPath) :-
        EntityRef >< [],
        not(EntityRef = [_]),
        !,
        ReducedPath = getEntityRefFromPath(EntityRef).
    findRootForNestedDataset(_, EntityRefOutside) = _ :-
        serviceException::userError("Could not find a Common Root for the Entities: ", EntityRefOutside).

predicates
    mergeRootCandidatesForNestedDataset : (tuple{string Root, string* EntityRef}*) -> tuple{string Root, string* EntityRef}.
clauses
    mergeRootCandidatesForNestedDataset([]) = tuple("", []) :-
        !.
    mergeRootCandidatesForNestedDataset([X]) = X :-
        !.
    mergeRootCandidatesForNestedDataset(RootCandidatesForNestedDataSet) = RootForNestedDataSet :-
        L =
            [ tuple(ParentEntityName, ParentEntityRef) ||
                tuple(_, EntityRef) in RootCandidatesForNestedDataSet,
                ParentEntityRef = tryDropLastListElem(EntityRef),
                ParentEntityName = entityModel:getReferredEntityNameFromEntityPath(ParentEntityRef)
            ],
        LL = list::removeDuplicates(L),
        RootForNestedDataSet = mergeRootCandidatesForNestedDataset(LL).

%=====================================================================================================
% Handle ISNULL
%=====================================================================================================
predicates
    genSQLIsNull : (exprEnvironment, expression, boolean Positive) -> string Result.
clauses
    genSQLIsNull(ENV, E, true) = string::concat(genSQLExpr(ENV, E), " IS NULL ").
    genSQLIsNull(ENV, E, false) = string::concat(genSQLExpr(ENV, E), " IS NOT NULL ").

%=====================================================================================================
% Handle Exists
%=====================================================================================================
predicates
    genSQLExists : (exprEnvironment, expression, boolean Positive) -> string Result.
clauses
    genSQLExists(ENV, attrRef(ExistsRef, _), Positive) = Result :-
        !,
        if alwaysExists(ExistsRef) then
            if Positive = true then
                Result = "1=1"
            else
                Result = "1=0"
            end if
        else
            if Positive = true then
                Test = " IS NOT NULL "
            else
                Test = " IS NULL "
            end if,
            ENV = env(:DataSet = DataSet | _),
            NestedEntityRef = ExistsRef,
            if tuple(_, NestedTableAlias) = DataSet:tryGet(NestedEntityRef) then
                ParentEntityRef = getEntityRefFromPath(NestedEntityRef),
                tuple(_, ParentTableAlias) = DataSet:get(ParentEntityRef),
                ParentEntityName = entityModel:getReferredEntityNameFromEntityPath(ParentEntityRef),
                ParentAttributeName = getAttributeNameFromPath(NestedEntityRef),
                ParentAttribute = entityModel:getAttribute(ParentEntityName, ParentAttributeName),
                NestedEntityName = entityModel:getReferredEntityNameFromEntityPath(NestedEntityRef),
                NestedEntity = entityModel:getEntity(NestedEntityName),
                if JOINLIST = ParentAttribute:multiColJoin and JOINLIST >< [] then
                else
                    NestedKeyAttributeName = NestedEntity:keyAttributeName,
                    NestedAttribute = entityModel:getAttribute(NestedEntityName, NestedKeyAttributeName),
                    JOINLIST = [join(ParentAttribute:sqlCol, NestedAttribute:sqlCol)]
                end if,
                TESTS =
                    [ JoinStr ||
                        join(ParentSQLCol, ChildSQLCol) in JOINLIST,
                        if ParentSQLCol = "" then
                            serviceException::internalError()
                        end if,
                        if ChildSQLCol = "" then
                            serviceException::internalError()
                        end if,
                        JoinStr =
                            string::format("%.\"%\" % AND %.\"%\" % ", ParentTableAlias, ParentSQLCol, Test, NestedTableAlias, ChildSQLCol, Test)
                    ],
                Result = string::concatWithDelimiter(Tests, "\n  AND ")
            else
                Result = "1=1"
            end if
        end if.
    genSQLExists(_, _, _) = _ :-
        serviceException::userError("'Exists' can only be used for direct references to attributes").

predicates
    alwaysExists : (string* EntityRef) determ.
clauses
    alwaysExists([]) :-
        !.
    alwaysExists([_]) :-
        !.
    alwaysExists([EntityName, AttributeName | Rest]) :-
        Attribute = entityModel:getAttribute(EntityName, AttributeName),
        Attribute:isNullable = false,
        Attribute:targetRowDoesAlwaysExists = true,
        tuple(DestEntity, _) = entityModel:tryGetReferEntity(EntityName, AttributeName),
        alwaysExists([DestEntity | Rest]).

%=====================================================================================================
% Handle Relations
%=====================================================================================================
predicates
    genSQLExprRelation : (exprEnvironment, expression Left, relationOp, expression Right) -> string Result.
clauses
    genSQLExprRelation(ENV, Left, RelationOp, Right) = Result :-
        ENV = env(:ParamTypeMap = PTM, :ParamValueMap = PVM, :Filter = Filter | _),
        if Left = colAlias(_) then
            tuple(LeftType, _) = calcExprType(Right, PTM)
        else
            tuple(LeftType, _) = calcExprType(Left, PTM)
        end if,
        if Right = colAlias(_) then
            tuple(RightType, _) = calcExprType(Left, PTM)
        else
            tuple(RightType, _) = calcExprType(Right, PTM)
        end if,
        % Use date (FromDate, ToDate) instead of datetime
        if LeftType = date and RightType = datetime and and_(ANDList) = Filter and periodFilter(_, _, _, _, FromDate, ToDate) in ANDList then
            if Right = value(datetime(_DT)) then
                RightNorm = if RelationOp = ge then FromDate else ToDate end if
            elseif Right = parameter(N) and datetime(_) = PVM:tryGet(N) then
                if RelationOp = ge and FromDate = value(From) then
                    PVM:set(N, From),
                    PTM:set(N, attribute::date)
                elseif ToDate = value(To) then
                    PVM:set(N, To),
                    PTM:set(N, attribute::date)
                end if,
                RightNorm = Right
            else
                RightNorm = Right
            end if,
            addToCache := false
        else
            RightNorm = Right
        end if,
        Result =
            if sqlServerType = oracle then
                if LeftType = datetime and RightType = date then
                    string::write("to_date(", genSQLExpr(ENV, Left), ", 'YYYY-MM-DD') ", convertRelationOPToString(RelationOp),
                        genSQLExpr(ENV, RightNorm))
                else
                    string::concat(genSQLExpr(ENV, Left), convertRelationOPToString(RelationOp), genSQLExpr(ENV, RightNorm))
                end if
            elseif sqlServerType = postgreSql and LeftType = datetime and RightType = date then
                string::write("CAST(", genSQLExpr(ENV, Left), " AS date) ", convertRelationOPToString(RelationOp), genSQLExpr(ENV, RightNorm))
            elseif LeftType = datetime and RightType = date then
                string::write("convert(date,", genSQLExpr(ENV, Left), ") ", convertRelationOPToString(RelationOp), genSQLExpr(ENV, RightNorm))
            else
                string::concat(genSQLExpr(ENV, Left), convertRelationOPToString(RelationOp), genSQLExpr(ENV, RightNorm))
            end if.

%=====================================================================================================
% Is_subnode_of
%
% SQL Example to find all subnodes of a given parent
%;WITH
%items AS (
%    SELECT ID, ParentID FROM vProjects where ParentID = 71301
%    UNION ALL
%    SELECT i.ID, i.ParentID FROM vProjects i
%    INNER JOIN items itms ON itms.ID = i.ParentID
%),
%items1 AS ( SELECT 71301 AS ID UNION ALL select ID from items)
%
%select * from vProjects
%where ID IN (select * from items1)
%=====================================================================================================
predicates
    genSQLExprIsSubNodeOf : (exprEnvironment, expression Attribute, expression ParentAttribute, expression Value) -> string Result.
clauses
    genSQLExprIsSubNodeOf(ENV, attrRef(Attribute, _), attrRef(ParentAttribute, _), ValueExpr) = Result :-
        !,
        ENV = env(:DataSet = DataSet | _),
        EntityRef = getEntityRefFromPath(Attribute),
        EntityName = entityModel:getReferredEntityNameFromEntityPath(EntityRef),
        IDAttributeName = getAttributeNameFromPath(Attribute),
        ParentAttributeName = getAttributeNameFromPath(ParentAttribute),
        TreeSQLTable = entityModel:getSQLTableName(EntityName),
        IDSQLColName = entityModel:getSQLColName(EntityName, IDAttributeName),
        ParentSQLColName = entityModel:getSQLColName(EntityName, ParentAttributeName),
        ExprList = if ValueExpr = value(list(List)) then [ value(list([X])) || X in List ] else [ValueExpr] end if,
        ResultList =
            [ Res ||
                Expr in ExprList,
                Value = genSQLExpr(ENV, Expr),
                tuple(_, EntityTableAliasName) = DataSet:get(EntityRef),
                ExpressionColRef = string::concat(EntityTableAliasName, ".\"", IDSQLColName, "\""),
                IAlias = getNewTableAlias(),
                ITMSAlias = getNewTableAlias(),
                ItemsAlias = getNewTableAlias(),
                Items1Alias = getNewTableAlias(),
                if sqlServerType = oracle then
                    registerCTEforGeneration(string::format(@"
%(VAL1, VAL2) AS (
    SELECT % as VAL1, % as VAL2 FROM % where % = %
    UNION ALL
    SELECT %.%, %.% FROM % %
    INNER JOIN % ON %.VAL1 = %.%)",
                            ItemsAlias, IDSQLColName, ParentSQLColName, TreeSQLTable, ParentSQLColName, Value, IAlias, IDSQLColName, IAlias,
                            ParentSQLColName, TreeSQLTable, IAlias, ItemsAlias, ItemsAlias, IAlias, ParentSQLColName)),
                    registerCTEforGeneration(
                        string::format("% AS ( SELECT % AS % FROM DUAL UNION ALL select VAL1 from %)", Items1Alias, Value, IDSQLColName, ItemsAlias))
                elseif sqlServerType = postgreSql then
                    % As the MS-SQL version, but with quoted names: PostgreSQL folds unquoted names to lower case
                    registerCTEforGeneration(string::format(@"
% AS (
    SELECT ""%"", ""%"" FROM ""%"" where ""%"" = %
    UNION ALL
    SELECT %.""%"", %.""%"" FROM ""%"" %
    INNER JOIN % % ON %.""%"" = %.""%"")",
                            ItemsAlias, IDSQLColName, ParentSQLColName, TreeSQLTable, ParentSQLColName, Value, IAlias, IDSQLColName, IAlias,
                            ParentSQLColName, TreeSQLTable, IAlias, ItemsAlias, ITMSAlias, ITMSAlias, IDSQLColName, IAlias, ParentSQLColName)),
                    registerCTEforGeneration(
                        string::format("% AS ( SELECT % AS \"%\" UNION ALL select \"%\" from %)", Items1Alias, Value, IDSQLColName, IDSQLColName,
                            ItemsAlias))
                else
                    registerCTEforGeneration(string::format(@"
% AS (
    SELECT %, % FROM % where % = %
    UNION ALL
    SELECT %.%, %.% FROM % %
    INNER JOIN % % ON %.% = %.%)",
                            ItemsAlias, IDSQLColName, ParentSQLColName, TreeSQLTable, ParentSQLColName, Value, IAlias, IDSQLColName, IAlias,
                            ParentSQLColName, TreeSQLTable, IAlias, ItemsAlias, ITMSAlias, ITMSAlias, IDSQLColName, IAlias, ParentSQLColName)),
                    registerCTEforGeneration(
                        string::format("% AS ( SELECT % AS % UNION ALL select % from %)", Items1Alias, Value, IDSQLColName, IDSQLColName, ItemsAlias))
                end if,
                Res = string::format("% IN (select * from %)", ExpressionColRef, Items1Alias)
            ],
        ResultTemp = if ResultList = [] then "1=1" else string::concatWithDelimiter(ResultList, " OR\n ") end if,
        Result = if list::length(ResultList) > 1 then string::concat("(", ResultTemp, ")") else ResultTemp end if.
    genSQLExprIsSubNodeOf(_, _, _, _) = _ :-
        serviceException::userError("Is subnode of can only be used with direct Attribute references").

%=====================================================================================================
% Temp tables materialised before the statement
%
% A list parameter reached the query as ( SELECT Value FROM OpenJson(@ParamNN) ). OPENJSON carries no
% statistics and no uniqueness, so the optimizer plans the whole query around a guessed row count -
% measured on Aegean_SuiteCMC (ContractPriceItem 63M rows) a report took 183 s that way. Materialising
% the same list in a temp table with a primary key took it to 15 s, because the key is what supplies
% both the row count and the uniqueness guarantee. A typed column without the key was no better
% (331 s), and a temp table without one no better than OPENJSON (187 s) - so the key is the point.
%
%   IF OBJECT_ID('tempdb..#initems01') IS NOT NULL DROP TABLE #initems01
%   CREATE TABLE #initems01 (Value nvarchar(3) COLLATE DATABASE_DEFAULT NOT NULL PRIMARY KEY)
%   INSERT INTO #initems01 (Value) SELECT DISTINCT CONVERT(nvarchar(3), Value) FROM OpenJson(@Param01)
%       WHERE LEN(Value) <= 3
%
% The width comes from the compared attribute, so the column cannot be wider than what it is compared
% against; the LEN guard then keeps a longer list value from being truncated into a false match. Such
% a value cannot equal anything in that column anyway, so dropping it is what IN and NOT IN both mean,
% and an empty temp table gives no matches and excludes nothing, which is the same answer again.
%=====================================================================================================
facts
    tempTables : setM{string} := setM_redBlack::new().

predicates
    registerTempTableForGeneration : (string TempTableStatements).
clauses
    registerTempTableForGeneration(TempTableStatements) :-
        tempTables:insert(TempTableStatements).

predicates
    getTempTableSQL : () -> string.
clauses
    getTempTableSQL() = Result :-
        if tempTables:isEmpty then
            Result = ""
        else
            % without NOCOUNT the INSERT row counts reach the driver ahead of the result set
            Result = string::concat("SET NOCOUNT ON\n", string::concatWithDelimiter([ X || X in tempTables ], "\n"), "\n")
        end if.

% The temp table column for a list compared against this attribute, when one can be given a primary
% key: a bounded string, or an integer. Anything else keeps the OpenJson form.
predicates
    tryGetTempTableColumnType : (expression Left) -> tuple{string SQLType, integer MaxLength, boolean IsString} determ.
clauses
    tryGetTempTableColumnType(attrRef(AttributeRef, _)) = Result :-
        sqlServerType = ms_sql,
        Attribute = entityModel:tryGetAttributeFromPath(AttributeRef),
        if Attribute:type = attribute::s then
            Length = Attribute:length,
            Length > 0,
            % 900 bytes is the index key limit, so 450 double-byte characters
            Length <= 450,
            Result = tuple(string::format("nvarchar(%)", Length), Length, true)
        elseif Attribute:type = attribute::i then
            Result = tuple("int", 0, false)
        else
            Attribute:type = attribute::bigint,
            Result = tuple("bigint", 0, false)
        end if.

%=====================================================================================================
% General handling of CTE Tables
%=====================================================================================================
facts
    cteTables : setM{string} := setM_redBlack::new().

predicates
    registerCTEforGeneration : (string CTEString).
clauses
    registerCTEforGeneration(CTEString) :-
        cteTables:insert(CTEString).

predicates
    getCTESQL : () -> tuple{string CTESQL, string OptionForCTE}.
clauses
    getCTESQL() = tuple(Result, OptionForCTE) :-
        if cteTables:isEmpty then
            Result = "",
            OptionForCTE = ""
        else
            % RECURSIVE is required in PostgreSQL when any CTE refers to itself, and lets the CTEs refer to each other in any order
            WithPart = if sqlServerType = oracle then "WITH" elseif sqlServerType = postgreSql then "WITH RECURSIVE" else ";WITH" end if,
            Result = string::concat(WithPart, string::concatWithDelimiter([ X || X in cteTables ], ",\n"), "\n"),
            OptionForCTE = if sqlServerType = ms_sql then "\nOPTION (MAXRECURSION 5000)" else "" end if
        end if.

%=====================================================================================================
% Code for handling the Enumerate Dates functionality
%=====================================================================================================
predicates
    genSQLEnumerateDates : (exprEnvironment, expression Filter, string PeriodType, integer PeriodLength).
clauses
    genSQLEnumerateDates(ENV, Filter, PeriodType, PeriodLength) :-
        if and_(ANDList) = Filter and periodFilter(FromExpr, ToExpr, _, _, _, _) in ANDList then
        else
            serviceException::frontendError("When using #EnumerateDates Period Filter must be used also")
        end if,
        EnumDatesCTE =
            if sqlServerType = oracle then
                getSQLEnumerateDatesOracle(ENV, PeriodType, PeriodLength, FromExpr, ToExpr)
            elseif sqlServerType = postgreSql then
                getSQLEnumerateDatesPostgreSql(ENV, PeriodType, PeriodLength, FromExpr, ToExpr)
            else
                getSQLEnumerateDatesMSSQL(ENV, PeriodType, PeriodLength, FromExpr, ToExpr)
            end if,
        registerCTEforGeneration(EnumDatesCTE).

predicates
    getSQLEnumerateDatesOracle : (exprEnvironment, string PeriodType, integer PeriodLength, expression FromExpr, expression ToExpr)
        -> string EnumDatesCTE.
clauses
    getSQLEnumerateDatesOracle(Env, PeriodType, PeriodLength, FromExpr, ToExpr) = EnumDatesCTE :-
        if FromExpr = aql::null then
            PeriodStart = "sys_extract_utc(systimestamp)"
        else
            F = genSQLExpr(Env, FromExpr),
            PeriodStart =
                if string::hasPrefix(F, "to_timestamp", _) or string::hasPrefix(F, ":Param", _) then
                    F
                else
                    string::format("to_timestamp(%, 'YYYY-MM-DD hh24:mi:ss.FF')", F)
                end if
        end if,
        if ToExpr = aql::null then
            PeriodEnd = "sys_extract_utc(systimestamp)"
        else
            To = genSQLExpr(Env, ToExpr),
            PeriodEnd =
                if string::hasPrefix(To, "to_timestamp", _) or string::hasPrefix(To, ":Param", _) then
                    To
                else
                    string::format("to_timestamp(%, 'YYYY-MM-DD hh24:mi:ss.FF')", To)
                end if
        end if,
        PeriodInterval = getPeriodIntervalOracle(PeriodType, PeriodLength),
        EnumDatesCTE = string::format(@"
EnumerateDates(Val)
AS     (SELECT % AS Val FROM DUAL
        UNION ALL
        SELECT (Val + %)
        FROM   EnumerateDates
        WHERE  (Val + %) < %
       )",
                PeriodStart, PeriodInterval, PeriodInterval, PeriodEnd).

class predicates
    getPeriodIntervalOracle : (string PeriodType, integer PeriodLength) -> string PeriodInterval.
clauses
    getPeriodIntervalOracle("week", _) = "interval '7' day" :-
        !.
    getPeriodIntervalOracle("quarter", _) = "interval '3' month" :-
        !.
    getPeriodIntervalOracle(PeriodType, PeriodLength) = string::format("interval '%' %", PeriodLength, PeriodType).

predicates
    getSQLEnumerateDatesMSSQL : (exprEnvironment, string PeriodType, integer PeriodLength, expression FromExpr, expression ToExpr)
        -> string EnumDatesCTE.
clauses
    getSQLEnumerateDatesMSSQL(Env, PeriodType, PeriodLength, FromExpr, ToExpr) = EnumDatesCTE :-
        PeriodStart = if FromExpr = aql::null then "getutcdate()" else genSQLExpr(Env, FromExpr) end if,
        PeriodEnd = if ToExpr = aql::null then "getutcdate()" else genSQLExpr(Env, ToExpr) end if,
        EnumDatesCTE = string::format(@"
_EnumerateDates
AS     (SELECT convert(datetime2, %) AS Val
        UNION ALL
        SELECT DATEADD(%, %, Val)
        FROM   _EnumerateDates
        WHERE  DATEADD(%, %, Val) < %
       )",
                PeriodStart, PeriodType, PeriodLength, PeriodType, PeriodLength, PeriodEnd).

predicates
    getSQLEnumerateDatesPostgreSql : (exprEnvironment, string PeriodType, integer PeriodLength, expression FromExpr, expression ToExpr)
        -> string EnumDatesCTE.
clauses
    getSQLEnumerateDatesPostgreSql(Env, PeriodType, PeriodLength, FromExpr, ToExpr) = EnumDatesCTE :-
        PeriodStart = if FromExpr = aql::null then "(now() AT TIME ZONE 'UTC')" else genSQLExpr(Env, FromExpr) end if,
        PeriodEnd = if ToExpr = aql::null then "(now() AT TIME ZONE 'UTC')" else genSQLExpr(Env, ToExpr) end if,
        PeriodInterval =
            if PeriodType = "quarter" then
                string::format("interval '% month'", 3 * PeriodLength)
            else
                string::format("interval '% %'", PeriodLength, PeriodType)
            end if,
        % The table name is quoted as in genTableRefORFunctionCall; the column is unquoted (folds to val) as in genSQLAttrRef
        EnumDatesCTE = string::format(@"
""_EnumerateDates""(Val)
AS     (SELECT CAST(% AS timestamp) AS Val
        UNION ALL
        SELECT Val + %
        FROM   ""_EnumerateDates""
        WHERE  Val + % < CAST(% AS timestamp)
       )",
                PeriodStart, PeriodInterval, PeriodInterval, PeriodEnd).

class predicates
    getPeriodTypeFromEnumAttribute : (string Attr, string PeriodType [out], integer PeriodLength [out]).
clauses
    getPeriodTypeFromEnumAttribute("Years", "year", 1) :-
        !.
    getPeriodTypeFromEnumAttribute("Years_StartOfPeriod", "year", 1) :-
        !.
    getPeriodTypeFromEnumAttribute("Quarters", "quarter", 1) :-
        !.
    getPeriodTypeFromEnumAttribute("Quarters_StartOfPeriod", "quarter", 1) :-
        !.
    getPeriodTypeFromEnumAttribute("Months", "month", 1) :-
        !.
    getPeriodTypeFromEnumAttribute("Months_StartOfPeriod", "month", 1) :-
        !.
    getPeriodTypeFromEnumAttribute("Weeks", "week", 1) :-
        !.
    getPeriodTypeFromEnumAttribute("Weeks_StartOfPeriod", "week", 1) :-
        !.
    getPeriodTypeFromEnumAttribute("Days", "day", 1) :-
        !.
    getPeriodTypeFromEnumAttribute("Days_StartOfPeriod", "day", 1) :-
        !.
    getPeriodTypeFromEnumAttribute("Hours", "hour", 1) :-
        !.
    getPeriodTypeFromEnumAttribute("Hours_StartOfPeriod", "hour", 1) :-
        !.
    getPeriodTypeFromEnumAttribute("Minutes", "minute", 1) :-
        !.
    getPeriodTypeFromEnumAttribute("Minutes_StartOfPeriod", "minute", 1) :-
        !.
    getPeriodTypeFromEnumAttribute("15Minutes", "minute", 15) :-
        !.
    getPeriodTypeFromEnumAttribute("15Minutes_StartOfPeriod", "minute", 15) :-
        !.
    getPeriodTypeFromEnumAttribute("20Minutes", "minute", 20) :-
        !.
    getPeriodTypeFromEnumAttribute("20Minutes_StartOfPeriod", "minute", 20) :-
        !.
    getPeriodTypeFromEnumAttribute("30Minutes", "minute", 30) :-
        !.
    getPeriodTypeFromEnumAttribute("30Minutes_StartOfPeriod", "minute", 30) :-
        !.
    getPeriodTypeFromEnumAttribute("Seconds", "second", 1) :-
        !.
    getPeriodTypeFromEnumAttribute("Seconds_StartOfPeriod", "second", 1) :-
        !.
    getPeriodTypeFromEnumAttribute(Attr, _, _) :-
        serviceException::internalError(Attr).

predicates
    getEnumerateDatesInfo : (dataSet, colspec*) -> tuple{string EnumerateDatesPeriodType, integer PeriodLength, string EnumerateDatesPeriodAttribute}
        determ.
clauses
    getEnumerateDatesInfo(DataSet, ColSpecs) = tuple(EnumerateDatesPeriodType, PeriodLength, EnumerateDatesPeriodAttribute) :-
        tuple(_, tuple("#EnumerateDates", _EnumerateDatesTableAlias)) in DataSet,
        !,
        EnumerateDatesPeriodAttributesUsed =
            list::removeDuplicates(
                [ EnumerateDatesPeriodAttribute ||
                    col(_, E, _, _) in ColSpecs,
                    AttributeRef = extractAttributeRefsFromExpression_nd(E, include_Aggregation),
                    AttributeRef = ["#EnumerateDates" | Attribs],
                    EnumerateDatesPeriodAttribute = Attribs:list::tryHead() otherwise "Days"
                ]),
        if [EnumerateDatesPeriodAttribute] = EnumerateDatesPeriodAttributesUsed then
            getPeriodTypeFromEnumAttribute(EnumerateDatesPeriodAttribute, EnumerateDatesPeriodType, PeriodLength)
        else
            serviceException::frontendError("When using #EnumerateDates only one Period type can be used in a query")
        end if.

%=====================================================================================================
% User Specified Inervals
% CASE
%   WHEN T_1."HoursToFirstAnswer" < 1 THEN '1h'
%   WHEN T_1."HoursToFirstAnswer" < 4 THEN '4h'
%   WHEN T_1."HoursToFirstAnswer" < 96 THEN '4days'
% ELSE 'More!' END
%=====================================================================================================
predicates
    genSQLExprUserDefIntervals : (exprEnvironment, expression, aql::value* ReturnValues, aql::value* IntervalValues) -> string Result.
clauses
    genSQLExprUserDefIntervals(ENV, E, ReturnValues, IntervalValues) = Result :-
        if LastReturn = list::tryGetLast(ReturnValues) then
            ExprSQLStr = genSQLExpr(ENV, E),
            PairList = list::zip(IntervalValues, dropLastListElem(ReturnValues)),
            MiddleList =
                [ string::format("\n  WHEN % < % THEN %", ExprSQLStr, genSQLValue(Val), genSQLValue(Return)) || tuple(Val, Return) in PairList ],
            LastElem =
                if tuple(ValLast, _) = list::tryGetLast(PairList) then
                    [string::format("\n  WHEN % >= % THEN %", ExprSQLStr, genSQLValue(ValLast), genSQLValue(LastReturn))]
                else
                    []
                end if,
            Middle = string::concatList(list::append(MiddleList, LastElem)),
            Result = string::concat(" CASE", Middle, " END ")
        else
            serviceException::frontendError("Empty list on Intervals is not allowed")
        end if.

%=====================================================================================================
% AQL Values
%2DO: We need to support passing Lists by parameter to the SQL server
%  Declare @list NVARCHAR(MAX) = 'Denmark,Belgium,Greece,United Kingdom'
%  SELECT value FROM STRING_SPLIT(@list, ',')
%=====================================================================================================
predicates
    genSQLValue : (aql::value) -> string Result.
clauses
    genSQLValue(aql::null) = "NULL".
        % Entity model expressions may store a string literal with its apostrophes included ({"str":"'Y'"}),
        % so strip them and let the value be escaped like any other instead of splicing it in.
    genSQLValue(s(S)) = genSQLValue(s(string::subString(S, 1, string::length(S) - 2))) :-
        string::length(S) >= 2,
        '\'' = string::frontChar(S),
        '\'' = string::lastChar(S),
        !.
    genSQLValue(s(S)) = string::concat(SQLStringPrefix, "'", string::replaceAll(S, "'", "''"), "'") :-
        if sqlServerType = ms_sql and S <> "" and string::frontChar(S) <> '<' then
            % check if string contains Chinese/Japanese/Korean/etc. symbols
            CharList = string::toCharList(S),
            L =
                [ 1 ||
                    Char in CharList,
                    Char >= '\u0255'
                ],
            SQLStringPrefix = if L <> [] then "N" else "" end if
        else
            SQLStringPrefix = ""
        end if.
    genSQLValue(i(I)) = toString(I).
    genSQLValue(bigint(BI)) = toString(BI).
    genSQLValue(r(R)) = toString(R).
    genSQLValue(b(true)) = "1".
    genSQLValue(b(false)) = "0".
    genSQLValue(date(S)) = string::concat("CAST('", string::replaceAll(S, "'", "''"), "' AS date)") :-
        % PostgreSQL: a plain quoted literal has no type of its own (it would be text in a select list)
        sqlServerType = postgreSql,
        !.
    genSQLValue(date(S)) = string::concat("'", string::replaceAll(S, "'", "''"), "'").
    genSQLValue(time(S)) = string::concat("CAST('", string::replaceAll(S, "'", "''"), "' AS time)") :-
        sqlServerType = postgreSql,
        !.
    genSQLValue(time(S)) = string::concat("'", string::replaceAll(S, "'", "''"), "'").
    genSQLValue(datetime(DateTime)) =
        if sqlServerType = oracle then
            string::concat("to_timestamp('", timeZones::formatDateTimeForSQL(dbZoneID, DateTime), "'", ", 'YYYY-MM-DD hh24:mi:ss.FF') ")
        elseif sqlServerType = postgreSql then
            string::concat("CAST('", timeZones::formatDateTimeForSQL(dbZoneID, DateTime), "' AS timestamp)")
        else
            string::concat("'", timeZones::formatDateTimeForSQL(dbZoneID, DateTime), "'")
        end if.
    genSQLValue(list(L)) =
        if sqlServerType = oracle and list::length(L) > maxListLenForOracle then
            string::concat("(", string::concatWithDelimiter([ string::concat("(", genSQLValue(X), ", 0)") || X in L ], ", "), ")")
        else
            string::concat("(", string::concatWithDelimiter([ genSQLValue(X) || X in L ], ", "), ")")
        end if.

%=====================================================================================================
% Functions
%=====================================================================================================
predicates
    genSQLExprFunction : (exprEnvironment, string FunctionName, expression* Arguments) -> string Result.
clauses
    genSQLExprFunction(ENV, "idiv", [Left, Right]) = string::concat("(", genSQLExpr(ENV, Left), "/", genSQLExpr(ENV, Right), ")") :-
        !.
    genSQLExprFunction(ENV, "/", [Left, Right]) =
            if sqlServerType = ms_sql then
                string::concat("(convert(float,", genSQLExpr(ENV, Left), ")/nullif(", genSQLExpr(ENV, Right), ",0))")
            else
                string::concat("(cast(", genSQLExpr(ENV, Left), " as float)/nullif(", genSQLExpr(ENV, Right), ",0))")
            end if :-
        !.
    genSQLExprFunction(ENV, "~", [Left, Right]) = string::concat("(", genSQLExpr(ENV, Left), XOrOp, genSQLExpr(ENV, Right), ")") :-
        % bitwise xor: ^ is power in PostgreSQL, # is xor
        XOrOp = if sqlServerType = postgreSql then "#" else "^" end if,
        !.

    genSQLExprFunction(ENV, OP, [Left, Right]) = string::concat("(", genSQLExpr(ENV, Left), OP, genSQLExpr(ENV, Right), ")") :-
        OP in ["+", "-", "*", "|", "&", "<", "<=", "=", ">", ">=", "<>", "!="],
        !.

    genSQLExprFunction(ENV, "ismember", [E1, E2]) = Result :-
        !,
        if E2 = value(list([])) or E2 = value(aql::null) then
            E = genSQLExpr(ENV, E1),
            Result = string::format(" % != % ", E, E)
        else
            Result =
                if E2 = value(list(_)) then
                    string::format(" % IN % ", genSQLExpr(ENV, E1), genSQLExpr(ENV, E2))
                else
                    string::format(" % IN (%) ", genSQLExpr(ENV, E1), genSQLExpr(ENV, E2))
                end if
        end if.
    genSQLExprFunction(ENV, "callfunction", ArgumentList) = Result :-
        ArgumentList = [value(s(Name)), _ | ArgList],
        !,
        Counter = varM_integer::new(1),
        ArgListStr =
            [ X ||
                _A in ArgList,
                X = string::format("%%%d", Counter:value),
                Counter:inc
            ],
        % PostgreSQL has no dbo schema; the function is found through the search_path
        SchemaPrefix = if sqlServerType = postgreSql then "" else "dbo." end if,
        Template = string::concat(SchemaPrefix, Name, "(", string::concatWithDelimiter(ArgListStr, ","), ")"),
        ArgListGenerated = [ genSQLExpr(ENV, E) || E in ArgList ],
        Result = exprRepository::genSQLFromTemplate(Name, Template, ArgListGenerated, sqlServerType).

    genSQLExprFunction(ENV, "getdate", [E | RestParms]) = ResultNorm :-
        if RestParms <> [] then
            [value(s(TZName))] = RestParms
        else
            ENV = env(:TimeZone = TZName | _)
        end if,
        !,
        SQLEXPR = genSQLExpr(ENV, E),
        tuple(Result, _ColAlias) = convertToNewTZ(datetime, dbZoneName, TZName, SQLEXPR),
        ResultNorm =
            if sqlServerType = ms_sql then
                string::concat("convert(date,", Result, ")")
            elseif sqlServerType = postgreSql then
                string::concat("CAST(", Result, " AS date)")
            else
                string::concat("to_char(", Result, ", 'YYYY-MM-DD')")
            end if.

    genSQLExprFunction(ENV, "gettime", [E]) = ResultNorm :-
        !,
        ENV = env(:TimeZone = TZName | _),
        SQLEXPR = genSQLExpr(ENV, E),
        tuple(Result, _ColAlias) = convertToNewTZ(datetime, dbZoneName, TZName, SQLEXPR),
        ResultNorm =
            if sqlServerType = ms_sql then
                string::concat("convert(time,", Result, ")")
            elseif sqlServerType = postgreSql then
                string::concat("CAST(", Result, " AS time)")
            else
                string::concat("to_char(", Result, ", 'HH24:MI:SS')")
            end if.

    genSQLExprFunction(ENV, Name, ArgumentList) = Result :-
        Name = "todatetime",
        NoOfArguments = list::length(ArgumentList),
        Template = exprRepository::tryGetTemplate(Name, NoOfArguments, sqlServerType),
        !,
        ArgListGenerated = [ genSQLExpr(ENV, E) || E in ArgumentList ],
        ResultTmp = exprRepository::genSQLFromTemplate(Name, Template, ArgListGenerated, sqlServerType),
        ENV = env(:TimeZone = TZName | _),
        tuple(Result, _ColAlias) = convertToNewTZ(datetime, TZName, dbZoneName, ResultTmp).

    genSQLExprFunction(ENV, Name, ArgumentList) = Result :-
        % special case for isNull(null, <datetime>): first parameter should be converted to <datetime> if there is TZ to TZ conversion for the second parameter
        Name = "isnull",
        NoOfArguments = list::length(ArgumentList),
        sqlServerType = ms_sql,
        NoOfArguments = 2,
        ArgumentList = [FirstExpr, SecondExpr],
        Template = exprRepository::tryGetTemplate(Name, NoOfArguments, sqlServerType),
        !,
        ArgListGenerated = varM{string*}::new([]),
        ArgListGenerated:value := [ genSQLExpr(ENV, E) || E in ArgumentList ],
        ENV = env(:ParamTypeMap = PTM | _),
        tuple(FirstExprType, _) = calcExprType(FirstExpr, PTM),
        tuple(SecondExprType, _) = calcExprType(SecondExpr, PTM),
        if FirstExprType <> datetime and SecondExprType = datetime then
            SQLType = attributeType2SQLType(SecondExprType, ms_sql),
            FirstExprNorm = string::format("convert(%s,%s)", SQLType, list::nth(0, ArgListGenerated:value)),
            ArgListGenerated:value := list::setNth(0, ArgListGenerated:value, FirstExprNorm)
        end if,
        Result = exprRepository::genSQLFromTemplate(Name, Template, ArgListGenerated:value, sqlServerType).

    genSQLExprFunction(ENV, Name, ArgumentList) = Result :-
        NoOfArguments = list::length(ArgumentList),
        Template = exprRepository::tryGetTemplate(Name, NoOfArguments, sqlServerType),
        !,
        ArgListGenerated = [ genSQLExpr(ENV, E) || E in ArgumentList ],
        Result = exprRepository::genSQLFromTemplate(Name, Template, ArgListGenerated, sqlServerType).
    genSQLExprFunction(ENV, FunctionName, Arguments) =
        if exprRepository::isFunctionDefined(string::toLowerCase(FunctionName)) then
            string::concat(FunctionName, "(", string::concatWithDelimiter([ genSQLExpr(ENV, E) || E in Arguments ], ", "), ")")
        elseif sqlServerType <> ms_sql then
            string::concat(FunctionName, "(", string::concatWithDelimiter([ genSQLExpr(ENV, E) || E in Arguments ], ", "), ")")
        else
            string::concat("dbo.", FunctionName, "(", string::concatWithDelimiter([ genSQLExpr(ENV, E) || E in Arguments ], ", "), ")")
        end if.

%=====================================================================================================
% Expand Period Filter to AQL Filter expressions
%=====================================================================================================
predicates
    convPeriodFilterToExpressions : (exprEnvironment, expression) -> expression.
clauses
    convPeriodFilterToExpressions(Env, Expression) = ConvertedExpression :-
        ConvertedExpression =
            convExpr(Expression,
                { (periodFilter(From, To, TimePartFilters, PeriodFilterControl, FromDate, ToDate)) =
                    convPeriodFilterToExpr(ENV, From, To, TimePartFilters, PeriodFilterControl, FromDate, ToDate)
                }).

predicates
    convPeriodFilterToExpr : (exprEnvironment, expression From, expression To, timepartFilter*, periodFilterControl, expression FromDate,
        expression ToDate) -> expression Result.
clauses
    convPeriodFilterToExpr(ENV, From, To, TimePartFilters, PeriodFilterControl, _, _) = Result :-
        %
        ENV = env(:DataSet = DataSet, :EnumerateDatesPeriodAttribute = EnumerateDatesPeriodAttribute | _),
        PeriodFilters =
            [ Filter ||
                if PeriodFilterControl = periodFilterControl(PeriodItems) then
                    Item in PeriodItems,
                    Item == expanded(E, PeriodAttributeType),
                    DeepFiltering = true
                    % Note backtracking delivers all results
                elseif tuple(EntityRef, EntityNameLocal) = getEntitiesInDataSetShortestFirst_nd(DataSet) and
                    entityModel:getPeriodAttributes_nd(EntityNameLocal, _, _)
                then
                    % Find the Top entity that has Period attributes; note backtracking delivers both Start and End attributes
                    entityModel:getPeriodAttributes_nd(EntityNameLocal, AttributeName, PeriodAttributeType),
                    E = attrRef(list::append(EntityRef, [AttributeName]), getKey),
                    DeepFiltering = false
                else
                    fail
                end if,
                %
                % First Retrive normal Period Filtering by FROM, TO
                (Filter = tryGetRelevantPeriodFilterExpression(E, PeriodAttributeType, From, To, DeepFiltering)
                    or % Then filter on the TimeParts, ignore Period Entities for now...
                    timepartFilter(TimepartKind, TimePartValues) in TimePartFilters and
                    % Timepart Filtering for 'Event' type entities
                    if PeriodAttributeType = attribute::event then
                        Filter = in_(timepart(E, TimepartKind), value(list(TimePartValues)), DeepFiltering)
                    else
                        fail
                    end if)
            ],
        if EnumerateDatesPeriodAttribute >< "" then
            if tuple(EnumerateDatesPeriodAttribute, FunctionName, Period, StartPoint) in
                    [
                        tuple("Years", "addyears", -1, false),
                        tuple("Years_StartOfPeriod", "addyears", 1, true),
                        tuple("Quarters", "addquarters", -1, false),
                        tuple("Quarters_StartOfPeriod", "addquarters", 1, true),
                        tuple("Months", "addmonths", -1, false),
                        tuple("Months_StartOfPeriod", "addmonths", 1, true),
                        tuple("Weeks", "addweeks", -1, false),
                        tuple("Weeks_StartOfPeriod", "addweeks", 1, true),
                        tuple("Days", "adddays", -1, false),
                        tuple("Days_StartOfPeriod", "adddays", 1, true),
                        tuple("Hours", "addhours", -1, false),
                        tuple("Hours_StartOfPeriod", "addhours", 1, true),
                        tuple("Minutes", "addminutes", -1, false),
                        tuple("Minutes_StartOfPeriod", "addminutes", 1, true),
                        tuple("15Minutes", "addminutes", -15, false),
                        tuple("15Minutes_StartOfPeriod", "addminutes", 15, true),
                        tuple("20Minutes", "addminutes", -20, false),
                        tuple("20Minutes_StartOfPeriod", "addminutes", 20, true),
                        tuple("30Minutes", "addminutes", -30, false),
                        tuple("30Minutes_StartOfPeriod", "addminutes", 30, true),
                        tuple("Seconds", "addseconds", -1, false),
                        tuple("Seconds_StartOfPeriod", "addseconds", 1, true)
                    ]
            then
            else
                serviceException::internalError()
            end if,
            EnumDatesValue = attrRef(["#EnumerateDates", EnumerateDatesPeriodAttribute], getLinkedValue),
            EnumDatesValueEndPreviousPeriod = aql::function(FunctionName, [aql::value(aql::i(Period)), EnumDatesValue]),
            EnumDatesValueStartNextPeriod = aql::function(FunctionName, [aql::value(aql::i(Period)), EnumDatesValue]),
            EnumDatesFilters =
                [ Filter ||
                    tuple(EntityRef, EntityName) = getEntitiesInDataSet_nd(DataSet),
                    Entity = entityModel:getEntity(EntityName),
                    if tuple(PeriodStartCol, A1) in Entity:attributes and A1:periodAttributeType = from_ and
                        tuple(PeriodEndCol, A2) in Entity:attributes and A2:periodAttributeType = to and
                        not(isInPeriodFilterControlAsEvent(list::append(EntityRef, [PeriodStartCol]), PeriodFilterControl))
                    then
                        EXPRStart = attrRef(list::append(EntityRef, [PeriodStartCol]), getLinkedValue),
                        EXPREnd = attrRef(list::append(EntityRef, [PeriodEndCol]), getLinkedValue),
                        Filter =
                            if StartPoint = false then
                                and_(
                                    [
                                        addNullCheckIFNullable(EXPRStart, relation(EnumDatesValue, aql::ge, EXPRStart, true)),
                                        addNullCheckIFNullable(EXPREnd, relation(EnumDatesValueEndPreviousPeriod, aql::lt, EXPREnd, true))
                                    ])
                            else
                                and_(
                                    [
                                        addNullCheckIFNullable(EXPRStart, relation(EnumDatesValue, aql::lt, EXPREnd, true)),
                                        addNullCheckIFNullable(EXPREnd, relation(EnumDatesValueStartNextPeriod, aql::ge, EXPRStart, true))
                                    ])
                            end if
                    elseif tuple(EventCol, A1) in Entity:attributes and A1:periodAttributeType = event
                        or tuple(EventCol, A1) in Entity:attributes and
                        isInPeriodFilterControlAsEvent(list::append(EntityRef, [EventCol]), PeriodFilterControl)
                    then
                        EXPRDateTime = attrRef(list::append(EntityRef, [EventCol]), getLinkedValue),
                        Filter =
                            if StartPoint = false then
                                and_(
                                    [
                                        addNullCheckIFNullable(EXPRDateTime, relation(EnumDatesValue, aql::ge, EXPRDateTime, true)),
                                        addNullCheckIFNullable(EXPRDateTime, relation(EnumDatesValueEndPreviousPeriod, aql::lt, EXPRDateTime, true))
                                    ])
                            else
                                and_(
                                    [
                                        addNullCheckIFNullable(EXPRDateTime, relation(EXPRDateTime, aql::ge, EnumDatesValue, true)),
                                        addNullCheckIFNullable(EXPRDateTime, relation(EXPRDateTime, aql::lt, EnumDatesValueStartNextPeriod, true))
                                    ])
                            end if
                    else
                        fail
                    end if
                ]
        else
            EnumDatesFilters = []
        end if,
        Filters = list::append(PeriodFilters, EnumDatesFilters),
        Result = if Filters = [] then aql::null else and_(Filters) end if.

predicates
    isInPeriodFilterControlAsEvent : (string* AttrRef, periodFilterControl PeriodFilterControl) determ.
clauses
    isInPeriodFilterControlAsEvent(AttrRef, PeriodFilterControl) :-
        PeriodFilterControl = periodFilterControl(PeriodItems),
        L =
            [ 1 ||
                Item in PeriodItems,
                Item = expanded(attrRef(A, _), event),
                AttrRef = A
            ],
        L <> [].

predicates
    addNullCheckIFNullable : (expression CheckIfNullable, expression SecondExpression) -> expression Result.
clauses
    addNullCheckIFNullable(MaybeNullableExpr, SecondExpression) = SecondExpression :-
        neverNull(MaybeNullableExpr),
        !.
    addNullCheckIFNullable(MaybeNullableExpr, SecondExpression) = or_([isnull(MaybeNullableExpr, true), SecondExpression]).

%
% See if the Actual period Filtering with combinations of (From,To) is relevant for the given attribute period types
predicates
    tryGetRelevantPeriodFilterExpression : (expression EXPR, periodAttributeType, expression PeriodFilterFrom, expression PeriodFilterTo,
        boolean DeepFiltering) -> expression Result determ.
clauses
    tryGetRelevantPeriodFilterExpression(EXPR, attribute::from_, _From, To, DeepFiltering) =
            addNullCheckIFNullable(EXPR, relation(EXPR, lt, To, DeepFiltering)) :-
        To >< aql::null,
        !.

    tryGetRelevantPeriodFilterExpression(EXPR, attribute::to, From, _To, DeepFiltering) =
            addNullCheckIFNullable(EXPR, relation(EXPR, ge, From, DeepFiltering)) :-
        From >< aql::null,
        !.

    tryGetRelevantPeriodFilterExpression(EXPR, attribute::event, From, To, DeepFiltering) = relation(EXPR, lt, To, DeepFiltering) :-
        From = aql::null,
        To >< aql::null,
        !.

    tryGetRelevantPeriodFilterExpression(EXPR, attribute::event, From, To, DeepFiltering) = relation(EXPR, ge, From, DeepFiltering) :-
        To = aql::null,
        From >< aql::null,
        !.

    tryGetRelevantPeriodFilterExpression(EXPR, attribute::event, From, To, DeepFiltering) =
            and_([relation(EXPR, ge, From, DeepFiltering), relation(EXPR, lt, To, DeepFiltering)]) :-
        To >< aql::null,
        From >< aql::null.

%=====================================================================================================
% Gen SQL for CalenderPerios Expression
%=====================================================================================================
predicates
    genSQLExprCalendarPeriods : (exprEnvironment, expression E, timepartKind, intervalPoint Point, integer FirstDayOfWeek,
        integer FirstMonthOfFiscalYear, string TimeZone) -> string Result.
clauses
    genSQLExprCalendarPeriods(ENV, E, TimepartKind, Point, FirstDayOfWeek, FirstMonthOfFiscalYear, TimeZoneFromFunction) = Result :-
        ENV = env(:TimeZone = TimeZoneFromEnv, :ParamTypeMap = PTM | _),
        TZ = if TimeZoneFromFunction = "" then TimeZoneFromEnv else TimeZoneFromFunction end if,
        tuple(ExprType, _) = calcExprType(E, PTM),
        tuple(InnerExpressionInTargetTZ, ColAlias) = convertToNewTZ(ExprType, dbZoneName, TZ, genSQLExpr(ENV, E), false),
        if ColAlias >< "" then
            CalendarPeriodExpression =
                genCalendarPeriodExpression(TimepartKind, ColAlias, localeInfo(FirstDayOfWeek, FirstMonthOfFiscalYear), ExprType),
            NewColAlias = getNewColAliasType(datetime),
            ResultInTZ =
                string::format("(SELECT % AS % FROM  %  % )", CalendarPeriodExpression, NewColAlias, InnerExpressionInTargetTZ, getNewTableAlias())
        else
            ResultInTZ =
                genCalendarPeriodExpression(TimepartKind, InnerExpressionInTargetTZ, localeInfo(FirstDayOfWeek, FirstMonthOfFiscalYear), ExprType)
        end if,
        SQLWIthPointAdjustment = genPointAdjustment(Point, TimepartKind, ResultInTZ),
        tuple(Result, _) = convertToNewTZ(ExprType, TZ, dbZoneName, SQLWIthPointAdjustment, false).

%
% Group timestamps into the following periods:
% year; yearfiscal; halfyear; halfyearfiscal; quarter; quarterfiscal; month; week; day; hour; minute; second; millisecond.
%
domains
    localeInfo = localeInfo(integer FirstDayOfWeek, integer FirstMonthOfFiscalYear).

predicates
    genCalendarPeriodExpression : (timepartKind, string ColAlias, localeInfo, attributetype) -> string Result.
clauses
    genCalendarPeriodExpression(TimePartKind, ColAlias, LocaleInfo, Type) = Result :-
        validateCalendarPeriodExpression(TimePartKind, Type),
        Result =
            if sqlServerType = oracle then
                genCalendarPeriodExpressionOracle(TimePartKind, ColAlias, LocaleInfo, Type)
            elseif sqlServerType = postgreSql then
                genCalendarPeriodExpressionPostgreSql(TimePartKind, ColAlias, LocaleInfo, Type)
            else
                genCalendarPeriodExpressionMSSQL(TimePartKind, ColAlias, LocaleInfo, Type)
            end if.

class predicates
    validateCalendarPeriodExpression : (timepartKind, attributetype).
clauses
    validateCalendarPeriodExpression(TimePartKind, time) :-
        not(TimePartKind in [hour, minute, second]),
        !,
        serviceException::userErrorF("Not supported Period (%s) for 'time'", toString(TimePartKind)).
    validateCalendarPeriodExpression(TimePartKind, date) :-
        TimePartKind in [hour, minute, second],
        !,
        serviceException::userErrorF("Not supported Period (%s) for 'date'", toString(TimePartKind)).
    validateCalendarPeriodExpression(_, _).

class predicates
    genCalendarPeriodExpressionMSSQL : (timepartKind, string ColAlias, localeInfo, attributetype) -> string Result.
clauses
    genCalendarPeriodExpressionMSSQL(hour, ColAlias, _, time) = string::format("TIMEFROMPARTS( DATEPART(hour, %), 0, 0, 0, 0)", ColAlias) :-
        !.
    genCalendarPeriodExpressionMSSQL(minute, ColAlias, _, time) = string::format("TIMEFROMPARTS( 0, DATEPART(minute, %), 0, 0, 0)", ColAlias) :-
        !.
    genCalendarPeriodExpressionMSSQL(second, ColAlias, _, time) = string::format("TIMEFROMPARTS( 0, 0, DATEPART(second, %), 0, 0)", ColAlias) :-
        !.
    genCalendarPeriodExpressionMSSQL(year, ColAlias, _, _) = string::format("DATETIMEFROMPARTS( YEAR(%), 1, 1, 0, 0, 0, 0 )", ColAlias) :-
        !.
    genCalendarPeriodExpressionMSSQL(yearfiscal, ColAlias, localeInfo(_, FirstMonthOfFiscalYear), _) =
            string::format(
                "IIF(MONTH(%)>=%,DATETIMEFROMPARTS( YEAR(%), %, 1, 0, 0, 0, 0 ),DATEADD(year,-1,DATETIMEFROMPARTS( YEAR(%), %, 1, 0, 0, 0, 0 )))",
                ColAlias, FirstMonthOfFiscalYear, ColAlias, FirstMonthOfFiscalYear, ColAlias, FirstMonthOfFiscalYear) :-
        !.
    genCalendarPeriodExpressionMSSQL(halfyear, ColAlias, _, _) =
            string::format("IIF(MONTH(%)>6,DATETIMEFROMPARTS( YEAR(%), 7, 1, 0, 0, 0, 0 ),DATETIMEFROMPARTS( YEAR(%), 1, 1, 0, 0, 0, 0 ))", ColAlias,
                ColAlias, ColAlias) :-
        !.
    genCalendarPeriodExpressionMSSQL(halfyearfiscal, ColAlias, localeInfo(_, FirstMonthOfFiscalYear), _) = string::format(@"IIF(% <= 6,
IIF(MONTH(%) >= 6 + % or MONTH(%) < %,
  DATETIMEFROMPARTS( IIF(MONTH(%) < %, YEAR(%) - 1, YEAR(%)), 6 + %, 1, 0, 0, 0, 0 ), DATETIMEFROMPARTS( IIF(MONTH(%) < %, YEAR(%) - 1, YEAR(%)), %, 1, 0, 0, 0, 0 ) ),
IIF(MONTH(%) > % - 6,
  DATETIMEFROMPARTS( YEAR(%), iif(MONTH(%) < %, % - 6, %), 1, 0, 0, 0, 0 ),
  IIF(MONTH(%) = % - 6, DATETIMEFROMPARTS( YEAR(%), % - 6, 1, 0, 0, 0, 0 ), DATETIMEFROMPARTS( YEAR(%)-1, %, 1, 0, 0, 0, 0 )
  )))",
                FirstMonthOfFiscalYear, ColAlias, FirstMonthOfFiscalYear, ColAlias, FirstMonthOfFiscalYear, ColAlias, FirstMonthOfFiscalYear,
                ColAlias, ColAlias, FirstMonthOfFiscalYear, ColAlias, FirstMonthOfFiscalYear, ColAlias, ColAlias, FirstMonthOfFiscalYear, ColAlias,
                FirstMonthOfFiscalYear, ColAlias, ColAlias, FirstMonthOfFiscalYear, FirstMonthOfFiscalYear, FirstMonthOfFiscalYear, ColAlias,
                FirstMonthOfFiscalYear, ColAlias, FirstMonthOfFiscalYear, ColAlias, FirstMonthOfFiscalYear) :-
        !.
    genCalendarPeriodExpressionMSSQL(quarter, ColAlias, _, _) =
            string::format("DATETIMEFROMPARTS( YEAR(%), (MONTH(%)-1)/3*3+1, 1, 0, 0, 0, 0 )", ColAlias, ColAlias) :-
        !.
    genCalendarPeriodExpressionMSSQL(quarterfiscal, ColAlias, localeInfo(_, FirstMonthOfFiscalYear), _) =
            string::format(
                "iif(month(DATEADD(qq, DATEDIFF(qq, DATEADD(mm, %d-1, 0), %), DATEADD(mm, %d-1, 0))) > month(%), DATEADD(qq, -1, DATEADD(qq, DATEDIFF(qq, DATEADD(mm, %d-1, 0), %), DATEADD(mm, %d-1, 0))),DATEADD(qq, DATEDIFF(qq, DATEADD(mm, %d-1, 0), %),DATEADD(mm, %d-1, 0)))",
                FirstMonthOfFiscalYear, ColAlias, FirstMonthOfFiscalYear, ColAlias, FirstMonthOfFiscalYear, ColAlias, FirstMonthOfFiscalYear,
                FirstMonthOfFiscalYear, ColAlias, FirstMonthOfFiscalYear) :-
        !.
    genCalendarPeriodExpressionMSSQL(month, ColAlias, _, _) =
            string::format("DATETIMEFROMPARTS( YEAR(%), MONTH(%), 1, 0, 0, 0, 0 )", ColAlias, ColAlias) :-
        !.
    genCalendarPeriodExpressionMSSQL(week, ColAlias, localeInfo(FirstDayOfWeek, _), _) = Result :-
        NormDate = string::format("1900-01-%02d", (FirstDayOfWeek + 7) mod 7 + 7),
        Result = string::format("Dateadd(week, (cast(datediff(day, '%', %)/7 as int)), '%')", NormDate, ColAlias, NormDate),
        !.
    genCalendarPeriodExpressionMSSQL(isoweek, ColAlias, _, _) = string::format("DATEADD(day, DATEDIFF(day, 0, %) /7*7, 0)", ColAlias) :-
        !.
    genCalendarPeriodExpressionMSSQL(day, ColAlias, _, _) =
            string::format("DATETIMEFROMPARTS( YEAR(%), MONTH(%), DAY(%), 0, 0, 0, 0 )", ColAlias, ColAlias, ColAlias) :-
        !.
    genCalendarPeriodExpressionMSSQL(hour, ColAlias, _, _) =
            string::format("DATETIMEFROMPARTS( YEAR(%), MONTH(%), DAY(%), DATEPART(hour, %), 0, 0, 0 )", ColAlias, ColAlias, ColAlias, ColAlias) :-
        !.
    genCalendarPeriodExpressionMSSQL(minute, ColAlias, _, _) =
            string::format("DATETIMEFROMPARTS( YEAR(%), MONTH(%), DAY(%), DATEPART(hour, %), DATEPART(minute, %), 0, 0 )", ColAlias, ColAlias,
                ColAlias, ColAlias, ColAlias) :-
        !.
    genCalendarPeriodExpressionMSSQL(second, ColAlias, _, _) =
            string::format("DATETIMEFROMPARTS( YEAR(%), MONTH(%), DAY(%), DATEPART(hour, %), DATEPART(minute, %), DATEPART(second, %), 0 )",
                ColAlias, ColAlias, ColAlias, ColAlias, ColAlias, ColAlias) :-
        !.
    genCalendarPeriodExpressionMSSQL(_, _, _, _) = _ :-
        serviceException::internalError().

class predicates
    genCalendarPeriodExpressionPostgreSql : (timepartKind, string ColAlias, localeInfo, attributetype) -> string Result.
clauses
    genCalendarPeriodExpressionPostgreSql(hour, ColAlias, _, time) = string::format("make_time(CAST(extract(hour from %) AS int), 0, 0)", ColAlias) :-
        !.
    genCalendarPeriodExpressionPostgreSql(minute, ColAlias, _, time) = string::format("make_time(0, CAST(extract(minute from %) AS int), 0)", ColAlias) :-
        !.
    genCalendarPeriodExpressionPostgreSql(second, ColAlias, _, time) = string::format("make_time(0, 0, floor(extract(second from %)))", ColAlias) :-
        !.
    genCalendarPeriodExpressionPostgreSql(year, ColAlias, _, _) = string::format("date_trunc('year', CAST(% AS timestamp))", ColAlias) :-
        !.
    genCalendarPeriodExpressionPostgreSql(yearfiscal, ColAlias, localeInfo(_, FirstMonthOfFiscalYear), _) = Result :-
        !,
        % shift the fiscal year onto the calendar year, truncate, shift back
        Shift = FirstMonthOfFiscalYear - 1,
        Result = string::format("(date_trunc('year', CAST(% AS timestamp) - interval '% month') + interval '% month')", ColAlias, Shift, Shift).
    genCalendarPeriodExpressionPostgreSql(halfyear, ColAlias, _, _) =
            string::format(
                "(date_trunc('year', CAST(% AS timestamp)) + CASE WHEN extract(month from CAST(% AS timestamp)) > 6 THEN interval '6 month' ELSE interval '0 month' END)",
                ColAlias, ColAlias) :-
        !.
    genCalendarPeriodExpressionPostgreSql(halfyearfiscal, ColAlias, localeInfo(_, FirstMonthOfFiscalYear), _) = Result :-
        !,
        Shift = FirstMonthOfFiscalYear - 1,
        Result =
            string::format(
                "(date_trunc('year', CAST(% AS timestamp) - interval '% month') + CASE WHEN extract(month from CAST(% AS timestamp) - interval '% month') > 6 THEN interval '6 month' ELSE interval '0 month' END + interval '% month')",
                ColAlias, Shift, ColAlias, Shift, Shift).
    genCalendarPeriodExpressionPostgreSql(quarter, ColAlias, _, _) = string::format("date_trunc('quarter', CAST(% AS timestamp))", ColAlias) :-
        !.
    genCalendarPeriodExpressionPostgreSql(quarterfiscal, ColAlias, localeInfo(_, FirstMonthOfFiscalYear), _) = Result :-
        !,
        Shift = FirstMonthOfFiscalYear - 1,
        Result = string::format("(date_trunc('quarter', CAST(% AS timestamp) - interval '% month') + interval '% month')", ColAlias, Shift, Shift).
    genCalendarPeriodExpressionPostgreSql(month, ColAlias, _, _) = string::format("date_trunc('month', CAST(% AS timestamp))", ColAlias) :-
        !.
    genCalendarPeriodExpressionPostgreSql(week, ColAlias, localeInfo(FirstDayOfWeek, _), _) = Result :-
        !,
        % 1900-01-01 is a Monday; same NormDate as the MS-SQL version
        NormDate = string::format("1900-01-%02d", (FirstDayOfWeek + 7) mod 7 + 7),
        Result = string::format("CAST(DATE '%' + ((CAST(% AS date) - DATE '%') / 7) * 7 AS timestamp)", NormDate, ColAlias, NormDate).
    genCalendarPeriodExpressionPostgreSql(isoweek, ColAlias, _, _) = string::format("date_trunc('week', CAST(% AS timestamp))", ColAlias) :-
        !.
    genCalendarPeriodExpressionPostgreSql(day, ColAlias, _, _) = string::format("date_trunc('day', CAST(% AS timestamp))", ColAlias) :-
        !.
    genCalendarPeriodExpressionPostgreSql(hour, ColAlias, _, _) = string::format("date_trunc('hour', CAST(% AS timestamp))", ColAlias) :-
        !.
    genCalendarPeriodExpressionPostgreSql(minute, ColAlias, _, _) = string::format("date_trunc('minute', CAST(% AS timestamp))", ColAlias) :-
        !.
    genCalendarPeriodExpressionPostgreSql(second, ColAlias, _, _) = string::format("date_trunc('second', CAST(% AS timestamp))", ColAlias) :-
        !.
    genCalendarPeriodExpressionPostgreSql(_, _, _, _) = _ :-
        serviceException::internalError().

constants
    zeroDate = "to_date('1900-01-01', 'yyyy-mm-dd')".

class predicates
    genCalendarPeriodExpressionOracle : (timepartKind, string ColAlias, localeInfo, attributetype) -> string Result.
clauses
/* REVISIT: handle later
    genCalendarPeriodExpressionOracle(hour, ColAlias, _, time) = string::format(@"(to_timestamp(
            to_char(%,'hh24') || ':00:00', 'hh24:mi:ss'))", ColAlias) :-
        !.
*/
    genCalendarPeriodExpressionOracle(year, ColAlias, _, _) =
            string::format(@"(to_date(extract(year from %) || '-' || '01' || '-' || '01', 'YYYY-MM-DD'))", ColAlias) :-
        !.
    genCalendarPeriodExpressionOracle(yearfiscal, ColAlias, localeInfo(_, FirstMonthOfFiscalYear), _) = string::format(@"CASE WHEN extract(month from %) >= % THEN
(to_date(extract(year from %) || '-' || '%02d' || '-' || '01', 'YYYY-MM-DD'))
ELSE ADD_MONTHS(to_date(extract(year from %) || '-' || '%02d' || '-' || '01', 'YYYY-MM-DD'),-12) END",
                ColAlias, FirstMonthOfFiscalYear, ColAlias, FirstMonthOfFiscalYear, ColAlias, FirstMonthOfFiscalYear) :-
        !.
    genCalendarPeriodExpressionOracle(halfyear, ColAlias, _, _) = string::format(@"CASE WHEN extract(month from %) > 6 THEN
(to_date(extract(year from %) || '-' || '07' || '-' || '01', 'YYYY-MM-DD'))
ELSE (to_date(extract(year from %) || '-' || '01' || '-' || '01', 'YYYY-MM-DD')) END",
                ColAlias, ColAlias, ColAlias) :-
        !.
    genCalendarPeriodExpressionOracle(halfyearfiscal, ColAlias, localeInfo(_, FirstMonthOfFiscalYear), _) = string::format(@"
CASE WHEN % <= 6 THEN
CASE WHEN extract(month from %) >= 6 + % or extract(month from %) < % THEN
  (to_date(CASE WHEN extract(month from %) < % THEN extract(year from %) - 1 ELSE extract(year from %) END || '-' || '%02d' || '-' || '01', 'YYYY-MM-DD'))
  ELSE  (to_date(CASE WHEN extract(month from %) < % THEN extract(year from %) - 1 ELSE extract(year from %) END || '-' || '%02d' || '-' || '01', 'YYYY-MM-DD'))
  END
ELSE
CASE WHEN extract(month from %) > % - 6 THEN
 (to_date(extract(year from %) || '-' || to_char(CASE WHEN extract(month from %) < % THEN % - 6 ELSE % END) || '-' || '01', 'YYYY-MM-DD')) ELSE
 CASE WHEN extract(month from %) = % - 6 THEN
   (to_date(extract(year from %) || '-' || '%02d' || '-' || '01', 'YYYY-MM-DD')) ELSE (to_date(extract(year from %) || '-' || '%02d' || '-' || '01', 'YYYY-MM-DD'))
 END END END",
                FirstMonthOfFiscalYear, ColAlias, FirstMonthOfFiscalYear, ColAlias, FirstMonthOfFiscalYear, ColAlias, FirstMonthOfFiscalYear,
                ColAlias, ColAlias, 6 + FirstMonthOfFiscalYear, ColAlias, FirstMonthOfFiscalYear, ColAlias, ColAlias, FirstMonthOfFiscalYear,
                ColAlias, FirstMonthOfFiscalYear, ColAlias, ColAlias, FirstMonthOfFiscalYear, FirstMonthOfFiscalYear, FirstMonthOfFiscalYear,
                ColAlias, FirstMonthOfFiscalYear, ColAlias, FirstMonthOfFiscalYear - 6, ColAlias, FirstMonthOfFiscalYear) :-
        !.
    genCalendarPeriodExpressionOracle(quarter, ColAlias, _, _) =
            string::format(@"(to_date(extract(year from %) || '-' || to_char(floor((extract(month from %)-1)/3)*3+1) || '-' || '01', 'YYYY-MM-DD'))",
                ColAlias, ColAlias) :-
        !.
    genCalendarPeriodExpressionOracle(quarterfiscal, ColAlias, localeInfo(_, FirstMonthOfFiscalYear), _) = string::format(@"CASE WHEN to_char(ADD_MONTHS(ADD_MONTHS(%, %d-1),
floor(MONTHS_BETWEEN(%, ADD_MONTHS(%, %d-1))/3)*3), 'MM') > extract(month from %)
THEN ADD_MONTHS(ADD_MONTHS(ADD_MONTHS(%, %d-1),floor(MONTHS_BETWEEN(%, ADD_MONTHS(%, %d-1))/3)*3), -1*3)
ELSE ADD_MONTHS(ADD_MONTHS(%, %d-1),floor(MONTHS_BETWEEN(%, ADD_MONTHS(%, %d-1))/3)*3)
END",
                zeroDate, FirstMonthOfFiscalYear, ColAlias, zeroDate, FirstMonthOfFiscalYear, ColAlias, zeroDate, FirstMonthOfFiscalYear, ColAlias,
                zeroDate, FirstMonthOfFiscalYear, zeroDate, FirstMonthOfFiscalYear, ColAlias, zeroDate, FirstMonthOfFiscalYear) :-
        !.
    genCalendarPeriodExpressionOracle(month, ColAlias, _, _) =
            string::format(@"(to_date(extract(year from %) || '-' || to_char(extract(month from %)) || '-' || '01', 'YYYY-MM-DD'))", ColAlias,
                ColAlias) :-
        !.
    genCalendarPeriodExpressionOracle(week, ColAlias, localeInfo(FirstDayOfWeek, _), _) = Result :-
        NormDate = string::format("1900-01-%02d", (FirstDayOfWeek + 7) mod 7 + 7),
        Result =
            string::format("to_date('%', 'YYYY-MM-DD') + 7 * floor((trunc(%) - trunc(to_date('%', 'YYYY-MM-DD')))/7)", NormDate, ColAlias, NormDate),
        !.
    genCalendarPeriodExpressionOracle(isoweek, ColAlias, _, _) = string::format(@"% + floor((trunc(%) - %)/7)*7", zeroDate, ColAlias, zeroDate) :-
        !.
    genCalendarPeriodExpressionOracle(day, ColAlias, _, _) =
            string::format(
                @"(to_date(extract(year from %) || '-' || to_char(extract(month from %)) || '-' || to_char(extract(day from %)), 'YYYY-MM-DD'))",
                ColAlias, ColAlias, ColAlias) :-
        !.
    genCalendarPeriodExpressionOracle(hour, ColAlias, _, _) = string::format(@"(to_date(extract(year from %) || '-' || to_char(extract(month from %)) || '-' || to_char(extract(day from %)) || ' ' ||
            to_char(%,'hh24') || ':00:00', 'YYYY-MM-DD hh24:mi:ss'))", ColAlias, ColAlias, ColAlias, ColAlias) :-
        !.
    genCalendarPeriodExpressionOracle(minute, ColAlias, _, _) = string::format(@"(to_date(extract(year from %) || '-' || to_char(extract(month from %)) || '-' || to_char(extract(day from %)) || ' ' ||
            to_char(%,'hh24:mi') || ':00', 'YYYY-MM-DD hh24:mi:ss'))", ColAlias, ColAlias, ColAlias, ColAlias) :-
        !.
    genCalendarPeriodExpressionOracle(second, ColAlias, _, _) = string::format(@"(to_date(extract(year from %) || '-' || to_char(extract(month from %)) || '-' || to_char(extract(day from %)) || ' ' ||
            to_char(%,'hh24:mi:ss'), 'YYYY-MM-DD hh24:mi:ss'))", ColAlias, ColAlias, ColAlias, ColAlias) :-
        !.
    genCalendarPeriodExpressionOracle(_, _, _, _) = _ :-
        serviceException::internalError().

%
% Adjust returned TImestamp with Start/Middle/End of interval
%
predicates
    genPointAdjustment : (intervalPoint, timepartKind TimePartKind, string InnerExpression) -> string Result.
clauses
    genPointAdjustment(start, _, InnerExpression) = InnerExpression :-
        !.
    genPointAdjustment(Point, TimepartKind, InnerExpression) = Result :-
        getParmsForPointAdjustment(TimepartKind, Point, SQLPeriodType, PeriodLength),
        Result =
            if sqlServerType = oracle then
                string::format("(% + interval '%' %)", InnerExpression, PeriodLength, SQLPeriodType)
            elseif sqlServerType = postgreSql then
                string::format("(% + interval '% %')", InnerExpression, PeriodLength, SQLPeriodType)
            else
                string::format("DATEADD(%,%,%)", SQLPeriodType, PeriodLength, InnerExpression)
            end if.

constants
    secondsInADay : integer = 24 * 60 * 60.
    secondsInAWeek : integer = 7 * 24 * 60 * 60.
    secondsInAYear : integer = 365 * secondsInADay.
    secondsInAMonth : integer = secondsInAYear div 12.

class predicates
    getParmsForPointAdjustment : (timepartKind, intervalPoint, string SQLPeriodType [out], integer PeriodLength [out]).
clauses
    getParmsForPointAdjustment(year, end_, "year", 1) :-
        !.
    getParmsForPointAdjustment(year, middle, "month", 6) :-
        !.
    getParmsForPointAdjustment(yearfiscal, end_, "year", 1) :-
        !.
    getParmsForPointAdjustment(yearfiscal, middle, "month", 6) :-
        !.
    getParmsForPointAdjustment(halfyear, end_, "month", 6) :-
        !.
    getParmsForPointAdjustment(halfyear, middle, "month", 3) :-
        !.
    getParmsForPointAdjustment(halfyearfiscal, end_, "month", 6) :-
        !.
    getParmsForPointAdjustment(halfyearfiscal, middle, "month", 3) :-
        !.
    getParmsForPointAdjustment(quarter, end_, "month", 3) :-
        !.
    getParmsForPointAdjustment(quarter, middle, "second", secondsInAMonth * 3 div 2) :-
        !.
    getParmsForPointAdjustment(quarterfiscal, end_, "month", 3) :-
        !.
    getParmsForPointAdjustment(quarterfiscal, middle, "second", secondsInAMonth * 3 div 2) :-
        !.
    getParmsForPointAdjustment(month, end_, "month", 1) :-
        !.
    getParmsForPointAdjustment(month, middle, "second", secondsInAMonth div 2) :-
        !.
    getParmsForPointAdjustment(week, end_, "day", 7) :-
        !.
    getParmsForPointAdjustment(isoweek, middle, "second", secondsInAWeek div 2) :-
        !.
    getParmsForPointAdjustment(isoweek, end_, "day", 7) :-
        !.
    getParmsForPointAdjustment(week, middle, "second", secondsInAWeek div 2) :-
        !.
    getParmsForPointAdjustment(day, end_, "day", 1) :-
        !.
    getParmsForPointAdjustment(day, middle, "hour", 12) :-
        !.
    getParmsForPointAdjustment(hour, end_, "hour", 1) :-
        !.
    getParmsForPointAdjustment(hour, middle, "minute", 30) :-
        !.
    getParmsForPointAdjustment(minute, end_, "minute", 1) :-
        !.
    getParmsForPointAdjustment(minute, middle, "second", 30) :-
        !.
    getParmsForPointAdjustment(second, end_, "second", 1) :-
        !.
    getParmsForPointAdjustment(second, middle, "millisecond", 500) :-
        !.
    getParmsForPointAdjustment(millisecond, end_, "millisecond", 1) :-
        !.
    getParmsForPointAdjustment(_, _, _, _) :-
        serviceException::internalError().

%=====================================================================================================
% TimePart function
%=====================================================================================================
predicates
    genSQLtimepart : (string EXPR, timepartKind TimePartKind, integer FirstDayInWeek, integer FirstMonthOfFiscalYear) -> string Result.
clauses
    genSQLtimepart(EXPR, TimePartKind, FirstDayInWeek, FirstMonthOfFiscalYear) =
        if sqlServerType = oracle then
            genSQLtimepartOracle(EXPR, TimePartKind, FirstDayInWeek, FirstMonthOfFiscalYear)
        elseif sqlServerType = postgreSql then
            genSQLtimepartPostgreSql(EXPR, TimePartKind, FirstDayInWeek, FirstMonthOfFiscalYear)
        else
            genSQLtimepartMSSQL(EXPR, TimePartKind, FirstDayInWeek, FirstMonthOfFiscalYear)
        end if.

class predicates
    genSQLtimepartMSSQL : (string EXPR, timepartKind TimePartKind, integer FirstDayInWeek, integer FirstMonthOfFiscalYear) -> string Result.
clauses
    genSQLtimepartMSSQL(EXPR, halfyear, _, _) = string::format("iif(datepart(month,%) <= 6, 1, 2)", EXPR) :-
        !.
    genSQLtimepartMSSQL(EXPR, yearfiscal, _, FirstMonthOfFiscalYear) =
            string::format("iif(datepart(month,%) < %, datepart(year,%) - 1, datepart(year,%))", EXPR, FirstMonthOfFiscalYear, EXPR, EXPR) :-
        !.
    genSQLtimepartMSSQL(EXPR, halfyearfiscal, _, FirstMonthOfFiscalYear) = string::format(@"iif( % <= 7, iif( datepart(month, %) >= % and datepart(month, %) < % + 6, 1, 2),
                    iif((datepart(month, %) >= % and datepart(month, %) <= 12) or
                    (datepart(month, %) >= 1 and datepart(month, %) < % - 6), 1, 2 ))",
                FirstMonthOfFiscalYear, EXPR, FirstMonthOfFiscalYear, EXPR, FirstMonthOfFiscalYear, EXPR, FirstMonthOfFiscalYear, EXPR, EXPR, EXPR,
                FirstMonthOfFiscalYear) :-
        !.
    genSQLtimepartMSSQL(EXPR, quarterfiscal, _, FirstMonthOfFiscalYear) =
            string::format("FLOOR(((12 + datepart(month, %) - %) %% 12) / 3 ) + 1", EXPR, FirstMonthOfFiscalYear) :-
        !.
    genSQLtimepartMSSQL(EXPR, weekday, FirstDayInWeek, _) = string::format("(DATEPART(dw, %) + @@DATEFIRST + 6 - %) %% 7 + 1", EXPR, FirstDayInWeek) :-
        !.
    genSQLtimepartMSSQL(EXPR, isoweek, _, _) = string::format("(DATEPART(dy,DATEDIFF(dd,0,%)/7*7+3)+6)/7", EXPR) :-
        !.
    genSQLtimepartMSSQL(EXPR, week, FirstDayInWeek, _) =
            string::format(
                "(datepart(dayofyear, %) + ((DATEPART(dw, DATETIMEFROMPARTS( YEAR(%), 1, 1, 0, 0, 0, 0 )) + @@DATEFIRST + 6 - %) %% 7 + 1) - 2) / 7 + 1",
                EXPR, EXPR, FirstDayInWeek) :-
        !.
    genSQLtimepartMSSQL(EXPR, TimePartKind, _, _) = string::format("datepart(%,%)", SQLTimePart, EXPR) :-
        SQLTimePart = convertTimepartKindToString(TimePartKind),
        !.

class predicates
    genSQLtimepartPostgreSql : (string EXPR, timepartKind TimePartKind, integer FirstDayInWeek, integer FirstMonthOfFiscalYear) -> string Result.
clauses
    genSQLtimepartPostgreSql(EXPR, halfyear, _, _) = string::format("CASE WHEN extract(month from %) <= 6 THEN 1 ELSE 2 END", EXPR) :-
        !.
    genSQLtimepartPostgreSql(EXPR, yearfiscal, _, FirstMonthOfFiscalYear) =
            string::format("CASE WHEN extract(month from %) < % THEN CAST(extract(year from %) AS int) - 1 ELSE CAST(extract(year from %) AS int) END",
                EXPR, FirstMonthOfFiscalYear, EXPR, EXPR) :-
        !.
    genSQLtimepartPostgreSql(EXPR, halfyearfiscal, FirstDayInWeek, FirstMonthOfFiscalYear) =
            % the Oracle CASE/extract form is valid PostgreSQL
            genSQLtimepartOracle(EXPR, halfyearfiscal, FirstDayInWeek, FirstMonthOfFiscalYear) :-
        !.
    genSQLtimepartPostgreSql(EXPR, quarterfiscal, _, FirstMonthOfFiscalYear) =
            string::format("((12 + CAST(extract(month from %) AS int) - %) %% 12) / 3 + 1", EXPR, FirstMonthOfFiscalYear) :-
        !.
    % isodow: 1 = Monday ... 7 = Sunday, independent of any session setting (like @@DATEFIRST in the MS-SQL version)
    genSQLtimepartPostgreSql(EXPR, weekday, FirstDayInWeek, _) = string::format("(CAST(extract(isodow from %) AS int) + 7 - %) %% 7 + 1", EXPR, FirstDayInWeek) :-
        !.
    genSQLtimepartPostgreSql(EXPR, isoweek, _, _) = string::format("CAST(extract(week from %) AS int)", EXPR) :-
        !.
    genSQLtimepartPostgreSql(EXPR, week, FirstDayInWeek, _) =
            string::format(
                "(CAST(extract(doy from %) AS int) + ((CAST(extract(isodow from date_trunc('year', CAST(% AS timestamp))) AS int) + 7 - %) %% 7 + 1) - 2) / 7 + 1",
                EXPR, EXPR, FirstDayInWeek) :-
        !.
    genSQLtimepartPostgreSql(EXPR, dayofyear, _, _) = string::format("CAST(extract(doy from %) AS int)", EXPR) :-
        !.
    % extract(second) includes the fraction, extract(milliseconds) includes the seconds
    genSQLtimepartPostgreSql(EXPR, second, _, _) = string::format("CAST(floor(extract(second from %)) AS int)", EXPR) :-
        !.
    genSQLtimepartPostgreSql(EXPR, millisecond, _, _) = string::format("(CAST(floor(extract(milliseconds from %)) AS int) %% 1000)", EXPR) :-
        !.
    genSQLtimepartPostgreSql(EXPR, TimePartKind, _, _) = string::format("CAST(extract(% from %) AS int)", SQLTimePart, EXPR) :-
        SQLTimePart = convertTimepartKindToString(TimePartKind),
        !.

class predicates
    genSQLtimepartOracle : (string EXPR, timepartKind TimePartKind, integer FirstDayInWeek, integer FirstMonthOfFiscalYear) -> string Result.
clauses
    genSQLtimepartOracle(EXPR, halfyear, _, _) = string::format(@"CASE WHEN to_char(%,'MM') <= 6 THEN 1 ELSE 2 END", EXPR) :-
        !.
    genSQLtimepartOracle(EXPR, yearfiscal, _, FirstMonthOfFiscalYear) =
            string::format(@"CASE WHEN extract(month from %) < % THEN extract(year from %) - 1 ELSE extract(year from %) END", EXPR,
                FirstMonthOfFiscalYear, EXPR, EXPR) :-
        !.
    genSQLtimepartOracle(EXPR, halfyearfiscal, _, FirstMonthOfFiscalYear) = string::format(@"CASE WHEN  % <= 7
                     THEN CASE WHEN extract(month from %) >= % and extract(month from %) < % + 6 THEN 1 ELSE 2 END
                     ELSE
                    CASE WHEN (extract(month from %) >= % and extract(month from %) <= 12) or
                    (extract(month from %) >= 1 and extract(month from %) < % - 6) THEN 1 ELSE 2 END END",
                FirstMonthOfFiscalYear, EXPR, FirstMonthOfFiscalYear, EXPR, FirstMonthOfFiscalYear, EXPR, FirstMonthOfFiscalYear, EXPR, EXPR, EXPR,
                FirstMonthOfFiscalYear) :-
        !.
    genSQLtimepartOracle(EXPR, quarterfiscal, _, FirstMonthOfFiscalYear) =
            string::format(@"FLOOR((MOD(12 + extract(month from %) - %,12))/3) + 1", EXPR, FirstMonthOfFiscalYear) :-
        !.
    genSQLtimepartOracle(EXPR, TimePartKind, _, _) = string::format(@"extract(% from %)", SQLTimePart, EXPR) :-
        TimePartKind in [year, month, day],
        !,
        SQLTimePart = convertTimepartKindToString(TimePartKind).
    genSQLtimepartOracle(EXPR, quarter, _, _) = string::format(@"TO_CHAR(%, 'Q')", EXPR) :-
        !.
    genSQLtimepartOracle(EXPR, week, FirstDayInWeek, _) = string::format(@"floor((TO_CHAR(%, 'DDD') +
(mod((1 + TRUNC(to_date(extract(year from %) || '-01-01', 'YYYY-MM-DD')) - TRUNC(to_date(extract(year from %) || '-01-01', 'YYYY-MM-DD'), 'IW'))
+ 7 - %, 7) + 1)-2)/7)+1",
                EXPR, EXPR, EXPR, FirstDayInWeek) :-
        !.
    genSQLtimepartOracle(EXPR, weekday, FirstDayInWeek, _) =
            % (1 + TRUNC(dt) - TRUNC(dt,'IW')) gives 1:Mon...7:Sun independently from NLS_TERRITORY
            % The following formula is based on this
            string::format(@"CASE WHEN (1 + TRUNC(%) - TRUNC(%, 'IW')) >= %
 THEN (1 + TRUNC(%) - TRUNC(%, 'IW')) - % + 1
 ELSE (1 + TRUNC(%) - TRUNC(%, 'IW')) - % + 8
 END",
                EXPR, EXPR, FirstDayInWeek, EXPR, EXPR, FirstDayInWeek, EXPR, EXPR, FirstDayInWeek) :-
        !.
    genSQLtimepartOracle(EXPR, isoweek, _, _) = string::format(@"to_char(%, 'iw')", EXPR) :-
        !.
    genSQLtimepartOracle(EXPR, dayofyear, _, _) = string::format(@"TO_CHAR(%, 'DDD')", EXPR) :-
        !.
    genSQLtimepartOracle(EXPR, hour, _, _) = string::format(@"TO_CHAR(%, 'hh24')", EXPR) :-
        !.
    genSQLtimepartOracle(EXPR, minute, _, _) = string::format(@"TO_CHAR(%, 'mi')", EXPR) :-
        !.
    genSQLtimepartOracle(EXPR, second, _, _) = string::format(@"TO_CHAR(%, 'ss')", EXPR) :-
        !.
    genSQLtimepartOracle(EXPR, millisecond, _, _) = string::format(@"TO_CHAR(TO_TIMESTAMP(%), 'FF3')", EXPR) :-
        !.
    genSQLtimepartOracle(_, _, _, _) = _ :-
        serviceException::internalError().

%=====================================================================================================
% Perform TZ conversion from One TZ to Another (FromTZ/ToTZ - IANA time zone names
%=====================================================================================================
predicates
    convertToNewTZ : (attributetype ExpressionType, string FromTZ, string ToTZ, string InnerExpression, boolean IsSimpleConversion = true)
        -> tuple{string SQLCode, string ReturnColAlias}.
clauses
    convertToNewTZ(ExpressionType, FromTZ, ToTZ, InnerExpression, IsSimpleConversion) = tuple(Result, ReturnColAlias) :-
        if FromTZ = ToTZ or ExpressionType >< datetime then
            Result = InnerExpression,
            ReturnColAlias = ""
        else
            % Get canonical TZ IDs (different TZ names may have the same TZ ID)
            FromTZID = timeZones::getTimeZoneIdFromIANNAName(FromTZ),
            ToTZID = timeZones::getTimeZoneIdFromIANNAName(ToTZ),
            if FromTZID = ToTZID then
                Result = InnerExpression,
                ReturnColAlias = ""
            else
                ReturnColAlias = getNewColAliasType(datetime),
                ColAlias = getNewColAliasType(datetime),
                if sqlServerType = oracle then
                    Result =
                        if IsSimpleConversion = true then
                            string::format(@"CAST(FROM_TZ(CAST(%s AS TIMESTAMP), '%s') AT TIME ZONE '%s' AS TIMESTAMP)", InnerExpression, FromTZ,
                                ToTZ)
                        else
                            string::format(
                                @"(SELECT CAST(FROM_TZ(CAST(%s AS TIMESTAMP), '%s') AT TIME ZONE '%s' AS TIMESTAMP) AS % FROM (SELECT % AS % FROM DUAL) % )",
                                ColAlias, FromTZ, ToTZ, ReturnColAlias, InnerExpression, ColAlias, getNewTableAlias())
                        end if
                elseif sqlServerType = postgreSql then
                    % PostgreSQL knows the IANA names: local time in FromTZ -> timestamptz -> local time in ToTZ
                    Result =
                        if IsSimpleConversion = true then
                            string::format(@"((CAST(%s AS timestamp) AT TIME ZONE '%s') AT TIME ZONE '%s')", InnerExpression, FromTZ, ToTZ)
                        else
                            string::format(@"(SELECT ((CAST(%s AS timestamp) AT TIME ZONE '%s') AT TIME ZONE '%s') AS % FROM (SELECT % AS %) % )",
                                ColAlias, FromTZ, ToTZ, ReturnColAlias, InnerExpression, ColAlias, getNewTableAlias())
                        end if
                elseif FromTZWin = timeZones::tryGetWindowsTZNameFromIANATZName(FromTZ) and
                    ToTZWin = timeZones::tryGetWindowsTZNameFromIANATZName(ToTZ)
                then
                    Result =
                        if IsSimpleConversion = true then
                            string::format(@"convert(datetime, %) AT TIME ZONE '%s' AT TIME ZONE '%s'", InnerExpression, FromTZWin, ToTZWin)
                        else
                            string::format(@"(SELECT convert(datetime, % AT TIME ZONE '%s' AT TIME ZONE '%s') AS % FROM (SELECT % AS %) % )",
                                ColAlias, FromTZWin, ToTZWin, ReturnColAlias, InnerExpression, ColAlias, getNewTableAlias())
                        end if
                else
                    serviceException::userErrorf("Cannot convert to Windows TZ '%' time zone or '%' time zone", FromTZ, ToTZ)
                end if
            end if
        end if.

%=====================================================================================================
% Regular Number Intervals
%=====================================================================================================
class predicates
    genSQLExprRegularNumberIntervals : (string EXPR, real IntervalLength, real NormValue, intervalPoint IntervalPoint) -> string Result.
clauses
    genSQLExprRegularNumberIntervals(EXPR, IntervalLength, 0, start) = string::format("( (floor(% / %)) * %)", EXPR, IntervalLength, IntervalLength) :-
        !.
    genSQLExprRegularNumberIntervals(EXPR, IntervalLength, 0, middle) =
            string::format("( (floor(% / %)+0.5) * %)", EXPR, IntervalLength, IntervalLength) :-
        !.
    genSQLExprRegularNumberIntervals(EXPR, IntervalLength, 0, end_) = string::format("( (floor(% / %)+1) * %)", EXPR, IntervalLength, IntervalLength) :-
        !.
    genSQLExprRegularNumberIntervals(EXPR, IntervalLength, NormValue, start) =
            string::format("(% + (floor((% - %) / %)) * %)", NormValue, EXPR, NormValue, IntervalLength, IntervalLength) :-
        !.
    genSQLExprRegularNumberIntervals(EXPR, IntervalLength, NormValue, middle) =
            string::format("(% + (floor((% - %) / %)+0.5) * %)", NormValue, EXPR, NormValue, IntervalLength, IntervalLength) :-
        !.
    genSQLExprRegularNumberIntervals(EXPR, IntervalLength, NormValue, end_) =
            string::format("(% + (floor((% - %) / %)+1) * %)", NormValue, EXPR, NormValue, IntervalLength, IntervalLength) :-
        !.

%=====================================================================================================
% Generate Param names and SQL types to use in declarations for parameterized SQL
%=====================================================================================================
predicates
    genSQLDeclareParamStatements : (paramTypeMap, paramValueMap, parametrize ParameterizedSQL) -> string Result.
clauses
    genSQLDeclareParamStatements(ParamTypeMap, ParamValueMap, _ParameterizedSQL) = "" :-
        sqlServerType = oracle,
        foreach tuple(ParamNo, _AttributeType) in ParamTypeMap do
            if usedParams:contains(ParamNo) then
            else
                ParamTypeMap:removeKey(ParamNo),
                ParamValueMap:removeKey(ParamNo)
            end if
        end foreach,
        !.
    genSQLDeclareParamStatements(ParamTypeMap, ParamValueMap, ParameterizedSQL) = "" :-
        % PostgreSQL has no DECLARE. The parameters become the columns of one CTE, bound in the same order as the MS-SQL DECLAREs,
        % and every use refers to it as (SELECT ParamNN FROM wwParams) - see genSQLExpr(_, parameter(_)).
        sqlServerType = postgreSql,
        !,
        ParamList =
            [ string::format("CAST(% AS %) AS Param%", ValueStr, attributeType2SQLType(AttributeType, sqlServerType), ParamNoStr) ||
                tuple(ParamNo, AttributeType) in ParamTypeMap,
                if ParameterizedSQL = doParametrize then
                    ValueStr = "?"
                else
                    ValueStr = genSQLValue(ParamValueMap:get(ParamNo))
                end if,
                if usedParams:contains(ParamNo) then
                    ParamNoStr = toParamString(ParamNo, false)
                else
                    ParamTypeMap:removeKey(ParamNo),
                    ParamValueMap:removeKey(ParamNo),
                    fail
                end if
            ],
        if ParamList <> [] then
            registerCTEforGeneration(string::concat("\nwwParams AS (SELECT ", string::concatWithDelimiter(ParamList, ", "), ")"))
        end if.
    genSQLDeclareParamStatements(ParamTypeMap, ParamValueMap, ParameterizedSQL) =
        string::concatList(
            [ string::format("DECLARE @Param% as % = %\n", ParamNoStr, attributeType2SQLType(AttributeType, sqlServerType), ValueStr) ||
                tuple(ParamNo, AttributeType) in ParamTypeMap,
                if ParameterizedSQL = doParametrize then
                    ValueStr = "?"
                else
                    ValueStr = genSQLValue(ParamValueMap:get(ParamNo))
                end if,
                if usedParams:contains(ParamNo) then
                    ParamNoStr = toParamString(ParamNo, false)
                else
                    ParamTypeMap:removeKey(ParamNo),
                    ParamValueMap:removeKey(ParamNo),
                    fail
                end if
            ]).

%=====================================================================================================
% For MSSQL/Oracle: @UserID: 00; for other parameters: 01, 02,...
%=====================================================================================================
predicates
    toParamString : (integer ParamNo, boolean InsertToUsed = true) -> string Formatted.
clauses
    toParamString(ParamNo, InsertToUsed) = string::format("%0.2d", ParamNo) :-
        if InsertToUsed = true then
            usedParams:insert(ParamNo)
        end if.

%=====================================================================================================
% Refs In Expressions
%=====================================================================================================
predicates
    expressionContainsRefsOutsideDataset : (expression Expression, dataset) determ.
clauses
    expressionContainsRefsOutsideDataset(C, DataSet) :-
        EntityRef = getEntityRefsInExpression_nd(C),
        not(_ = DataSet:tryGet(EntityRef)),
        !.

predicates
    getEntityRefsInExpression_nd : (expression Expressions) -> string* EntityRefs nondeterm.
clauses
    getEntityRefsInExpression_nd(Expression) = EntityRef :-
        AttrRef = extractAttributeRefsFromExpression_nd(Expression, include_Aggregation),
        EntityRef = getEntityRefFromPath(AttrRef).

predicates
    getEntityRefsInExpressions : (expression* Expressions) -> string** EntityRefs.
clauses
    getEntityRefsInExpressions(Expressions) =
        list::removeDuplicates(
            [ EntityRef ||
                Expression in Expressions,
                AttrRef = extractAttributeRefsFromExpression_nd(Expression, include_Aggregation),
                EntityRef = getEntityRefFromPath(AttrRef)
            ]).

%=====================================================================================================
% Create Dataset (To be used in creating FROM parts)
%=====================================================================================================
predicates
    createDataSetFromColSpecs : (string CommonRoot, colSpec* ColSpecs) -> dataSet.
clauses
    createDataSetFromColSpecs(CommonRoot, ColSpecs) = DataSet :-
        DataSet = mapM_redBlack::new(),
        if CommonRoot >< "" or col(_, attrRef(["#EnumerateDates", _], _), _, _) in ColSpecs then
            % First find the main dataset
            foreach col(_, Expression, _, _) in ColSpecs and AttrRef = extractAttributeRefsFromExpression_nd(Expression, exclude_Aggregation) do
                EntityRef = getEntityRefFromPath(AttrRef),
                insertEntityRefRecursive(DataSet, EntityRef)
            end foreach,
            %Then include referential refs in subqueries
            if col(_, _, aql::group, _) in ColSpecs then
                GroupingUsed = true
            else
                GroupingUsed = false
            end if,
            if colSpecsWithMultipleAgregationAndOutsideDataSet(ColSpecs, DataSet)
                or GroupingUsed = false and col(_, SomeExpression, _, _) in ColSpecs and containsDirectAttrRef(SomeExpression)
            then
                % Add old referential refs to Dataset
                if not(DataSet:isEmpty) then
                    foreach
                        col(_, Expression, _, _) in ColSpecs and
                        AttrRef =
                            extractAttributeRefsFromExpression_nd(Expression,
                                if GroupingUsed = false then
                                    exclude_Aggregation
                                else
                                    include_Aggregation
                                end if)
                    do
                        EntityRef = getEntityRefFromPath(AttrRef),
                        if not(_ = DataSet:tryGet(EntityRef)) then
                            [EntityName | AttributeNameList] == EntityRef,
                            addReferentialToDataSet(DataSet, [EntityName], AttributeNameList)
                        end if
                    end foreach
                end if
            else
                % Add all to Dataset
                foreach col(_, Expression, _, _) in ColSpecs and AttrRef = extractAttributeRefsFromExpression_nd(Expression, include_Aggregation) do
                    EntityRef = getEntityRefFromPath(AttrRef),
                    insertEntityRefRecursive(DataSet, EntityRef)
                end foreach
            end if
        end if.

class predicates
    containsDirectAttrRef : (expression) determ.
clauses
    containsDirectAttrRef(Expression) :-
        ExpressionContainsAggregationsWithSubQuery = varM_boolean::new(false),
        traverseExpr(Expression,
            { (E) :-
                if E = aggregate(_, _) then
                elseif E = attrref(_, _) then
                    ExpressionContainsAggregationsWithSubQuery:setTrue()
                else
                    fail
                end if
            }),
        ExpressionContainsAggregationsWithSubQuery:isTrue().

predicates
    addReferentialToDataSet : (dataSet, string* EntityRef, string* AttributeNameList).
clauses
    addReferentialToDataSet(DataSet, EntityRef, AttributeNameList) :-
        if _ = DataSet:tryGet(EntityRef) then
            IsReferential = true
        else
            AttributeName = getAttributeNameFromPath(EntityRef),
            PrevEntityRef = dropLastAttributeNameFromPath(EntityRef),
            EntityName = entityModel:getReferredEntityNameFromEntityPath(PrevEntityRef),
            Attribute = entityModel:getAttribute(EntityName, AttributeName),
            if Attribute:estimatedNoOfRowsForLink <= 1 then
                insertEntityRefRecursive(DataSet, EntityRef),
                IsReferential = true
            else
                IsReferential = false
            end if
        end if,
        if IsReferential = true and AttributeNameList = [NextAttributeName | RestAttributeNameList] then
            NewEntityRef = list::append(EntityRef, [NextAttributeName]),
            addReferentialToDataSet(DataSet, NewEntityRef, RestAttributeNameList)
        end if.

predicates
    addReferentialRefsInFilterToDataSet : (dataSet, expression Filter).
clauses
    addReferentialRefsInFilterToDataSet(DataSet, Filter) :-
        FilterEntityRefsOutsideOutsideMainDataSet =
            list::removeDuplicates(
                [ EntityRef ||
                    AttrRef = extractAttributeRefsFromExpressionWithDeepFiltering_nd(Filter),
                    EntityRef = getEntityRefFromPath(AttrRef),
                    not(_ = DataSet:tryGet(EntityRef))
                ]),
        foreach EntityRef in FilterEntityRefsOutsideOutsideMainDataSet do
            if isReferentialIntegrity(EntityRef) then
                insertEntityRefRecursive(DataSet, EntityRef)
            end if
        end foreach.

predicates
    isReferentialIntegrity : (string* EntityRef) determ.
clauses
    isReferentialIntegrity([]).
    isReferentialIntegrity([_]).
    isReferentialIntegrity([EntityName, AttributeName | Rest]) :-
        Attribute = entityModel:tryGetAttribute(EntityName, AttributeName),
        Attribute:isNullable = false,
        Attribute:targetRowDoesAlwaysExists = true,
        Attribute:estimatedNoOfRowsForLink = 1,
        tuple(DestEntity, _) = entityModel:tryGetReferEntity(EntityName, AttributeName),
        isReferentialIntegrity([DestEntity | Rest]).

predicates
    createDataSetFromRefList : (string** EntityRefs) -> dataSet.
clauses
    createDataSetFromRefList(EntityRefs) = DataSet :-
        DataSet = mapM_redBlack::new(),
        foreach EntityRef in EntityRefs do
            insertEntityRefRecursive(DataSet, EntityRef)
        end foreach.

predicates
    createNestedDataSet : (dataset, string** EntityRefsOutsideMainDataSet) -> tuple{dataSet NestedDataSet, dataSet CombinedDataSet}.
clauses
    createNestedDataSet(DataSet, EntityRefsOutsideMainDataSet) = tuple(NestedDataSet, CombinedDataSet) :-
        %
        CombinedDataSet = DataSet:clone(),
        foreach EntityRef in EntityRefsOutsideMainDataSet do
            insertEntityRefRecursive(CombinedDataSet, EntityRef)
        end foreach,
        %
        NestedDataSet = mapM_redBlack::new(),
        foreach tuple(EntityRef, Val) in CombinedDataSet do
            if not(_ = DataSet:tryGet(EntityRef)) then
                NestedDataSet:set(EntityRef, Val)
            end if
        end foreach.

% We have a nested dataset, where references might not start with the root
% like: FltLeg.InvoiceItemKey.ContractPriceItem.  where FltLeg.InvoiceItemKey does not exist in the dataset..
%
% Now we add FltLeg.Station because we need to do Dataset linking because grouping on Station
% So we must add the missing: FltLeg.InvoiceItem to the dataset
predicates
    addRefsToNestedDataSet : (dataset, string** EntityRefsInGroupings).
clauses
    addRefsToNestedDataSet(NestedDataSet, EntityRefsInGroupings) :-
        foreach EntityRef in EntityRefsInGroupings do
            insertEntityRef(NestedDataSet, EntityRef)
        end foreach,
        foreach tuple(EntityRef, _) in NestedDataSet do
            insertIfShorterPartIsMissing(NestedDataSet, EntityRef)
        end foreach.

predicates
    insertIfShorterPartIsMissing : (dataset, string* EntityRef).
clauses
    insertIfShorterPartIsMissing(_, []) :-
        !.
    insertIfShorterPartIsMissing(_, [_]) :-
        !.
    insertIfShorterPartIsMissing(DataSet, EntityRef) :-
        Shorter = getEntityRefFromPath(EntityRef),
        if shorterRefExistsInDataSet(DataSet, Shorter) then
            insertEntityRef(DataSet, EntityRef),
            insertIfShorterPartIsMissing(DataSet, Shorter)
        end if.

class predicates
    shorterRefExistsInDataSet : (dataset, string* EntityRef) determ.
clauses
    shorterRefExistsInDataSet(DataSet, EntityRef) :-
        _ = DataSet:tryGet(EntityRef),
        !.
    shorterRefExistsInDataSet(DataSet, EntityRef) :-
        EntityRef = [_, _ | _],
        Shorter = getEntityRefFromPath(EntityRef),
        shorterRefExistsInDataSet(DataSet, Shorter).

predicates
    insertEntityRef : (dataSet, string* EntityRef).
clauses
    insertEntityRef(DataSet, EntityRef) :-
        if not(_ = DataSet:tryGet(EntityRef)) then
            EntityName = entityModel:getReferredEntityNameFromEntityPath(EntityRef),
            DataSet:set(EntityRef, tuple(EntityName, getNewTableAlias()))
        end if.

predicates
    insertEntityRefRecursive : (dataSet, string* EntityRef).
clauses
    insertEntityRefRecursive(_, []) :-
        !.
    insertEntityRefRecursive(DataSet, [EntityName]) :-
        !,
        insertEntityRef(DataSet, [EntityName]).
    insertEntityRefRecursive(DataSet, EntityRef) :-
        insertEntityRef(DataSet, EntityRef),
        insertEntityRefRecursive(DataSet, getEntityRefFromPath(EntityRef)).

class predicates
    getEntitiesInDataSet_nd : (dataSet) -> tuple{string* EntityRef, string EntityName} nondeterm.
clauses
    getEntitiesInDataSet_nd(DataSet) = tuple(EntityRef, EntityName) :-
        tuple(EntityRef, tuple(EntityName, _)) in DataSet.

class predicates
    getEntitiesInDataSetShortestFirst_nd : (dataSet) -> tuple{string* EntityRef, string EntityName} nondeterm.
clauses
    getEntitiesInDataSetShortestFirst_nd(DataSet) = Result :-
        L = [ tuple(EntityRef, EntityName) || tuple(EntityRef, tuple(EntityName, _)) in DataSet ],
        LL = list::sortBy({ (tuple(Ref1, _), tuple(Ref2, _)) = ::compare(list::length(Ref1), list::length(Ref2)) }, L, ascending),
        Result in LL.

%=====================================================================================================
% Find Common Root Entity
%
%The Expressions is the important issue; if we need to SUM we can not choose any other entity ; there must be referential intregity
% However SUM/Count can be taken fro different attributes in the model; then we go for smallest dataset
%
% We can have a query with just groupings...
%=====================================================================================================
predicates
    findCommonRootEntityFromColspecs : (colSpec* ColSpecs) -> string CommonRoot.
clauses
    findCommonRootEntityFromColspecs(ColSpecs) = CommonRoot :-
        IncludeAggregationsInDataSet = if col(_, _, group, _) in ColSpecs then include_Aggregation else exclude_Aggregation end if,
        ExprList = [ E || col(_, E, _, _) in ColSpecs ],
        CommonRoot = findCommonRootEntityFromExprList(ExprList, IncludeAggregationsInDataSet).

predicates
    findCommonRootEntityFromExprList : (expression* ColSpecs, includeAggregation) -> string CommonRoot.
clauses
    findCommonRootEntityFromExprList(ExprList, IncludeAggregationsInDataSet) =
        entityModel:findCommonRoot(
            list::removeDuplicates(
                [ E ||
                    Expression in ExprList,
                    AttributeRef = extractAttributeRefsFromExpression_nd(Expression, IncludeAggregationsInDataSet),
                    [E | _] = AttributeRef,
                    E >< "#EnumerateDates"
                ])).

%=====================================================================================================
% Extract AttributeRefs from Expression
%=====================================================================================================
domains
    includeAggregation = include_Aggregation; exclude_Aggregation.

predicates
    extractAttributeRefsFromExpression_nd : (expression Expression, includeAggregation) -> string* AttributeRef nondeterm.
clauses
    extractAttributeRefsFromExpression_nd(attrRef(AttributeRef, _), _) = AttributeRef.
    extractAttributeRefsFromExpression_nd(function(_, Expressions), IncludeAggregation) = extractAttributeRefsFromExpression_nd(E, IncludeAggregation) :-
        E in Expressions.
    extractAttributeRefsFromExpression_nd(aggregate(_, Expressions), include_Aggregation) =
            extractAttributeRefsFromExpression_nd(E, include_Aggregation) :-
        E in Expressions.
    extractAttributeRefsFromExpression_nd(timepart(E, _), IncludeAggregation) = extractAttributeRefsFromExpression_nd(E, IncludeAggregation).
    extractAttributeRefsFromExpression_nd(intervals(E, _, _), IncludeAggregation) = extractAttributeRefsFromExpression_nd(E, IncludeAggregation).
    extractAttributeRefsFromExpression_nd(regularNumberIntervals(E, _, _, _), IncludeAggregation) =
        extractAttributeRefsFromExpression_nd(E, IncludeAggregation).
    extractAttributeRefsFromExpression_nd(regularTimeIntervals(E, _, _, _, _), IncludeAggregation) =
        extractAttributeRefsFromExpression_nd(E, IncludeAggregation).
    extractAttributeRefsFromExpression_nd(calendarPeriods(:E = E | _), IncludeAggregation) =
        extractAttributeRefsFromExpression_nd(E, IncludeAggregation).
    extractAttributeRefsFromExpression_nd(setTimeZoneForInnerOperations(E, _), IncludeAggregation) =
        extractAttributeRefsFromExpression_nd(E, IncludeAggregation).
    extractAttributeRefsFromExpression_nd(setFirstWeekDayForInnerOperations(E, _), IncludeAggregation) =
        extractAttributeRefsFromExpression_nd(E, IncludeAggregation).
    extractAttributeRefsFromExpression_nd(setFirstMonthOfFiscalYearForInnerOperations(E, _), IncludeAggregation) =
        extractAttributeRefsFromExpression_nd(E, IncludeAggregation).

    extractAttributeRefsFromExpression_nd(relation(Left, _Op, Right, _), IncludeAggregation) = Result :-
        Result = extractAttributeRefsFromExpression_nd(Left, IncludeAggregation)
        or
        Result = extractAttributeRefsFromExpression_nd(Right, IncludeAggregation).
    extractAttributeRefsFromExpression_nd(like(_Str, E, _), IncludeAggregation) = extractAttributeRefsFromExpression_nd(E, IncludeAggregation).
    extractAttributeRefsFromExpression_nd(isnull(E, _), IncludeAggregation) = extractAttributeRefsFromExpression_nd(E, IncludeAggregation).

    extractAttributeRefsFromExpression_nd(exists(attrRef(AttributeReference, RefType), _), IncludeAggregation) =
            extractAttributeRefsFromExpression_nd(attrRef(AttributeReference, RefType), IncludeAggregation) :-
        Attribute = entityModel:tryGetAttributeFromPath(AttributeReference),
        Attribute:referEntity = "",
        !.
    extractAttributeRefsFromExpression_nd(exists(attrRef(EntityRef, RefType), _), IncludeAggregation) =
        extractAttributeRefsFromExpression_nd(attrRef(list::append(EntityRef, ["<DummyAttributeName>"]), RefType), IncludeAggregation).
    extractAttributeRefsFromExpression_nd(in_(Left, Right, _), IncludeAggregation) = E :-
        E = extractAttributeRefsFromExpression_nd(Left, IncludeAggregation)
        or
        E = extractAttributeRefsFromExpression_nd(Right, IncludeAggregation).
    extractAttributeRefsFromExpression_nd(is_subnode_of(A, P, E, _), IncludeAggregation) = Result :-
        Result = extractAttributeRefsFromExpression_nd(A, IncludeAggregation)
        or
        Result = extractAttributeRefsFromExpression_nd(P, IncludeAggregation)
        or
        Result = extractAttributeRefsFromExpression_nd(E, IncludeAggregation).
    extractAttributeRefsFromExpression_nd(and_(Expressions), IncludeAggregation) = extractAttributeRefsFromExpression_nd(E, IncludeAggregation) :-
        E in Expressions.
    extractAttributeRefsFromExpression_nd(or_(Expressions), IncludeAggregation) = extractAttributeRefsFromExpression_nd(E, IncludeAggregation) :-
        E in Expressions.
    extractAttributeRefsFromExpression_nd(if_then_else(_, E1, E2), IncludeAggregation) = Result :-
        Result = extractAttributeRefsFromExpression_nd(E1, IncludeAggregation)
        or
        Result = extractAttributeRefsFromExpression_nd(E2, IncludeAggregation).
    extractAttributeRefsFromExpression_nd(not_(E), IncludeAggregation) = extractAttributeRefsFromExpression_nd(E, IncludeAggregation).
        % REVISIT:
    extractAttributeRefsFromExpression_nd(over(Aggregation, PartitionByList, OrderByList, _RowsRange), IncludeAggregation) = Result :-
        Result = extractAttributeRefsFromExpression_nd(Aggregation, IncludeAggregation)
        or
        E1 in PartitionByList,
        Result = extractAttributeRefsFromExpression_nd(E1, IncludeAggregation)
        or
        E2 in OrderByList,
        Result = extractAttributeRefsFromExpression_nd(E2, IncludeAggregation).
    extractAttributeRefsFromExpression_nd(asof(Left, Right), IncludeAggregation) = extractAttributeRefsFromExpression_nd(E, IncludeAggregation) :-
        E in [Left, Right].
    extractAttributeRefsFromExpression_nd(all(Left), IncludeAggregation) = extractAttributeRefsFromExpression_nd(E, IncludeAggregation) :-
        E in [Left].
    extractAttributeRefsFromExpression_nd(containedin(Left, From, To), IncludeAggregation) =
            extractAttributeRefsFromExpression_nd(E, IncludeAggregation) :-
        E in [Left, From, To].

%
%2DO: This is just copy of code above - needs deep consideration to unite!!!!
predicates
    extractAttributeRefsFromExpressionWithDeepFiltering_nd : (expression Expression) -> string* AttributeRef nondeterm.
clauses
    extractAttributeRefsFromExpressionWithDeepFiltering_nd(attrRef(AttributeRef, _)) = AttributeRef.
    extractAttributeRefsFromExpressionWithDeepFiltering_nd(function(_, Expressions)) = extractAttributeRefsFromExpressionWithDeepFiltering_nd(E) :-
        E in Expressions.
    extractAttributeRefsFromExpressionWithDeepFiltering_nd(timepart(E, _)) = extractAttributeRefsFromExpressionWithDeepFiltering_nd(E).
    extractAttributeRefsFromExpressionWithDeepFiltering_nd(intervals(E, _, _)) = extractAttributeRefsFromExpressionWithDeepFiltering_nd(E).
    extractAttributeRefsFromExpressionWithDeepFiltering_nd(regularNumberIntervals(E, _, _, _)) =
        extractAttributeRefsFromExpressionWithDeepFiltering_nd(E).
    extractAttributeRefsFromExpressionWithDeepFiltering_nd(regularTimeIntervals(E, _, _, _, _)) =
        extractAttributeRefsFromExpressionWithDeepFiltering_nd(E).
    extractAttributeRefsFromExpressionWithDeepFiltering_nd(calendarPeriods(:E = E | _)) = extractAttributeRefsFromExpressionWithDeepFiltering_nd(E).
    extractAttributeRefsFromExpressionWithDeepFiltering_nd(setTimeZoneForInnerOperations(E, _)) =
        extractAttributeRefsFromExpressionWithDeepFiltering_nd(E).
    extractAttributeRefsFromExpressionWithDeepFiltering_nd(setFirstWeekDayForInnerOperations(E, _)) =
        extractAttributeRefsFromExpressionWithDeepFiltering_nd(E).
    extractAttributeRefsFromExpressionWithDeepFiltering_nd(setFirstMonthOfFiscalYearForInnerOperations(E, _)) =
        extractAttributeRefsFromExpressionWithDeepFiltering_nd(E).

    extractAttributeRefsFromExpressionWithDeepFiltering_nd(periodFilter(_, _, _, periodFilterControl(PeriodFilterItems), _, _)) = AttributeRef :-
        if Item in PeriodFilterItems and
            (Item = entity(EntityName) and entityModel:getPeriodAttributes_nd(EntityName, AttributeName, _)
                or Item = attribute(EntityName, AttributeName, _))
        then
            AttributeRef = [EntityName, AttributeName]
        else
            fail
        end if.

    extractAttributeRefsFromExpressionWithDeepFiltering_nd(relation(Left, _Op, Right, true)) = Result :-
        Result = extractAttributeRefsFromExpressionWithDeepFiltering_nd(Left)
        or
        Result = extractAttributeRefsFromExpressionWithDeepFiltering_nd(Right).
    extractAttributeRefsFromExpressionWithDeepFiltering_nd(like(_Str, E, true)) = extractAttributeRefsFromExpressionWithDeepFiltering_nd(E).
    extractAttributeRefsFromExpressionWithDeepFiltering_nd(isnull(E, true)) = extractAttributeRefsFromExpressionWithDeepFiltering_nd(E).
    extractAttributeRefsFromExpressionWithDeepFiltering_nd(exists(attrRef(EntityRef, AT), true)) =
        extractAttributeRefsFromExpressionWithDeepFiltering_nd(attrRef(list::append(EntityRef, ["<DummyAttributeName>"]), AT)).
    extractAttributeRefsFromExpressionWithDeepFiltering_nd(in_(Left, Right, true)) = E :-
        E = extractAttributeRefsFromExpressionWithDeepFiltering_nd(Left)
        or
        E = extractAttributeRefsFromExpressionWithDeepFiltering_nd(Right).
    extractAttributeRefsFromExpressionWithDeepFiltering_nd(is_subnode_of(A, P, E, true)) = Result :-
        Result = extractAttributeRefsFromExpressionWithDeepFiltering_nd(A)
        or
        Result = extractAttributeRefsFromExpressionWithDeepFiltering_nd(P)
        or
        Result = extractAttributeRefsFromExpressionWithDeepFiltering_nd(E).
    extractAttributeRefsFromExpressionWithDeepFiltering_nd(and_(Expressions)) = extractAttributeRefsFromExpressionWithDeepFiltering_nd(E) :-
        E in Expressions.
    extractAttributeRefsFromExpressionWithDeepFiltering_nd(or_(Expressions)) = extractAttributeRefsFromExpressionWithDeepFiltering_nd(E) :-
        E in Expressions.
    extractAttributeRefsFromExpressionWithDeepFiltering_nd(if_then_else(_, E1, E2)) = Result :-
        Result = extractAttributeRefsFromExpressionWithDeepFiltering_nd(E1)
        or
        Result = extractAttributeRefsFromExpressionWithDeepFiltering_nd(E2).
    extractAttributeRefsFromExpressionWithDeepFiltering_nd(not_(E)) = extractAttributeRefsFromExpressionWithDeepFiltering_nd(E).
        % REVISIT:
    extractAttributeRefsFromExpressionWithDeepFiltering_nd(over(Aggregation, PartitionByList, OrderByList, _RowsRange)) = Result :-
        Result = extractAttributeRefsFromExpressionWithDeepFiltering_nd(Aggregation)
        or
        E1 in PartitionByList,
        Result = extractAttributeRefsFromExpressionWithDeepFiltering_nd(E1)
        or
        E2 in OrderByList,
        Result = extractAttributeRefsFromExpressionWithDeepFiltering_nd(E2).
    extractAttributeRefsFromExpressionWithDeepFiltering_nd(asof(Left, Right)) = extractAttributeRefsFromExpressionWithDeepFiltering_nd(E) :-
        E in [Left, Right].
    extractAttributeRefsFromExpressionWithDeepFiltering_nd(all(Left)) = extractAttributeRefsFromExpressionWithDeepFiltering_nd(E) :-
        E in [Left].
    extractAttributeRefsFromExpressionWithDeepFiltering_nd(containedin(Left, From, To)) = extractAttributeRefsFromExpressionWithDeepFiltering_nd(E) :-
        E in [Left, From, To].

%=====================================================================================================
% Retrieve the Function parameters from the Filter
% The Atribue refernces are NOT expanded to full path and default attribute expanded.
%=====================================================================================================
domains
    functionArgumentsMAP = mapM{string* AttributeRef, expression Value}.

predicates
    retrieveFunctionArguments : (dataSet, expression Filter) -> tuple{expression FilterWithOutFunctionArguments, functionArgumentsMAP}.
clauses
    retrieveFunctionArguments(_DataSet, FilterInput) = tuple(FilterWithOutFunctionArguments, FunctionArgumentsMAP) :-
        FunctionArgumentsMAP = mapM_redBlack::new(),
        RootFiltering = if FilterInput = aql::null or FilterInput = and_(_) then FilterInput else and_([FilterInput]) end if,
        Filter =
            [ Expr ||
                RootFiltering = and_(AndList),
                Expr in AndList,
                if Expr = relation(attrRef(AttributeRef, AttributeAccessKind), eq, Val, _) and
                    AttrRefExpanded = expandAttrRefToEntityWithDefaultAttribute(AttributeRef, AttributeAccessKind, aql::none) and
                    _ = tryGetEntityRefFromPath(AttrRefExpanded) and Attribute = entityModel:tryGetAttributeFromPath(AttrRefExpanded) and
                    Attribute:isInput = true
                then
                    FunctionArgumentsMAP:set(AttrRefExpanded, Val),
                    fail
                end if
            ],
        FilterWithOutFunctionArguments = if Filter = [] then aql::null else aql::and_(Filter) end if.

/*
predicates
    extractInputParamAssignments : (expression Expression) -> string* AttributeRef nondeterm.
clauses
    extractInputParamAssignments(function(_, Expressions)) = extractInputParamAssignments(E) :-
        E in Expressions.
    extractInputParamAssignments(timepart(E, _)) = extractInputParamAssignments(E).
    extractInputParamAssignments(intervals(E, _, _)) = extractInputParamAssignments(E).
    extractInputParamAssignments(regularNumberIntervals(E, _, _, _)) =
        extractInputParamAssignments(E).
    extractInputParamAssignments(regularTimeIntervals(E, _, _, _, _)) =
        extractInputParamAssignments(E).
    extractInputParamAssignments(calendarPeriods(:E = E | _)) = extractInputParamAssignments(E).
    extractInputParamAssignments(setTimeZoneForInnerOperations(E, _)) =
        extractInputParamAssignments(E).
    extractInputParamAssignments(setFirstWeekDayForInnerOperations(E, _)) =
        extractInputParamAssignments(E).
    extractInputParamAssignments(setFirstMonthOfFiscalYearForInnerOperations(E, _)) =
        extractInputParamAssignments(E).

    extractInputParamAssignments(periodFilter(_, _, _, periodFilterControl(PeriodFilterItems), _, _)) = AttributeRef :-
        if Item in PeriodFilterItems and
            (Item = entity(EntityName) and entityModel:getPeriodAttributes_nd(EntityName, AttributeName, _)
                or Item = attribute(EntityName, AttributeName, _))
        then
            AttributeRef = [EntityName, AttributeName]
        else
            fail
        end if.

    extractInputParamAssignments(relation(attrRef(AttributeRef, AttributeAccessKind), eq, Right, true)) = Result :-

                if Expr = relation(attrRef(AttributeRef, AttributeAccessKind), eq, Val, _) and
                    AttrRefExpanded = expandAttrRefToEntityWithDefaultAttribute(AttributeRef, AttributeAccessKind, aql::none) and
                    _ = tryGetEntityRefFromPath(AttrRefExpanded) and Attribute = entityModel:tryGetAttributeFromPath(AttrRefExpanded) and
                    Attribute:isInput = true



    extractInputParamAssignments(relation(Left, _Op, Right, true)) = Result :-
        Result = extractInputParamAssignments(Left)
        or
        Result = extractInputParamAssignments(Right).
    extractInputParamAssignments(like(_Str, E, true)) = extractInputParamAssignments(E).
    extractInputParamAssignments(isnull(E, true)) = extractInputParamAssignments(E).
    extractInputParamAssignments(exists(attrRef(EntityRef, AT), true)) =
        extractInputParamAssignments(attrRef(list::append(EntityRef, ["<DummyAttributeName>"]), AT)).
    extractInputParamAssignments(in_(Left, Right, true)) = E :-
        E = extractInputParamAssignments(Left)
        or
        E = extractInputParamAssignments(Right).
    extractInputParamAssignments(is_subnode_of(A, P, E, true)) = Result :-
        Result = extractInputParamAssignments(A)
        or
        Result = extractInputParamAssignments(P)
        or
        Result = extractInputParamAssignments(E).
    extractInputParamAssignments(and_(Expressions)) = extractInputParamAssignments(E) :-
        E in Expressions.
    extractInputParamAssignments(or_(Expressions)) = extractInputParamAssignments(E) :-
        E in Expressions.
    extractInputParamAssignments(if_then_else(_, E1, E2)) = Result :-
        Result = extractInputParamAssignments(E1)
        or
        Result = extractInputParamAssignments(E2).
    extractInputParamAssignments(not_(E)) = extractInputParamAssignments(E).
        % REVISIT:
    extractInputParamAssignments(over(Aggregation, PartitionByList, OrderByList, _RowsRange)) = Result :-
        Result = extractInputParamAssignments(Aggregation)
        or
        E1 in PartitionByList,
        Result = extractInputParamAssignments(E1)
        or
        E2 in OrderByList,
        Result = extractInputParamAssignments(E2).
    extractInputParamAssignments(asof(Left, Right)) = extractInputParamAssignments(E) :-
        E in [Left, Right].
    extractInputParamAssignments(all(Left)) = extractInputParamAssignments(E) :-
        E in [Left].
    extractInputParamAssignments(containedin(Left, From, To)) = extractInputParamAssignments(E) :-
        E in [Left, From, To].
*/
%=====================================================================================================
%     Expand Attribute references in expressions to full references from CommonRoot
% If there is Count to Entity with no attribute reference we insert a Star as Atribute
%=====================================================================================================
predicates
    expandAttributeReferences : (string CommonRoot, colSpec* ColSpecsWithAbreviatedPaths) -> colSpec* ColSpecsWithFullPaths.
clauses
    expandAttributeReferences(CommonRoot, ColSpecsWithAbreviatedPaths) =
        [ col(ColNo, expandAttributeReferencesInExpression(CommonRoot, Expression, Aggregation), Aggregation, Sorting) ||
            col(ColNo, Expression, Aggregation, Sorting) in ColSpecsWithAbreviatedPaths
        ].

predicates
    expandAttributeReferencesInExpression : (string CommonRoot, expression Expression, aql::aggregationKind) -> expression ConvertedExpression.
clauses
    expandAttributeReferencesInExpression(CommonRoot, Expression, Aggregation) =
        convExpr(Expression,
            { (E) = Result :-
                if E = attrRef(AttributeRef, RefKind) then
                    AttrRefListWithFullPath = expandAttrRefToFullPath(CommonRoot, AttributeRef, RefKind, Aggregation),
                    Result = expandExpressionsInEntityModel(attrRef(AttrRefListWithFullPath, RefKind), [])
                elseif E = aggregate(AggKind, Expressions) then
                    Result = aggregate(AggKind, [ expandAttributeReferencesInExpression(CommonRoot, EE, AggKind) || EE in Expressions ])
                else
                    fail
                end if
            }).

predicates
    expandExpressionsInEntityModel : (expression, expression* Visited) -> expression.
clauses
    expandExpressionsInEntityModel(E, Visited) = Result :-
        if E = attrRef(AttrRef, _RefKind) and AttributeName = tryGetAttributeNameFromPath(AttrRef) and AttributeName >< "*" and
            Attribute = entityModel:tryGetAttributeFromPath(AttrRef) and Attribute:expression <> ""
        then
            ExpressionFromEntityModel = parseInput::getExpressionFromSyntaxTree(jsonObject::fromString(Attribute:expression)),
            EntityRef = getEntityRefFromPath(AttrRef),
            EntityName = entityModel:getReferredEntityNameFromEntityPath(EntityRef),
            Result =
                convExpr(ExpressionFromEntityModel,
                    { (attrRef(AttributeRef, RefKind)) = InnerResult :-
                        AttrRefListWithPathFromEntity = expandAttrRefToFullPath(EntityName, AttributeRef, RefKind, aql::none),
                        AttrRefListWithPathFromEntity == [EntityName | SubAttrRefList],
                        FinalPath = list::append(EntityRef, SubAttrRefList),
                        if aql::attrRef(FinalPath, RefKind) in Visited then
                            serviceException::userErrorf("Loop in expression: %", FinalPath)
                        end if,
                        InnerResult = expandExpressionsInEntityModel(attrRef(FinalPath, RefKind), [attrRef(FinalPath, RefKind) | Visited])
                    }),
            succeed
        else
            Result = E
        end if.

clauses
    expandFiltersToFullPath(CommonRoot, FilterWithAbreviatedPaths) = Result :-
        if Result =
                tryConvAttrRefInFilter(FilterWithAbreviatedPaths,
                    { (AttrRef, RefKind) = FullyExpanded :-
                        AttrRefListWithPathFromCommonRoot = entityModel:tryMakeFullPathToRoot(CommonRoot, AttrRef),
                        AttrRefWithFullPath = expandAttrRefToEntityWithDefaultAttribute(AttrRefListWithPathFromCommonRoot, RefKind, aql::none),
                        FullyExpanded = expandExpressionsInEntityModel(attrRef(AttrRefWithFullPath, RefKind), [])
                    })
        then
        else
            Result = aql::null
        end if.

predicates
    expandFiltersToFullPathForSubQuery : (exprEnvironment, string RootEntityName, expression FilterWithAbreviatedPaths)
        -> expression FilterWithFullPaths.
clauses
    expandFiltersToFullPathForSubQuery(Env, RootEntityName, FilterWithAbreviatedPaths) = Result :-
        ENV = env(:Dataset = Dataset, :IsInsideFilter = IsInsideFilter | _),
        if IsInsideFilter = false and
            Result =
                tryConvAttrRefInFilter(FilterWithAbreviatedPaths,
                    { (AttrRef, RefKind) = FullyExpandedExp :-
                        AttrRefWithFullPath = expandAttrRefToEntityWithDefaultAttribute(AttrRef, RefKind, aql::none),
                        EntityRef = getEntityRefFromPath(AttrRefWithFullPath),
                        if _ = DataSet:tryget(EntityRef) then
                            FullyExpandedExp = expandExpressionsInEntityModel(attrRef(AttrRefWithFullPath, RefKind), [])
                        else
                            AttrRefListWithPathFromCommonRoot = entityModel:tryMakeFullPathToRoot(RootEntityName, AttrRefWithFullPath),
                            FullyExpandedExp = expandExpressionsInEntityModel(attrRef(AttrRefListWithPathFromCommonRoot, RefKind), [])
                        end if
                    })
        then
        else
            Result = aql::null
        end if.

predicates
    expandAttrRefToFullPath : (string CommonRoot, string* AttributeRef, attributeAccessKind, aggregationKind) -> string* AttrRefListWithFullPath.
clauses
    expandAttrRefToFullPath(_CommonRootEntity, AttributeRef, _AttributeAccessKind, _) = AttributeRef :-
        AttributeRef = ["#EnumerateDates" | _],
        !.
    expandAttrRefToFullPath(CommonRoot, AttributeRef, AttributeAccessKind, AggregationKind) = Result :-
        if AttrRefListWithPathFromCommonRoot = entityModel:tryMakeFullPathToRoot(CommonRoot, AttributeRef) then
            AttrRefListWithFullPath =
                expandAttrRefToEntityWithDefaultAttribute(AttrRefListWithPathFromCommonRoot, AttributeAccessKind, AggregationKind),
            [E | L] == AttrRefListWithFullPath,
            Result = [E | optimizeAccessToKey(E, L)]
        else
            serviceException::frontendError("Cannot locate path to", AttributeRef)
        end if.

% If a reference is to the Primary Key; [Issue.WorkItem.ID] then just use [Issue.WorkItem]
predicates
    optimizeAccessToKey : (string EntityName, string* AttributeList) -> string* OptimizedAttributeList.
clauses
    optimizeAccessToKey(_, [A]) = [A] :-
        !.
    optimizeAccessToKey(E1, [A1Name, A2Name]) = [A1Name] :-
        tuple(DestEntityName, JOINList) = entityModel:tryGetReferEntity(E1, A1Name),
        JOINList = [],
        DestEntity = entityModel:getEntity(DestEntityName),
        DestEntity:keyAttributeName = A2Name,
        !.
    optimizeAccessToKey(Entity, [Attrib | L]) = [Attrib | L1] :-
        tuple(DestEntity, _) = entityModel:tryGetReferEntity(Entity, Attrib),
        !,
        L1 = optimizeAccessToKey(DestEntity, L).
    optimizeAccessToKey(_, L) = L.

% Eliminate references to Entities with Default attribute, so it is always ful Path to attribute
% Except count(*), which allows reference to an entity!
predicates
    expandAttrRefToEntityWithDefaultAttribute : (string* AbreviatedAttributeList, attributeAccessKind, aggregationKind AggregateKind)
        -> string* FullAttributeList.
clauses
    % getKey is used for DB Edit operations; here we do access the key Value
    expandAttrRefToEntityWithDefaultAttribute(List, getKey, _) = List :-
        !.
    expandAttrRefToEntityWithDefaultAttribute([Entity | AList], getLinkedValue, Agregate) = FullAtrRefList :-
        !,
        FullAtrRefList = expandAttrRefToEntityWithDefaultAttributeHelper(Entity, AList, Agregate).
    expandAttrRefToEntityWithDefaultAttribute(List, _, _) = _ :-
        serviceException::frontendError("Invalid Attribute reference", List).

predicates
    expandAttrRefToEntityWithDefaultAttributeHelper : (string Entity, string* AttributeList, aggregationKind AggregateKind) -> string* AttributeList.
clauses
    % If there is Count to Entity with no attribute reference we insert a Star as Atribute
    expandAttrRefToEntityWithDefaultAttributeHelper(Entity, [], count) = [Entity, "*"] :-
%        not(_ = entityModel:tryGetDefaultAttribute(Entity)),
        !.
    expandAttrRefToEntityWithDefaultAttributeHelper(Entity, [], _) = [Entity | ExpandedList] :-
        ExpandedList = getChainOfDefaultAttributes(Entity, []),
        !.
    expandAttrRefToEntityWithDefaultAttributeHelper(Entity, [Attrib | Rest], Agregate) = [Entity, Attrib | RestList] :-
        tuple(DestEntity, _) = entityModel:tryGetReferEntity(Entity, Attrib),
        [_ | RestList] = expandAttrRefToEntityWithDefaultAttributeHelper(DestEntity, Rest, Agregate),
        !.
    expandAttrRefToEntityWithDefaultAttributeHelper(Entity, [Attrib], _) = [Entity, Attrib] :-
        !.
    expandAttrRefToEntityWithDefaultAttributeHelper(_, List, _) = _ :-
        serviceException::frontendError("Invalid Attribute reference", List).

% The Default Attribute can link to another entity, which has a default attribute that links to another...
% And there can even be loops...
predicates
    getChainOfDefaultAttributes : (string Entity, string* VisitedEntities) -> string* AttributeList.
clauses
    getChainOfDefaultAttributes(Entity, VisitedEntities) = Result :-
        if DefaultAttribute = entityModel:tryGetDefaultAttribute(Entity) then
            Result =
                if Entity in VisitedEntities then
                    serviceException::frontendError("Loops in Default Attribute references: ", Entity)
                elseif tuple(DestEntity, _) = entityModel:tryGetReferEntity(Entity, DefaultAttribute) then
                    [DefaultAttribute | getChainOfDefaultAttributes(DestEntity, [Entity | VisitedEntities])]
                else
                    [DefaultAttribute]
                end if
        else
            serviceException::frontendError("Reference to an entity that has no default attribute: ", Entity)
        end if.

%=====================================================================================================
% Attribute Reference conversion function
% Will Fail is Attribute reference is Outside DataSet
%=====================================================================================================
domains
    attrRefConversionFunction = (string* AttrRef, attributeAccessKind) -> expression ConvertedExpression determ.

predicates
    tryConvAttrRefInFilter : (expression, attrRefConversionFunction) -> expression ConvertedExpression determ.
clauses
    tryConvAttrRefInFilter(attrRef(AR, AT), Func) = Func(AR, AT).
    tryConvAttrRefInFilter(value(Val), _) = value(Val).
    tryConvAttrRefInFilter(parameter(ParmNo), _) = parameter(ParmNo).
    tryConvAttrRefInFilter(function(Name, Expressions), Func) =
        function(Name,
            [ Attr ||
                E in Expressions,
                Attr = tryConvAttrRefInFilter(E, Func)
            ]).
    tryConvAttrRefInFilter(aggregate(Kind, Expressions), Func) = aggregate(Kind, ConvertedExpression) :-
        ConvertedExpression =
            [ Attr ||
                E in Expressions,
                Attr = tryConvAttrRefInFilter(E, Func)
            ],
        list::length(Expressions) = list::length(ConvertedExpression).
    tryConvAttrRefInFilter(timepart(E, Kind), Func) = timepart(tryConvAttrRefInFilter(E, Func), Kind).
    tryConvAttrRefInFilter(intervals(E, IntervalValues, ReturnValues), Func) =
        intervals(tryConvAttrRefInFilter(E, Func), IntervalValues, ReturnValues).
    tryConvAttrRefInFilter(regularNumberIntervals(E, IL, NV, P), Func) = regularNumberIntervals(tryConvAttrRefInFilter(E, Func), IL, NV, P).
    tryConvAttrRefInFilter(regularTimeIntervals(E, TPK, NP, ND, P), Func) = regularTimeIntervals(tryConvAttrRefInFilter(E, Func), TPK, NP, ND, P).
    tryConvAttrRefInFilter(calendarPeriods(E, TPK, P), Func) = calendarPeriods(tryConvAttrRefInFilter(E, Func), TPK, P).
    tryConvAttrRefInFilter(setTimeZoneForInnerOperations(E, Val), Func) = setTimeZoneForInnerOperations(tryConvAttrRefInFilter(E, Func), Val).
    tryConvAttrRefInFilter(setFirstWeekDayForInnerOperations(E, Val), Func) = setFirstWeekDayForInnerOperations(tryConvAttrRefInFilter(E, Func), Val).
    tryConvAttrRefInFilter(setFirstMonthOfFiscalYearForInnerOperations(E, Val), Func) =
        setFirstMonthOfFiscalYearForInnerOperations(tryConvAttrRefInFilter(E, Func), Val).

    tryConvAttrRefInFilter(periodFIlter(From, To, TimeParts, aql::none, FromDate, ToDate), Func) =
        periodFilter(tryConvAttrRefInFilter(From, Func), tryConvAttrRefInFilter(To, Func), TimeParts, aql::none, FromDate, ToDate).
    tryConvAttrRefInFilter(periodFIlter(From, To, TimeParts, periodFilterControl(PeriodFilterControlItems), FromDate, ToDate), Func) =
            periodFilter(tryConvAttrRefInFilter(From, Func), tryConvAttrRefInFilter(To, Func), TimeParts,
                periodFilterControl(PeriodFilterControlItemsExpanded), FromDate, ToDate) :-
        PeriodFilterControlItemsExpanded =
            [ expanded(X, PeriodAttributeType) ||
                Item in PeriodFilterControlItems,
                (Item = attribute(EntityName, AttributeName, PeriodAttributeType)
                    or Item = entity(EntityName) and entityModel:getPeriodAttributes_nd(EntityName, AttributeName, PeriodAttributeType)),
                X = Func([EntityName, AttributeName], getKey)
            ].
    tryConvAttrRefInFilter(relation(Left, Op, Right, DeepFiltering), Func) =
        relation(tryConvAttrRefInFilter(Left, Func), OP, tryConvAttrRefInFilter(Right, Func), DeepFiltering).
    tryConvAttrRefInFilter(like(Str, E, DeepFiltering), Func) = like(Str, tryConvAttrRefInFilter(E, Func), DeepFiltering).
    tryConvAttrRefInFilter(isnull(E, DeepFiltering), Func) = isnull(tryConvAttrRefInFilter(E, Func), DeepFiltering).
    tryConvAttrRefInFilter(exists(E, DeepFiltering), Func) = exists(tryConvAttrRefInFilter(E, Func), DeepFiltering).
    tryConvAttrRefInFilter(in_(Left, Right, DeepFiltering), Func) =
        in_(tryConvAttrRefInFilter(Left, Func), tryConvAttrRefInFilter(Right, Func), DeepFiltering).
    tryConvAttrRefInFilter(is_subnode_of(A, P, Val, DeepFiltering), Func) =
        is_subnode_of(tryConvAttrRefInFilter(A, Func), tryConvAttrRefInFilter(P, Func), tryConvAttrRefInFilter(Val, Func), DeepFiltering).
    tryConvAttrRefInFilter(and_(Expressions), Func) = Result :-
        ANDList =
            [ Attr ||
                E in Expressions,
                Attr = tryConvAttrRefInFilter(E, Func)
            ],
        ANDList <> [],
        Result = and_(ANDList).
    tryConvAttrRefInFilter(or_(Expressions), Func) = Result :-
        ORList =
            [ Attr ||
                E in Expressions,
                Attr = tryConvAttrRefInFilter(E, Func)
            ],
        Result = if ORList = [] then aql::null else or_(ORList) end if.
    tryConvAttrRefInFilter(not_(E), Func) = not_(tryConvAttrRefInFilter(E, Func)).
    tryConvAttrRefInFilter(if_then_else(C, E1, E2), Func) =
        if_then_else(tryConvAttrRefInFilter(C, Func), tryConvAttrRefInFilter(E1, Func), tryConvAttrRefInFilter(E2, Func)).
    tryConvAttrRefInFilter(aql::null, _) = aql::null.

%=====================================================================================================
% Skip Not Deep Filters Outside DataSet
%=====================================================================================================
class predicates
    skipNotDeepFiltersOutsideDataSet : (dataset, expression Filter) -> expression FilteredFilter.
clauses
    skipNotDeepFiltersOutsideDataSet(DataSet, Filter) = tryConvToFilterInDataset(Filter, DataSet, true) otherwise aql::null.

class predicates
    skipFiltersOutsideDataSet : (dataset, expression Filter) -> expression FilteredFilter.
clauses
    skipFiltersOutsideDataSet(DataSet, Filter) = tryConvToFilterInDataset(Filter, DataSet, false) otherwise aql::null.

class predicates
    tryConvToFilterInDataset : (expression, dataset, boolean DeepFilter) -> expression ConvertedExpression determ.
clauses
    tryConvToFilterInDataset(attrRef(AttributeRef, AT), _, true) = attrRef(AttributeRef, AT) :-
        !.
    tryConvToFilterInDataset(attrRef(AttributeRef, AT), DataSet, _) = attrRef(AttributeRef, AT) :-
        EntityRef = getEntityRefFromPath(AttributeRef),
        _ = DataSet:tryget(EntityRef),
        [RootEntity | _] = EntityRef,
        _ = DataSet:tryget([RootEntity]),
        !.
    tryConvToFilterInDataset(value(Val), _, _) = value(Val).
    tryConvToFilterInDataset(parameter(ParmNo), _, _) = parameter(ParmNo).
    tryConvToFilterInDataset(function(Name, Expressions), _, _) = function(Name, Expressions).
    tryConvToFilterInDataset(aggregate(Kind, Expressions), _, _) = aggregate(Kind, Expressions).
    tryConvToFilterInDataset(timepart(E, Kind), _, _) = timepart(E, Kind).
    tryConvToFilterInDataset(intervals(E, IntervalValues, ReturnValues), _, _) = intervals(E, IntervalValues, ReturnValues).
    tryConvToFilterInDataset(regularNumberIntervals(E, IL, NV, P), _, _) = regularNumberIntervals(E, IL, NV, P).
    tryConvToFilterInDataset(regularTimeIntervals(E, TPK, NP, ND, P), _, _) = regularTimeIntervals(E, TPK, NP, ND, P).
    tryConvToFilterInDataset(calendarPeriods(E, TPK, P), _, _) = calendarPeriods(E, TPK, P).
    tryConvToFilterInDataset(setTimeZoneForInnerOperations(E, Val), _, _) = setTimeZoneForInnerOperations(E, Val).
    tryConvToFilterInDataset(setFirstWeekDayForInnerOperations(E, Val), _, _) = setFirstWeekDayForInnerOperations(E, Val).
    tryConvToFilterInDataset(setFirstMonthOfFiscalYearForInnerOperations(E, Val), _, _) = setFirstMonthOfFiscalYearForInnerOperations(E, Val).

    %
    tryConvToFilterInDataset(periodFIlter(From, To, TimeParts, PeriodFilterControl, FromDate, ToDate), _, _) =
        periodFilter(From, To, TimeParts, PeriodFilterControl, FromDate, ToDate).
        %
    tryConvToFilterInDataset(relation(Expression, eq, value(aql::null), true), DataSet, DeepFilter) =
            tryConvToFilterInDataset(isnull(Expression, DeepFilter), DataSet, DeepFilter) :-
        !.
    tryConvToFilterInDataset(relation(value(aql::null), eq, Expression, true), DataSet, DeepFilter) =
            tryConvToFilterInDataset(isnull(Expression, DeepFilter), DataSet, DeepFilter) :-
        !.
    tryConvToFilterInDataset(relation(Expression, ne, value(aql::null), true), DataSet, DeepFilter) =
            tryConvToFilterInDataset(not_(isnull(Expression, DeepFilter)), DataSet, DeepFilter) :-
        !.
    tryConvToFilterInDataset(relation(value(aql::null), ne, Expression, true), DataSet, DeepFilter) =
            tryConvToFilterInDataset(not_(isnull(Expression, DeepFilter)), DataSet, DeepFilter) :-
        !.
        %
    tryConvToFilterInDataset(relation(Left, Op, Right, true), _, true) = relation(Left, Op, Right, true).
    tryConvToFilterInDataset(relation(Left, Op, Right, false), DataSet, _) =
        relation(tryConvToFilterInDataset(Left, DataSet, false), OP, tryConvToFilterInDataset(Right, DataSet, false), false).
        %
    tryConvToFilterInDataset(like(Str, E, true), _, true) = like(Str, E, true).
    tryConvToFilterInDataset(like(Str, E, false), DataSet, _) = like(Str, tryConvToFilterInDataset(E, DataSet, false), false).
        %
    tryConvToFilterInDataset(isnull(E, true), _, true) = isnull(E, true).
    tryConvToFilterInDataset(isnull(E, false), DataSet, _) = isnull(tryConvToFilterInDataset(E, DataSet, false), false).
        %
    tryConvToFilterInDataset(exists(E, true), _, true) = exists(E, true).
    tryConvToFilterInDataset(exists(E, false), DataSet, _) = exists(tryConvToFilterInDataset(E, DataSet, false), false).
        %
    tryConvToFilterInDataset(in_(Left, Right, true), _, true) = in_(Left, Right, true).
    tryConvToFilterInDataset(in_(Left, Right, false), DataSet, _) =
        in_(tryConvToFilterInDataset(Left, DataSet, false), tryConvToFilterInDataset(Right, DataSet, false), false).
        %
    tryConvToFilterInDataset(is_subnode_of(A, P, Val, true), _, true) = is_subnode_of(A, P, Val, true).
    tryConvToFilterInDataset(is_subnode_of(A, P, Val, false), DataSet, _) =
        is_subnode_of(tryConvToFilterInDataset(A, DataSet, false), tryConvToFilterInDataset(P, DataSet, false),
            tryConvToFilterInDataset(Val, DataSet, false), false).

    tryConvToFilterInDataset(and_(Expressions), DataSet, DeepFilter) = Result :-
        ANDList =
            [ Attr ||
                E in Expressions,
                Attr = tryConvToFilterInDataset(E, DataSet, DeepFilter)
            ],
        ANDList <> [],
        Result = and_(ANDList).

    tryConvToFilterInDataset(or_(Expressions), DataSet, DeepFilter) = Result :-
        ORList =
            [ Attr ||
                E in Expressions,
                Attr = tryConvToFilterInDataset(E, DataSet, DeepFilter)
            ],
        Result = if ORList = [] then aql::null else or_(ORList) end if.

    tryConvToFilterInDataset(not_(E), DataSet, DeepFilter) = not_(tryConvToFilterInDataset(E, DataSet, DeepFilter)).
    tryConvToFilterInDataset(if_then_else(C, E1, E2), DataSet, DeepFilter) = if_then_else(tryConvToFilterInDataset(C, DataSet, DeepFilter), E1, E2).
    tryConvToFilterInDataset(aql::null, _, _) = aql::null.

%=====================================================================================================
% Type checking and calculation
%=====================================================================================================
predicates
    calcColSpecTypes : (colSpec* ColSpecs, paramTypeMap ParameterTypeMap) -> tuple{attributetype, integer SQLSize}*.
clauses
    calcColSpecTypes(ColSpecs, ParameterTypeMap) =
        [ Type ||
            col(_, ColExpression, Aggregation, _) in ColSpecs,
            if ColExpression = parameter(ParmNo) and Aggregation = aql::none and s = ParameterTypeMap:get(ParmNo) then
                Type = tuple(s, -1)
            else
                ExprType = calcExprType(ColExpression, ParameterTypeMap),
                Type = if Aggregation = aql::none then ExprType else calcAgregateType(Aggregation, ExprType) end if
            end if
        ].

predicates
    calcExprType : (expression Expression, paramTypeMap) -> tuple{attributetype, integer Size}.
clauses
    calcExprType(attrRef(AR, _), _PTM) = Type :-
        AR == [Entity | AttributeNameList],
        Type = calcAttrType(Entity, AttributeNameList).
        % 2DO: we need to store and retrieve the types of COLALIAS
        % This is NOT DONE YET!
        % OPEN OPEN OPEN OPEN OPEN
        % Current solution works for all testcases; user will get an error if other side is not integer...

    calcExprType(colAlias(ColAlias), _PTM) = tuple(Typ, 0) :-
        Typ = getTypeForColAlias(ColAlias).
    calcExprType(value(Val), _) = tuple(calcAQLValueType(Val), 0).
    calcExprType(parameter(ParmNo), PTM) = tuple(PTM:get(ParmNo), 0).
    calcExprType(function(Name, Expressions), PTM) = tuple(ResultType, Size) :-
        ArgTypeSizes = [ calcExprType(E, PTM) || E in Expressions ],
        ArgTypes = [ tostring(ArgType) || tuple(ArgType, _) in ArgTypeSizes ],
        Entity = if E = entityModel:tryGetEntityByLowerCase(Name) then some(E) else core::none end if,
        if sqlServerType = dbmanagement::oracle and
            ResultType = entityModel:getAttrTypeFromSQL(dbMetaInfo::tryGetFuncType(odbcConn, Name), sqlServerType)
        then
        else
            ResultType = getAQLTypeFromString(exprRepository::getFuncType(string::toLowerCase(Name), list::length(ArgTypes), ArgTypes, Entity))
        end if,
        Size = exprRepository::getFuncReturnValueSize(Name).
    calcExprType(aggregate(Kind, Expressions), PTM) = ResultType :-
        Expressions == [E | _],
        ExprType = calcExprType(E, PTM),
        ResultType = calcAgregateType(Kind, ExprType).
    calcExprType(timepart(E, TimePartKind), PTM) = ResultType :-
        tuple(ExprType, _) = calcExprType(E, PTM),
        ResultType = calcTimePartType(TimePartKind, ExprType).
    calcExprType(intervals(E, ReturnValues, IntervalValues), PTM) = tuple(ResultType, 0) :-
        tuple(ExprType, _) = calcExprType(E, PTM),
        IntervalsTyp = calcAQLValueListType(IntervalValues),
        if not(_ = isCompatipleTypes(ExprType, IntervalsTyp)) then
            serviceException::frontendError("For Userdefines Intervals, the Values must have same type as the Intervals")
        end if,
        if list::length(IntervalValues) + 1 >< list::length(ReturnValues) then
            serviceException::frontendError("Wrong length of lists in Intervals")
        end if,
        ResultType = calcAQLValueListType(ReturnValues).
    calcExprType(regularNumberIntervals(E, IntervalLength, _NV, _P), PTM) = calcExprType(E, PTM) :-
        if IntervalLength <= 0 then
            serviceException::frontendError("Invalid Interval Length: ", IntervalLength)
        end if.
    calcExprType(regularTimeIntervals(E, TimePartKind, NP, _ND, _P), PTM) = tuple(Type, 0) :-
        tuple(AttributeType, _) = calcExprType(E, PTM),
        Type = if AttributeType = time and TimePartKind in [hour, minute, second] then time else datetime end if,
        _ = calcTimePartType(TimePartKind, AttributeType),
        if NP <= 0 then
            serviceException::frontendError("Invalid Number of Periods: ", NP)
        end if.
    calcExprType(calendarPeriods(E, TimePartKind, _), PTM) = ResultType :-
        ResultType = calcExprType(E, PTM),
        tuple(AttributeType, _) = ResultType,
        _ = calcTimePartType(TimePartKind, AttributeType).
    calcExprType(setTimeZoneForInnerOperations(E, _), PTM) = calcExprType(E, PTM).
    calcExprType(setFirstWeekDayForInnerOperations(E, _), PTM) = calcExprType(E, PTM).
    calcExprType(setFirstMonthOfFiscalYearForInnerOperations(E, _), PTM) = calcExprType(E, PTM).

    calcExprType(periodFilter(_, _, _, _, _, _), _) = tuple(attribute::b, 0).
    calcExprType(relation(Left, _, Right, _), PTM) = tuple(attribute::b, 0) :-
        tuple(LeftType, _) = calcExprType(Left, PTM),
        tuple(RightType, _) = calcExprType(Right, PTM),
        if LeftType >< RightType then
            if LeftType in [attribute::i, attribute::r, attribute::bigint] and RightType in [attribute::i, attribute::r, attribute::bigint] then
            elseif LeftType = attribute::b and Right = value(i(I)) and (I = 1 or I = 0) then
            elseif RightType = attribute::b and Left = value(i(I)) and (I = 1 or I = 0) then
            else
                exception::raise_definiteUser("Type Error: for relations, must have compatible types")
            end if
        end if.
    calcExprType(like(_, E, _), PTM) = tuple(attribute::b, 0) :-
        Typ = calcExprType(E, PTM),
        if Typ >< tuple(attribute::s, 0) then
            exception::raise_definiteUser("Type Error: Like takes a stringtype")
        end if.
    calcExprType(isnull(E, _), PTM) = tuple(attribute::b, 0) :-
        !,
        _ = calcExprType(E, PTM).
    calcExprType(exists(_, _), _) = tuple(attribute::b, 0).
    calcExprType(in_(Left, Right, _), PTM) = tuple(attribute::b, 0) :-
        tuple(LeftType, _) = calcExprType(Left, PTM),
        tuple(RightType, _) = calcExprType(Right, PTM),
        if LeftType >< RightType then
            if LeftType in [attribute::i, attribute::r, attribute::bigint] and RightType in [attribute::i, attribute::r, attribute::bigint] then
            end if
        elseif Left = value(list(L)) and list::length(L) > 1 then
            exception::raise_definiteUser("Left part of 'IN' operator must contain one value")
        end if.
        %2DO: Typechecking for is_subnode_of
    calcExprType(is_subnode_of(_A, _P, _Val, _), _PTM) = tuple(attribute::b, 0) :-
        %2DO: typechecking missing for is_subnode_of
        succeed.

    calcExprType(and_(Expressions), PTM) = tuple(attribute::b, 0) :-
        foreach E in Expressions and Type = calcExprType(E, PTM) do
            if Type >< tuple(attribute::b, 0) then
                exception::raise_definiteUser("Both sides of AND must be boolean expressions")
            end if
        end foreach.
    calcExprType(or_(Expressions), PTM) = tuple(attribute::b, 0) :-
        foreach E in Expressions and Type = calcExprType(E, PTM) do
            if Type >< tuple(attribute::b, 0) then
                exception::raise_definiteUser("Both sides of OR must be boolean expressions")
            end if
        end foreach.

    calcExprType(not_(E), PTM) = tuple(attribute::b, 0) :-
        if calcExprType(E, PTM) >< tuple(attribute::b, 0) then
            exception::raise_definiteUser("It must be a predicate inside NOT")
        end if.
    calcExprType(if_then_else(C, E1, E2), PTM) = Result :-
        if calcExprType(C, PTM) >< tuple(attribute::b, 0) then
            exception::raise_definiteUser("It must be a Condition in if-then-else")
        end if,
        if E1 = aql::null then
            Result = calcExprType(E2, PTM)
        elseif E2 = aql::null then
            Result = calcExprType(E1, PTM)
        else
            tuple(E1Type, Size1) = calcExprType(E1, PTM),
            tuple(E2Type, Size2) = calcExprType(E2, PTM),
            if ResultType = isCompatipleTypes(E1Type, E2Type) then
                Result = tuple(ResultType, math::max(Size1, Size2))
            else
                exception::raise_definiteUser("if if-then-else both then then and the elsepart must have same types")
            end if
        end if.
    calcExprType(aql::null, _) = tuple(attribute::b, 0).
    calcExprType(aql::logicalExprWithReferencesOutsideDataSet(E, _), PTM) = tuple(attribute::b, 0) :-
        _ = calcExprType(E, PTM).

    calcExprType(aql::over(_Aggregation, _PartitionBy, _OrderBy, _RowsRange), _) = tuple(attribute::r, 0).
    calcExprType(asof(E, _), PTM) = calcExprType(E, PTM).
    calcExprType(all(E), PTM) = calcExprType(E, PTM).
    calcExprType(containedin(E, _, _), PTM) = calcExprType(E, PTM).

class predicates
    calcAgregatetype : (aggregationKind, tuple{attributetype, integer Size}) -> tuple{attributetype, integer Size}.
clauses
    calcAgregatetype(AggregationKind, AttributeType) =
        if AggregationKind = count or AggregationKind = count_distinct or AggregationKind = count_notnull then
            tuple(i, 0)
        elseif AggregationKind = string_agg then
            tuple(s, 0)
        else
            AttributeType
        end if.

class predicates
    calcTimePartType : (timepartKind, attributeType) -> tuple{attributetype, integer Size}.
clauses
    calcTimePartType(TimepartKind, AttributeType) = ResultType :-
        if AttributeType in [b, s, i, r]
            or AttributeType = date and TimepartKind in [hour, minute, second, millisecond]
            or AttributeType = time and
            TimepartKind in [year, yearfiscal, halfyear, halfyearfiscal, quarter, quarterfiscal, month, week, isoweek, dayofyear, weekday, day]
        then
            exception::raise_definiteUser("Type Error for ussage of TimePart")
        else
            ResultType = tuple(i, 0)
        end if.

predicates
    calcAttrType : (string Entity, string* AttributeNameList) -> tuple{attributetype, integer Size}.
clauses
    calcAttrType(_Entity, ["*"]) = tuple(i, 0) :-
        !.
    calcAttrType(Entity, [Attrib]) = entityModel:getAttribType(odbcConn, Entity, Attrib) :-
        !.
    calcAttrType(Entity, [Attrib | Rest]) = Type :-
        tuple(DestEntity, _) = entityModel:tryGetReferEntity(Entity, Attrib),
        !,
        Type = calcAttrType(DestEntity, Rest).
    calcAttrType(_, _) = _ :-
        serviceException::internalError().

class predicates
    isCompatipleTypes : (attributetype Type1, attributetype Type2) -> attributetype ResultType determ.
clauses
    isCompatipleTypes(T, T) = T :-
        !.
    isCompatipleTypes(r, i) = r :-
        !.
    isCompatipleTypes(i, r) = r :-
        !.
    isCompatipleTypes(date, datetime) = date.

%=====================================================================================================
% calculate ODBC Long FieldList
%=====================================================================================================
class predicates
    calculateODBCLongFieldList : (integer* ResultSizes, integer LongFieldSize) -> boolean* IsLongFieldList.
clauses
    calculateODBCLongFieldList(ResultSizes, LongFieldSize) = IsLongFieldList :-
        if FieldSize in ResultSizes and (FieldSize < 0 or FieldSize > LongFieldSize) then
            IsLongFieldList =
                [ X ||
                    FieldSize1 in ResultSizes,
                    X = if FieldSize1 < 0 or FieldSize1 > LongFieldSize then true else false end if
                ]
        else
            IsLongFieldList = []
        end if.

%=====================================================================================================
% Create aliases for the Columns and Tables
%=====================================================================================================
domains
    colAlias = string.

facts
    colAlias : integer := 0.
    colType : (string ColAlias, attributetype).

predicates
    getNewColAlias : () -> colAlias.
clauses
    getNewColAlias() = string::concat("V_", toString(colAlias)) :-
        colAlias := colAlias + 1.

predicates
    getNewColAliasExp : (expression, exprEnvironment) -> colAlias.
clauses
    getNewColAliasExp(E, ENV) = string::concat("V_", toString(colAlias)) :-
        ENV = env(:ParamTypeMap = PTM | _),
        tuple(Type, _) = calcExprType(E, PTM),
        ColAlias = getNewColAlias(),
        assert(colType(ColAlias, Type)).

predicates
    getNewColAliasType : (attributetype) -> colAlias.
clauses
    getNewColAliasType(Type) = string::concat("V_", toString(colAlias)) :-
        ColAlias = getNewColAlias(),
        assert(colType(ColAlias, Type)).

predicates
    getTypeForColAlias : (string ColAlias) -> attributetype.
clauses
    getTypeForColAlias(ColAlias) = Type :-
        colType(ColAlias, Type),
        !.
    getTypeForColAlias(_) = _ :-
        serviceException::internalError().

facts
    tableAlias : integer := 0.

predicates
    getNewTableAlias : () -> string TableAlias.
clauses
    getNewTableAlias() = string::concat("T_", toString(tableAlias)) :-
        tableAlias := tableAlias + 1.

%=====================================================================================================
% RegularTimeIntervals function
%=====================================================================================================
constants
    dtFormat = "YYYY-MM-DD hh24:mi:ss".

predicates
    genSQLRegularTimeIntervals : (string EXPR, timepartKind TimepartKind, integer NumberOfPeriods, string NormDate, intervalPoint Point,
        attributetype ExprType) -> string Result.
clauses
    genSQLRegularTimeIntervals(EXPR, TimepartKind, NumberOfPeriods, NormDateStr, Point, ExprType) = Result :-
        if sqlServerType = oracle then
            Result = genSQLRegularTimeIntervalsOracle(EXPR, TimepartKind, NumberOfPeriods, string::replaceFirst(NormDateStr, ".000", ""), Point)
        elseif sqlServerType = postgreSql then
            % time has no date part in PostgreSQL; put it on 1900-01-01 like MS-SQL does
            EXPRAsTimestamp = if ExprType = time then string::format("(DATE '1900-01-01' + %)", EXPR) else string::format("CAST(% AS timestamp)", EXPR) end if,
            ResultTemp = genSQLRegularTimeIntervalsPostgreSql(EXPRAsTimestamp, TimepartKind, NumberOfPeriods, NormDateStr, Point),
            Result = if ExprType = time then string::format("CAST(% AS time)", ResultTemp) else ResultTemp end if
        else
            ResultTemp = genSQLRegularTimeIntervalsMSSQL(EXPR, TimepartKind, NumberOfPeriods, NormDateStr, Point),
            Result = if ExprType = time then string::format("convert(time, %s)", ResultTemp) else ResultTemp end if
        end if.

class predicates
    genSQLRegularTimeIntervalsMSSQL : (string EXPR, timepartKind TimepartKind, integer NumberOfPeriods, string NormDate, intervalPoint Point)
        -> string Result.
clauses
    genSQLRegularTimeIntervalsMSSQL(EXPR, year, NumberOfPeriods, NormDate, Point) = Result :-
        !,
        Result1 =
            string::format("Dateadd(year, ((cast(datediff(month, dateadd(day,-day(%)+1,%),dateadd(day,-day(%)+1,%))/12/% as int))*%) + %/2, %)",
                NormDate, NormDate, NormDate, EXPR, NumberOfPeriods, NumberOfPeriods, NumberOfPeriods, NormDate),
        Result = string::format(getFormatStr(year, Point, NumberOfPeriods), Result1).

    genSQLRegularTimeIntervalsMSSQL(EXPR, halfyear, _NumberOfPeriods, NormDate, Point) = Result :-
        !,
        Result1 =
            string::format("Dateadd(quarter, ((cast(datediff(month, dateadd(day,-day(%)+1,%),dateadd(day,-day(%)+1,%))/3/% as int))*%) + %/2, %)",
                NormDate, NormDate, NormDate, EXPR, 2, 2, 2, NormDate),
        Result = string::format(getFormatStr(quarter, Point, 2), Result1).

    genSQLRegularTimeIntervalsMSSQL(EXPR, quarter, NumberOfPeriods, NormDate, Point) = Result :-
        !,
        Result1 =
            string::format("Dateadd(quarter, ((cast(datediff(month, dateadd(day,-day(%)+1,%),dateadd(day,-day(%)+1,%))/3/% as int))*%) + %/2, %)",
                NormDate, NormDate, NormDate, EXPR, NumberOfPeriods, NumberOfPeriods, NumberOfPeriods, NormDate),
        Result = string::format(getFormatStr(quarter, Point, NumberOfPeriods), Result1).

    genSQLRegularTimeIntervalsMSSQL(EXPR, month, NumberOfPeriods, NormDate, Point) = Result :-
        !,
        Result1 =
            string::format("Dateadd(month, ((cast(datediff(month, dateadd(day,-day(%)+1,%),dateadd(day,-day(%)+1,%))/% as int))*% + %/2), %)",
                NormDate, NormDate, NormDate, EXPR, NumberOfPeriods, NumberOfPeriods, NumberOfPeriods, NormDate),
        Result = string::format(getFormatStr(month, Point, NumberOfPeriods), Result1).

    genSQLRegularTimeIntervalsMSSQL(EXPR, week, NumberOfPeriods, NormDate, Point) = Result :-
        !,
        Result1 =
            string::format("Dateadd(week, ((cast(datediff(day, %, %)/7/% as int))*%) + %/2, %)", NormDate, EXPR, NumberOfPeriods, NumberOfPeriods,
                NumberOfPeriods, NormDate),
        Result = string::format(getFormatStr(week, Point, NumberOfPeriods), Result1).

    genSQLRegularTimeIntervalsMSSQL(EXPR, day, NumberOfPeriods, NormDate, Point) = Result :-
        !,
        Result1 =
            string::format("Dateadd(day, ((cast(datediff(hour, %, %)/24/% as int))*%) + %/2, %)", NormDate, EXPR, NumberOfPeriods, NumberOfPeriods,
                NumberOfPeriods, NormDate),
        Result = string::format(getFormatStr(day, Point, NumberOfPeriods), Result1).

    genSQLRegularTimeIntervalsMSSQL(EXPR, hour, NumberOfPeriods, NormDate, Point) = Result :-
        !,
        Result1 =
            string::format("Dateadd(hour, ((cast(datediff(minute, %, %)/60/% as int))*%) + %/2, %)", NormDate, EXPR, NumberOfPeriods,
                NumberOfPeriods, NumberOfPeriods, NormDate),
        Result = string::format(getFormatStr(hour, Point, NumberOfPeriods), Result1).

    genSQLRegularTimeIntervalsMSSQL(EXPR, minute, NumberOfPeriods, NormDate, Point) = Result :-
        !,
        Result1 =
            string::format("Dateadd(minute, ((cast(datediff(second, %, %)/60/% as int))*%) + %/2, %)", NormDate, EXPR, NumberOfPeriods,
                NumberOfPeriods, NumberOfPeriods, NormDate),
        Result = string::format(getFormatStr(minute, Point, NumberOfPeriods), Result1).

    genSQLRegularTimeIntervalsMSSQL(EXPR, second, NumberOfPeriods, NormDate, Point) = Result :-
        !,
        Result1 =
            string::format("Dateadd(second, ((cast(datediff(millisecond, %, %)/1000/% as int))*%) + %/2, %)", NormDate, EXPR, NumberOfPeriods,
                NumberOfPeriods, NumberOfPeriods, NormDate),
        Result = string::format(getFormatStr(second, Point, NumberOfPeriods), Result1).

    genSQLRegularTimeIntervalsMSSQL(EXPR, TimepartKind, NumberOfPeriods, NormDate, Point) = Result :-
        !,
        Result1 =
            string::format("Dateadd(%, ((cast(datediff(%, %, %) / % as int) + 0.5 )* %), %)", TimepartKind, TimepartKind, NormDate, EXPR,
                NumberOfPeriods, NumberOfPeriods, NormDate),
        Result = string::format(getFormatStr(TimepartKind, Point, NumberOfPeriods), Result1).

class predicates
    genSQLRegularTimeIntervalsOracle : (string EXPR, timepartKind TimepartKind, integer NumberOfPeriods, string NormDate, intervalPoint Point)
        -> string Result.
clauses
    genSQLRegularTimeIntervalsOracle(EXPR, TimepartKind, NumberOfPeriods, NormDate, _Point) = Result :-
        TimepartKind in [month, quarter],
        !,
        MonthsInDayPart = getMonthsInDatePart(TimepartKind),
        DaysInHalfOfAMonth = if NumberOfPeriods mod 2 = 0 then 0 else 15 end if,
        Result =
            string::format("to_char(ADD_MONTHS(to_date(%,'%'),floor(%*MONTHS_BETWEEN(cast(% as date), to_date(%,'%'))/%) + 1/2*%*%)+%, '%')",
                NormDate, dtFormat, MonthsInDayPart, EXPR, NormDate, dtFormat, MonthsInDayPart, MonthsInDayPart, NumberOfPeriods, DaysInHalfOfAMonth,
                dtFormat).

    genSQLRegularTimeIntervalsOracle(EXPR, year, NumberOfPeriods, NormDate, _Point) = Result :-
        !,
        MonthsInDayPart = getMonthsInDatePart(year),
        Result =
            string::format("to_char(ADD_MONTHS(to_date(%,'%'),floor(%*MONTHS_BETWEEN(cast(% as date), to_date(%,'%'))/%) + 1/2*%*%), '%')", NormDate,
                dtFormat, MonthsInDayPart, EXPR, NormDate, dtFormat, MonthsInDayPart, MonthsInDayPart, NumberOfPeriods, dtFormat).

    genSQLRegularTimeIntervalsOracle(EXPR, week, NumberOfPeriods, NormDate, _Point) = Result :-
        !,
        Result =
            string::format("to_char(to_timestamp(%, '%') + %*7*floor((cast(% as date)-to_date(%, '%'))/7/%) + %*7/2, '%')", NormDate, dtFormat,
                NumberOfPeriods, EXPR, NormDate, dtFormat, NumberOfPeriods, NumberOfPeriods, dtFormat).

    genSQLRegularTimeIntervalsOracle(EXPR, TimepartKind, NumberOfPeriods, NormDate, _Point) = Result :-
        TimepartKind in [day, hour, minute, second, millisecond],
        !,
        UnitsInOneDay = getUnitsInOneDay(TimepartKind),
        Result =
            string::format("to_char(to_timestamp(%, '%') + floor(%*(cast(% as date) - to_date(%, '%'))/%)/%*% + %/2/%, '%')", NormDate, dtFormat,
                UnitsInOneDay, EXPR, NormDate, dtFormat, NumberOfPeriods, UnitsInOneDay, NumberOfPeriods, NumberOfPeriods, UnitsInOneDay, dtFormat).
    genSQLRegularTimeIntervalsOracle(_, _, _, _, _) = _ :-
        serviceException::internalError().

%=====================================================================================================
% getFormatStr
%=====================================================================================================
class predicates
    getFormatStr : (timepartKind TimepartKind, intervalPoint Intervalpoint, integer IntervalLen) -> string DatePart.
clauses
    getFormatStr(_, start, 1) = "%" :-
        !.
    getFormatStr(year, start, IntervalLen) = string::concat("Dateadd(year, -", toString(IntervalLen div 2), ",%)") :-
        !.
    getFormatStr(year, middle, IntervalLen) = if IntervalLen mod 2 = 0 then "%" else "Dateadd(quarter, 2, %)" end if :-
        !.
    getFormatStr(year, end_, IntervalLen) =
            string::concat("DateAdd(second, -1, Dateadd(year,", toString(IntervalLen div 2 + IntervalLen mod 2), ",%))") :-
        !.
    getFormatStr(quarter, start, IntervalLen) = string::concat("Dateadd(quarter, -", toString(IntervalLen div 2), ",%)") :-
        !.
    getFormatStr(quarter, middle, IntervalLen) = if IntervalLen mod 2 = 0 then "%" else "Dateadd(day, 15, DateAdd(month, 1, %))" end if :-
        !.
    getFormatStr(quarter, end_, IntervalLen) =
            string::concat("DateAdd(second, -1, Dateadd(quarter, ", toString(IntervalLen div 2 + IntervalLen mod 2), ",%))") :-
        !.
    getFormatStr(month, start, IntervalLen) = string::concat("Dateadd(month, -", toString(IntervalLen div 2), ",%)") :-
        !.
    getFormatStr(month, middle, IntervalLen) = if IntervalLen mod 2 = 0 then "%" else "Dateadd(day, 15, %)" end if :-
        !.
    getFormatStr(month, end_, IntervalLen) =
            string::concat("DateAdd(second, -1, Dateadd(month, ", toString(IntervalLen div 2 + IntervalLen mod 2), ",%))") :-
        !.
    getFormatStr(week, start, IntervalLen) = string::concat("Dateadd(week, -", toString(IntervalLen div 2), ",%)") :-
        !.
    getFormatStr(week, middle, IntervalLen) = if IntervalLen mod 2 = 0 then "%" else "Dateadd(hour, 84, %)" end if :-
        !.
    getFormatStr(week, end_, IntervalLen) =
            string::concat("DateAdd(second, -1, Dateadd(week, ", toString(IntervalLen div 2 + IntervalLen mod 2), ",%))") :-
        !.
    getFormatStr(day, start, IntervalLen) = string::concat("Dateadd(day, -", toString(IntervalLen div 2), ",%)") :-
        !.
    getFormatStr(day, middle, IntervalLen) = if IntervalLen mod 2 = 0 then "%" else "Dateadd(hour, 12, %)" end if :-
        !.
    getFormatStr(day, end_, IntervalLen) =
            string::concat("DateAdd(second, -1, Dateadd(day, ", toString(IntervalLen div 2 + IntervalLen mod 2), ",%))") :-
        !.
    getFormatStr(hour, start, IntervalLen) = string::concat("Dateadd(hour, -", toString(IntervalLen div 2), ",%)") :-
        !.
    getFormatStr(hour, middle, IntervalLen) = if IntervalLen mod 2 = 0 then "%" else "Dateadd(minute, 30, %)" end if :-
        !.
    getFormatStr(hour, end_, IntervalLen) =
            string::concat("DateAdd(second, -1, Dateadd(hour, ", toString(IntervalLen div 2 + IntervalLen mod 2), ",%))") :-
        !.
    getFormatStr(minute, start, IntervalLen) = string::concat("Dateadd(minute, -", toString(IntervalLen div 2), ",%)") :-
        !.
    getFormatStr(minute, middle, IntervalLen) = Result :-
        Result = if IntervalLen mod 2 = 0 then "%" else "Dateadd(second, 30, %)" end if,
        !.
    getFormatStr(minute, end_, IntervalLen) =
            string::concat("DateAdd(second, -1, Dateadd(minute, ", toString(IntervalLen div 2 + IntervalLen mod 2), ",%))") :-
        !.
    getFormatStr(second, start, IntervalLen) = string::concat("Dateadd(second, -", toString(IntervalLen div 2), ",%)") :-
        !.
    getFormatStr(second, middle, IntervalLen) = if IntervalLen mod 2 = 0 then "%" else "Dateadd(millisecond, 500, %)" end if :-
        !.
    getFormatStr(second, end_, IntervalLen) =
            string::concat("DateAdd(millisecond, -1, Dateadd(millisecond, ", toString(IntervalLen div 2 + IntervalLen mod 2), ",%))") :-
        !.
    getFormatStr(_, _, _) = "%".

%=====================================================================================================
% RegularTimeIntervals for PostgreSQL - the same arithmetic as the MS-SQL version:
%   DATEDIFF(month, A, B)  -> difference of year*12 + month
%   DATEDIFF(day, A, B)    -> difference of the dates
%   DATEDIFF(hour/minute/second/millisecond, A, B) -> difference of the truncated timestamps
%   DATEADD(unit, N, D)    -> D + N * interval '1 unit'
% All differences are integers, so / truncates toward zero as in MS-SQL.
%=====================================================================================================
class predicates
    genSQLRegularTimeIntervalsPostgreSql : (string TS, timepartKind TimepartKind, integer NumberOfPeriods, string NormDate, intervalPoint Point)
        -> string Result.
clauses
    genSQLRegularTimeIntervalsPostgreSql(TS, TimepartKind, N, NormDateStr, Point) = Result :-
        ND = string::format("CAST(% AS timestamp)", NormDateStr),
        MonthDiff =
            string::format("CAST((extract(year from %) - extract(year from %)) * 12 + extract(month from %) - extract(month from %) AS int)", TS, ND,
                TS, ND),
        if TimepartKind = year then
            Result1 = string::format("(% + ((% / 12 / %) * % + % / 2) * interval '1 year')", ND, MonthDiff, N, N, N),
            FormatStr = getFormatStrPostgreSql(year, Point, N)
        elseif TimepartKind = halfyear then
            Result1 = string::format("(% + ((% / 3 / 2) * 2 + 2 / 2) * interval '3 month')", ND, MonthDiff),
            FormatStr = getFormatStrPostgreSql(quarter, Point, 2)
        elseif TimepartKind = quarter then
            Result1 = string::format("(% + ((% / 3 / %) * % + % / 2) * interval '3 month')", ND, MonthDiff, N, N, N),
            FormatStr = getFormatStrPostgreSql(quarter, Point, N)
        elseif TimepartKind = month then
            Result1 = string::format("(% + ((% / %) * % + % / 2) * interval '1 month')", ND, MonthDiff, N, N, N),
            FormatStr = getFormatStrPostgreSql(month, Point, N)
        elseif TimepartKind = week then
            DayDiff = string::format("(CAST(% AS date) - CAST(% AS date))", TS, ND),
            Result1 = string::format("(% + ((% / 7 / %) * % + % / 2) * interval '7 day')", ND, DayDiff, N, N, N),
            FormatStr = getFormatStrPostgreSql(week, Point, N)
        elseif TimepartKind = day then
            Result1 = string::format("(% + ((% / 24 / %) * % + % / 2) * interval '1 day')", ND, pgUnitDiff("hour", TS, ND, " / 3600"), N, N, N),
            FormatStr = getFormatStrPostgreSql(day, Point, N)
        elseif TimepartKind = hour then
            Result1 = string::format("(% + ((% / 60 / %) * % + % / 2) * interval '1 hour')", ND, pgUnitDiff("minute", TS, ND, " / 60"), N, N, N),
            FormatStr = getFormatStrPostgreSql(hour, Point, N)
        elseif TimepartKind = minute then
            Result1 = string::format("(% + ((% / 60 / %) * % + % / 2) * interval '1 minute')", ND, pgUnitDiff("second", TS, ND, ""), N, N, N),
            FormatStr = getFormatStrPostgreSql(minute, Point, N)
        elseif TimepartKind = second then
            Result1 =
                string::format("(% + ((% / 1000 / %) * % + % / 2) * interval '1 second')", ND, pgUnitDiff("milliseconds", TS, ND, " * 1000"), N, N,
                    N),
            FormatStr = getFormatStrPostgreSql(second, Point, N)
        elseif TimepartKind = millisecond then
            % DATEADD truncates the fractional number of units
            Result1 =
                string::format("(% + CAST(trunc((% / % + 0.5) * %) AS bigint) * interval '1 millisecond')", ND,
                    pgUnitDiff("milliseconds", TS, ND, " * 1000"), N, N),
            FormatStr = getFormatStrPostgreSql(millisecond, Point, N)
        else
            serviceException::userErrorF("Regular time intervals by '%s' are not supported for PostgreSQL", toString(TimepartKind))
        end if,
        Result = string::format(FormatStr, Result1).

class predicates
    pgUnitDiff : (string Unit, string TS, string ND, string ToUnit) -> string Diff.
clauses
    pgUnitDiff(Unit, TS, ND, ToUnit) =
        string::format("CAST(extract(epoch from date_trunc('%', %) - date_trunc('%', %))% AS bigint)", Unit, TS, Unit, ND, ToUnit).

%=====================================================================================================
% getFormatStr for PostgreSQL - the same adjustments as getFormatStr
%=====================================================================================================
class predicates
    getFormatStrPostgreSql : (timepartKind TimepartKind, intervalPoint Intervalpoint, integer IntervalLen) -> string FormatStr.
clauses
    getFormatStrPostgreSql(_, start, 1) = "%" :-
        !.
    getFormatStrPostgreSql(TimepartKind, Point, IntervalLen) = Result :-
        tuple(Unit, UnitsPerPeriod) = tryGetPostgreSqlIntervalUnit(TimepartKind),
        !,
        Result =
            if Point = start then
                pgAddFormat(Unit, -(IntervalLen div 2) * UnitsPerPeriod)
            elseif Point = middle then
                if IntervalLen mod 2 = 0 then "%" else getMiddleFormatPostgreSql(TimepartKind) end if
            elseif Point = end_ and TimepartKind = second then
                string::concat("(", pgAddFormat("millisecond", IntervalLen div 2 + IntervalLen mod 2), " - interval '1 millisecond')")
            elseif Point = end_ then
                string::concat("(", pgAddFormat(Unit, (IntervalLen div 2 + IntervalLen mod 2) * UnitsPerPeriod), " - interval '1 second')")
            else
                "%"
            end if.
    getFormatStrPostgreSql(_, _, _) = "%".

class predicates
    pgAddFormat : (string Unit, integer Amount) -> string FormatStr.
clauses
    pgAddFormat(Unit, Amount) = string::concat("(% + interval '", toString(Amount), " ", Unit, "')").

class predicates
    tryGetPostgreSqlIntervalUnit : (timepartKind) -> tuple{string Unit, integer UnitsPerPeriod} determ.
clauses
    tryGetPostgreSqlIntervalUnit(year) = tuple("year", 1).
    tryGetPostgreSqlIntervalUnit(quarter) = tuple("month", 3).
    tryGetPostgreSqlIntervalUnit(month) = tuple("month", 1).
    tryGetPostgreSqlIntervalUnit(week) = tuple("day", 7).
    tryGetPostgreSqlIntervalUnit(day) = tuple("day", 1).
    tryGetPostgreSqlIntervalUnit(hour) = tuple("hour", 1).
    tryGetPostgreSqlIntervalUnit(minute) = tuple("minute", 1).
    tryGetPostgreSqlIntervalUnit(second) = tuple("second", 1).

class predicates
    getMiddleFormatPostgreSql : (timepartKind) -> string FormatStr.
clauses
    getMiddleFormatPostgreSql(year) = "(% + interval '6 month')" :-
        !.
    getMiddleFormatPostgreSql(quarter) = "((% + interval '1 month') + interval '15 day')" :-
        !.
    getMiddleFormatPostgreSql(month) = "(% + interval '15 day')" :-
        !.
    getMiddleFormatPostgreSql(week) = "(% + interval '84 hour')" :-
        !.
    getMiddleFormatPostgreSql(day) = "(% + interval '12 hour')" :-
        !.
    getMiddleFormatPostgreSql(hour) = "(% + interval '30 minute')" :-
        !.
    getMiddleFormatPostgreSql(minute) = "(% + interval '30 second')" :-
        !.
    getMiddleFormatPostgreSql(second) = "(% + interval '500 millisecond')" :-
        !.
    getMiddleFormatPostgreSql(_) = "%".

%=====================================================================================================
% Get parameters from ParamValueMap
%=====================================================================================================
clauses
    getSQLParameters(ParamValueMap) = S:value :-
        S = varM{string}::new(""),
        foreach tuple(P, V) in ParamValueMap do
            if V = datetime(DateTime) then
                S:value := string::concat(S:value, string::format("%d:%s; ", P, timeZones::formatDateTimeForSQL(dbZoneID, DateTime)))
            else
                S:value := string::concat(S:value, string::format("%d:%s; ", P, aqlPrettyPrint::getStrFromValue(V)))
            end if
        end foreach.

end implement genSQL
