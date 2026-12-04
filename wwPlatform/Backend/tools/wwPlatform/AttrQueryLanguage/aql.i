% Copyright PDC

namespace wwPlatform

interface aql
    open core, attribute

%=====================================================================================================
% AQL Domains for input to GENSQL.PRO
%=====================================================================================================
domains
    aqlQuery =
        aqlQuery(
            colspec* ColSpecs,
            core::optional{string} RootEntity,
            expression Filter, % Must be boolean expression
            integer Limit,
            boolean Distinct,
            nullHandling NullHandling,
            continousScrollSpec,
            timeZone,
            integer FirstDayInWeek,
            integer FirstMonthOfFiscalYear,
            paramType*,
            boolean SpecialMainGroupHandling,
            boolean NoLock,
            boolean ReturnKeyValuePairForEditing).
    %
    % Frontend ask for data as a list of cols
    colspec = col(integer ColNo, expression ColExpression, aggregationKind Aggregation, sortSpec Sorting).
    %
    % Aggregation specified on they outher AQL level
    aggregationKind = group; sum; min; max; avg; count; count_distinct; count_notnull; sum_distinct; avg_distinct; string_agg; limit; none.
    %
    % Sorting specified on they outher AQL level
    sortSpec =
        sortSpec(integer ColOrderNo, boolean SortDesc, boolean SortOnValues);
        none.
    %
    % As specified in THeme Options for widget data query
    nullHandling = errorIfNulls; ignoreNulls; returnNulls.
    %
    % Ex.: OFFSET 1000 ROWS FETCH NEXT 50 ROWS
    continousScrollSpec =
        none;
        continousScrollSpec(expression, integer Fetch).
    %
    % This is used for SQL Update and Delete commands
    % Normally, when refering to an attribute that links to another Entity, we will return the value that it links to(Default Attr for this Entity)
    % But it is possible to return the 'Key' value if getKey is used.
    attributeAccessKind = getKey; getLinkedValue.
    %
    expression =
        attrRef(string* AttributeReference, attributeAccessKind);
        value(value Val);
        parameter(integer ParmNo);
        colAlias(string Alias);
        function(string Name, expression* Parms);
        aggregate(aggregationKind Aggregation, expression* Parms);
        intervals(expression E, value* ReturnValues, value* IntervalValues);
        regularNumberIntervals(expression E, real IntervalLength, real NormValue, intervalPoint Point);
        regularTimeIntervals(expression E, timepartKind, integer NumberOfPeriods, gmtTimeValue NormDateTime, intervalPoint Point);
        calendarPeriods(expression E, timepartKind, intervalPoint Point);
        timepart(expression E, timepartKind);
        setTimeZoneForInnerOperations(expression E, timeZone);
        setFirstWeekDayForInnerOperations(expression E, integer FirstWeekDay);
        setFirstMonthOfFiscalYearForInnerOperations(expression E, integer FirstMonthOfFiscalYear);
        if_then_else(expression C, expression E1, expression E2);
        over(expression Aggregation, expression* PartitionBy, expression* OrderBy, expression RowsRange);
        asof(expression E, expression Timestamp);
        all(expression E);
        containedin(expression E, expression FromDt, expression ToDt);
        %
        % Filter expressions
        periodFilter(expression From, expression To, timepartFilter*, periodFilterControl, expression FromDate, expression ToDate);
        relation(expression Left, relationOp RelationOp, expression Right, boolean DeepFiltering);
        like(expression String, expression E, boolean DeepFiltering);
        isnull(expression Expression, boolean DeepFiltering);
        exists(expression Expression, boolean DeepFiltering);
        in_(expression Left, expression Right, boolean DeepFiltering);
        is_subnode_of(expression Attribute, expression ParentAttribute, expression Value, boolean DeepFiltering);
        and_(expression* AndList);
        or_(expression* OrList);
        not_(expression E);
        %
        logicalExprWithReferencesOutsideDataSet(expression, string** ReferencesOutsideDataSet); % To be calculated during GenSQL
        %
        null.
    %
    % These are the constant values we use in AQL
    value =
        null;
        s(string Value);
        i(integer Value);
        bigint(integer64 Value);
        r(real Value);
        b(boolean Value);
        date(string);
        time(string);
        datetime(gmtTimeValue);
        list(value*).
    %
    %
    relationOp = lt; le; eq; ne; ge; gt.
    %
    %
    intervalPoint = start; middle; end_.
    %
    %
    timeZone = string.
    %
    %
    timepartKind =
        year; yearfiscal; halfyear; halfyearfiscal; quarter; quarterfiscal; month; week; isoweek; dayofyear; weekday; day; hour; minute; second;
        millisecond.
    %
    timePartFilter = timepartFilter(timepartKind, value* TimePartValues).
    paramType = tuple{integer ParmNo, attributetype}.
    paramValue = tuple{integer ParmNo, value}.
    %
    % Userspecified Entities and attribues that should be period filtered
    % Example: PeriodFIlterControl : [{entity:"Issue"},{attribute:"Message.TIme",periodType:"event"}]
    periodFilterControl =
        periodFilterControl(periodFilterItem*);
        none.
    periodFilterItem =
        entity(string ENtityName);
        attribute(string EntityName, string AttributeName, periodAttributeType);
        expanded(expression, periodAttributeType). %Used in GENSPQ for expanding filters to FullPath
%=====================================================================================================
% Mappings for Parameterized Values
%=====================================================================================================
    paramValueMap = mapM{integer ParmNo, value}.
    %
    % Types for the parameters
    paramTypeMap = mapM{integer ParmNo, attributetype Type}.
    %
    %

end interface aql
