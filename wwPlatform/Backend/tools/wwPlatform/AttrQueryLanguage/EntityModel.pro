% Copyright PDC
%
% @short
%         AQL model handling
%
% @end

namespace wwPlatform

implement entityModel
    open core, wwPlatform, json, pfc\log\, entity, attribute, wwPlatform\dataSources, dbManagement

%=====================================================================================================
% A mapping from Entity Names to ENtity Objects
%=====================================================================================================
facts
    entityMap : entityMap.
    datasourceID : integer.
    entityNamesMap : entityNamesMap := mapM_redBlack_cas::new().

class facts
    appPredefinedEntities : appSpecificAddPredefinedEntity* := erroneous.

%=====================================================================================================
% Initialization
%=====================================================================================================
clauses
    init(_ODBCConnection, AddPredefinedEntities) :-
        appPredefinedEntities := AddPredefinedEntities.

clauses
    newByString(DataSourceId, EntityModelAsString) :-
        EntityModelAsJSON = jsonObject::fromString(EntityModelAsString),
        newByJSON(DataSourceId, EntityModelAsJSON).

    newByJSON(DataSourceId, EntityModelAsJSON) :-
        datasourceID := DataSourceId,
        entityMap := getEntityModelFromJSON(DataSourceId, EntityModelAsJSON),
        foreach KeyName in entityMap:keyList do
            entityNamesMap:set(string::toLowerCase(KeyName), KeyName)
        end foreach,
        Attributes = mapM_redBlack::new(),
        %
        % year, quarter, month, week, day, hour, minute, second
        %
        AttributeYear = attribute::newPredef("Years", datetime, "Calculate into years", "Year"),
        AttributeYear:sqlCol := "Val",
        Attributes:set("Years", AttributeYear),
        %
        AttributeYearStart = attribute::newPredef("Years_StartOfPeriod", datetime, "Calculate into years from the Start of the period", "Year"),
        AttributeYearStart:sqlCol := "Val",
        Attributes:set("Years_StartOfPeriod", AttributeYearStart),
        %
        AttributeQuarter = attribute::newPredef("Quarters", datetime, "Calculate into quarters", "Quarter"),
        AttributeQuarter:sqlCol := "Val",
        Attributes:set("Quarters", AttributeQuarter),
        %
        AttributeQuarterStart =
            attribute::newPredef("Quarters_StartOfPeriod", datetime, "Calculate into quarters from the Start of the period", "Quarter"),
        AttributeQuarterStart:sqlCol := "Val",
        Attributes:set("Quarters_StartOfPeriod", AttributeQuarterStart),
        %
        AttributeMonth = attribute::newPredef("Months", datetime, "Calculate into months", "Month"),
        AttributeMonth:sqlCol := "Val",
        Attributes:set("Months", AttributeMonth),
        %
        AttributeMonthStart = attribute::newPredef("Months_StartOfPeriod", datetime, "Calculate into months from the Start of the period", "Month"),
        AttributeMonthStart:sqlCol := "Val",
        Attributes:set("Months_StartOfPeriod", AttributeMonthStart),
        %
        AttributeWeek = attribute::newPredef("Weeks", datetime, "Calculate into weeks", "Week"),
        AttributeWeek:sqlCol := "Val",
        Attributes:set("Weeks", AttributeWeek),
        %
        AttributeWeekStart = attribute::newPredef("Weeks_StartOfPeriod", datetime, "Calculate into weeks from the Start of the period", "Week"),
        AttributeWeekStart:sqlCol := "Val",
        Attributes:set("Weeks_StartOfPeriod", AttributeWeekStart),
        %
        AttributeDay = attribute::newPredef("Days", datetime, "Calculate into days", "Day"),
        AttributeDay:sqlCol := "Val",
        Attributes:set("Days", AttributeDay),
        %
        AttributeDayStart = attribute::newPredef("Days_StartOfPeriod", datetime, "Calculate into days from the Start of the period", "Day"),
        AttributeDayStart:sqlCol := "Val",
        Attributes:set("Days_StartOfPeriod", AttributeDayStart),
        %
        AttributeHour = attribute::newPredef("Hours", datetime, "Calculate into hours", "Hour"),
        AttributeHour:sqlCol := "Val",
        Attributes:set("Hours", AttributeHour),
        %
        AttributeHourStart = attribute::newPredef("Hours_StartOfPeriod", datetime, "Calculate into hours from the Start of the period", "Hour"),
        AttributeHourStart:sqlCol := "Val",
        Attributes:set("Hours_StartOfPeriod", AttributeHourStart),
        %
        AttributeMinute = attribute::newPredef("Minutes", datetime, "Calculate into minutes", "Minute"),
        AttributeMinute:sqlCol := "Val",
        Attributes:set("Minutes", AttributeMinute),
        %
        AttributeMinuteStart =
            attribute::newPredef("Minutes_StartOfPeriod", datetime, "Calculate into minutes from the Start of the period", "Minute"),
        AttributeMinuteStart:sqlCol := "Val",
        Attributes:set("Minutes_StartOfPeriod", AttributeMinuteStart),
        %
        Attribute15Minute = attribute::newPredef("15Minutes", datetime, "Calculate into 15 minutes", "Minute"),
        Attribute15Minute:sqlCol := "Val",
        Attributes:set("15Minutes", Attribute15Minute),
        %
        Attribute15MinuteStart =
            attribute::newPredef("15Minutes_StartOfPeriod", datetime, "Calculate into 15 minutes from the Start of the period", "Minute"),
        Attribute15MinuteStart:sqlCol := "Val",
        Attributes:set("15Minutes_StartOfPeriod", Attribute15MinuteStart),
        %
        Attribute20Minute = attribute::newPredef("20Minutes", datetime, "Calculate into 20 minutes", "Minute"),
        Attribute20Minute:sqlCol := "Val",
        Attributes:set("20Minutes", Attribute20Minute),
        %
        Attribute20MinuteStart =
            attribute::newPredef("20Minutes_StartOfPeriod", datetime, "Calculate into 20 minutes from the Start of the period", "Minute"),
        Attribute20MinuteStart:sqlCol := "Val",
        Attributes:set("20Minutes_StartOfPeriod", Attribute20MinuteStart),
        %
        Attribute30Minute = attribute::newPredef("30Minutes", datetime, "Calculate into 30minutes", "Minute"),
        Attribute30Minute:sqlCol := "Val",
        Attributes:set("30Minutes", Attribute30Minute),
        %
        Attribute30MinuteStart =
            attribute::newPredef("30Minutes_StartOfPeriod", datetime, "Calculate into 30minutes from the Start of the period", "Minute"),
        Attribute30MinuteStart:sqlCol := "Val",
        Attributes:set("30Minutes_StartOfPeriod", Attribute30MinuteStart),
        %
        AttributeSecond = attribute::newPredef("Seconds", datetime, "Calculate into seconds", "Second"),
        AttributeSecond:sqlCol := "Val",
        Attributes:set("Seconds", AttributeSecond),
        %
        AttributeSecondStart =
            attribute::newPredef("Seconds_StartOfPeriod", datetime, "Calculate into seconds from the Start of the period", "Second"),
        AttributeSecondStart:sqlCol := "Val",
        Attributes:set("Seconds_StartOfPeriod", AttributeSecondStart),
        %
        addPredefinedEntityEx(entityMap, "#EnumerateDates", "", "_EnumerateDates", "Days", "", Attributes,
            "Built-in entity to generate individual point in time (Years, Months, Quarters, ...)", "", false, false, dummyCallback),
        %if DataSourceId = 1 then
        addDefaultPathsPredefinedEntity(),
        addAttributesPredefEntity(),
        cache::addCachedQueryEntity(entityMap),
        cache::addCachedResultEntity(entityMap),
        %end if,
        if WrongPaths = tryGetWrongPathsFromJSON(EntityModelAsJSON) then
            updateWrongPaths(WrongPaths)
        end if,
        if CorrectPaths = tryGetCorrectPathsFromJSON(EntityModelAsJSON) then
            updateCorrectPaths(CorrectPaths)
        end if,
        if not(isErroneous(appPredefinedEntities)) then
            foreach PredefEntity in appPredefinedEntities do
                if tuple(EntityName, EntityKeyAttrName, EntityDefAttrName, EntityAttrMap, EntityDescription, IsEditableVirtualEntity, Callback) =
                        PredefEntity()
                then
                    addPredefinedEntityEx(entityMap, EntityName, EntityKeyAttrName, EntityName, EntityDefAttrName, "", EntityAttrMap,
                        EntityDescription, "", false, IsEditableVirtualEntity, Callback)
                end if
            end foreach
        end if.

clauses
    getfacts() = tuple(datasourceID, entityMap, shortestPathMap).

clauses
    getEntityNamesMap() = entityNamesMap.

%=====================================================================================================
%=====================================================================================================
% Utility predicates for accessing the Entity Model from GenSQL.PRO module
%=====================================================================================================
%=====================================================================================================
clauses
    tryGetEntity(EntityName) = Entity :-
        Entity = entityMap:tryGet(EntityName).

clauses
    tryGetEntityByLowerCase(LowerCaseEntityName) = Entity :-
        EntityName = entityNamesMap:tryGet(LowerCaseEntityName),
        Entity = entityMap:tryGet(EntityName).

clauses
    getEntity(EntityName) = entityMap:tryGet(EntityName) otherwise serviceException::userError("Unknown Entity: ", EntityName).

clauses
    tryGetAttribute(EntityName, AttributeName) = Attribute :-
        Entity = entityMap:tryGet(EntityName),
        Attribute = Entity:attributes:tryGet(AttributeName).

clauses
    getAttribute(EntityName, AttributeName) =
        tryGetAttribute(EntityName, AttributeName)
            otherwise serviceException::userError("Unknown AttributeName: ", AttributeName, ", For Entity: ", EntityName).

clauses
    tryGetEntityFromReference([EntityName]) = entityMap:tryGet(EntityName).

    tryGetEntityFromReference([EntityName, AttribName | Rest]) = ResultEntity :-
        Entity = entityMap:tryGet(EntityName),
        Attribute = Entity:tryGetAttribute(AttribName),
        ReferEntity = Attribute:referEntity,
        ResultEntity = tryGetEntityFromReference([ReferEntity | Rest]).

clauses
    isEntity(EntityName) :-
        _ = entityMap:tryGet(EntityName).

clauses
    getSQLTableName(EntityName) = SQLTableName :-
        Entity = getEntity(EntityName),
        SQLTableName = Entity:sqlTable.

clauses
    isFunction("__expression__") :-
        !,
        fail.
    isFunction(EntityName) :-
        Entity = getEntity(EntityName),
        true = Entity:isFunc.

clauses
    isVirtual(EntityName) :-
        Entity = getEntity(EntityName),
        true = Entity:isVirtual.

clauses
    getSQLColName(EntityName, AttribName) = SqlColName :-
        Entity = getEntity(EntityName),
        Attribute = Entity:getAttribute(AttribName),
        if Attribute:sqlCol >< "" then
            SQLColName = Attribute:sqlCol
        else
            % This is a quickfix to support editing of entities with Relations
            % This is not the proper solution
            Attribute:multiColJoin = [join(SQLColName, _)]
            orelse
            SqlColName = ""
        end if.

clauses
    tryGetKeyAttribute(EntityName) = tuple(KeyAttributeName, KeySQLCol) :-
        Entity = tryGetEntity(EntityName),
        KeyAttributeName = Entity:keyAttributeName,
        KeyAttributeName >< "",
        KeyAttribute = Entity:tryGetAttribute(KeyAttributeName),
        KeySQLCol = KeyAttribute:sqlCol.

clauses
    getKeyAttribute(EntityName) = tuple(KeyAttributeName, KeySQLCol) :-
        Entity = getEntity(EntityName),
        KeyAttributeName = Entity:keyAttributeName,
        KeyAttribute = Entity:getAttribute(KeyAttributeName),
        KeySQLCol = KeyAttribute:sqlCol.

clauses
    hasIdentityCol(EntityName) :-
        Entity = getEntity(EntityName),
        true = Entity:keyIsAutoGen.

clauses
    tryGetDefaultAttribute(EntityName) = DefaultAttrib :-
        Entity = getEntity(EntityName),
        DefaultAttrib = Entity:defaultAttributeName,
        "" >< DefaultAttrib.

clauses
    getDefaultAttribute(EntityName) = DefaultAttrib :-
        if DefaultAttrib = tryGetDefaultAttribute(EntityName) then
        else
            serviceException::userErrorf("Error entity: '%' has no default attibute", EntityName)
        end if.

clauses
    isEntityRef(EntityName, AttribName) :-
        Entity = getEntity(EntityName),
        Attribute = Entity:getAttribute(AttribName),
        "" >< Attribute:referEntity.

clauses
    isSimpleAttributeRef(EntityName, AttribName) :-
        not(isEntityRef(EntityName, AttribName)).

clauses
    hasAttribute(EntityName, AttribName) :-
        Entity = getEntity(EntityName),
        _ = Entity:attributes:tryGet(AttribName).

clauses
    tryGetReferEntity(EntityName, AttribName) = tuple(ReferEntity, MultiColJoinList) :-
        Entity = tryGetEntity(EntityName),
        Attribute = Entity:tryGetAttribute(AttribName),
        ReferEntity = Attribute:referEntity,
        "" >< ReferEntity,
        MultiColJoinList = Attribute:multiColJoin.

clauses
    getSQLColForSortOnValues(EntityName) = SQLColForSort :-
        Entity = getEntity(EntityName),
        SortAttributeName = Entity:sortAttributeName,
        if "" >< SortAttributeName then
            SortAttribute = Entity:getAttribute(SortAttributeName),
            SQLColForSort = SortAttribute:sqlCol
        else
            SQLColForSort = ""
        end if.

clauses
    getPeriodAttributes_nd(EntityName, AttributeName, PeriodType) :-
        Entity = getEntity(EntityName),
        tuple(AttributeName, Attribute) in Entity:attributes,
        PeriodType = Attribute:periodAttributeType,
        attribute::none >< PeriodType.

clauses
    get_ReferEntities_nd(EntityName, Type, AttributeName, ReferEntity) :-
        Entity = getEntity(EntityName),
        tuple(AttributeName, Attrib) in Entity:attributes,
        ReferEntity = Attrib:referEntity,
        "" >< ReferEntity,
        Type = Attrib:type.

clauses
    getAttribType(ODBCConnection, EntityName, AttributeName) = tuple(Type, Size) :-
        Entity = getEntity(EntityName),
        Attribute = Entity:getAttribute(AttributeName),
        TypeTemp = Attribute:type,
        Size = Attribute:length,
        if TypeTemp = i then
            if AttribType = sqlAttribType_Cache:tryGet([EntityName, AttributeName]) then
                Type = AttribType
            elseif ObjectInfo = getSQLObjectInfo(ODBCConnection, [Entity:sqlTable]) and
                tuple(_, _, _, ColList) = ObjectInfo:tryGet(string::toLowerCase(Entity:sqlTable)) and
                L = [ SQLType || tuple(Attribute:sqlCol, SQLType, _, _, _, _, _) in ColList ] and L = [SQLType]
            then
                Type = getAttrTypeFromSQL(SQLType, getServerType(ODBCConnection), false),
                sqlAttribType_Cache:set([EntityName, AttributeName], Type)
            else
                Type = TypeTemp
            end if
        else
            Type = TypeTemp
        end if.

clauses
    getExpression(EntityName, AttributeName) = Expression :-
        Entity = getEntity(EntityName),
        Attribute = Entity:getAttribute(AttributeName),
        Expression = Attribute:expression.

%=====================================================================================================
%=====================================================================================================
%          #DefaultPaths and #Attributes
%=====================================================================================================
%=====================================================================================================
%
%=====================================================================================================
% Adding predefined Entities for Default datasource: #ShortestPath
%=====================================================================================================
predicates
    addDefaultPathsPredefinedEntity : ().
clauses
    addDefaultPathsPredefinedEntity() :-
        AttributeList =
            [
                tuple("FromEntity", s, "From Entity", "From Entity"),
                tuple("ToEntity", s, "To Entity", "To Entity"),
                tuple("PathNullable", b, "Path might contain Nulls", "Path might contain Nulls"),
                tuple("TargetRowDoesAlwaysExists", b, "Target Row Does Always Exists", "Target Row Does Always Exists"),
                tuple("EstimatedNoOfRowsForLink", r, "Estimated No Of Rows For Link", "Estimated No Of Rows For Link"),
                tuple("Path", s, "Path", "Path")
            ],
        Attributes = mapM_redBlack::new(),
        foreach tuple(Name, Type, Description, Label) in AttributeList do
            Attribute = attribute::newPredef(Name, Type, Description, Label),
            Attributes:set(Name, Attribute)
        end foreach,
        addPredefinedEntity("#DefaultPaths", "", "", "Paths", Attributes, "Built-in entity to see default paths from one entity to other entities",
            "", false, false, getShortestPathData).

predicates
    getShortestPathData : predefinedEntityCallBack.
clauses
    getShortestPathData(ODBCConnection, AQLQuery, ParamValueMap) =
            tuple(Result, [attribute::s, attribute::s, attribute::b, attribute::b, attribute::r, attribute::s]) :-
        AQLQuery = aql::aqlQuery(:Filter = Filter | _),
        if Filter = aql::relation(aql::attrRef(["wwDataSources", "name"], _), aql::eq, Argument, _) and
            (Argument = aql::parameter(X) and aql::s(DataSourceName) = ParamValueMap:tryGet(X) or Argument = aql::value(aql::s(DataSourceName)))
        then
            EM = dataSources::getEntityModelByName(ODBCConnection, DataSourceName),
            EM:prepareForGenSQL(),
            tuple(_, _, ShortestPathMap) = EM:getfacts()
        else
            prepareForGenSQL(),
            ShortestPathMap = shortestPathMap
        end if,
        SortedShortestPathMap = list::sortBy({ (tuple(E1, _), tuple(E2, _)) = string::compareIgnoreCase(E1, E2) }, [ E || E in ShortestPathMap ]),
        Result =
            [ json::a(
                    [
                        json::s(FromEntity),
                        json::s(ToEntity),
                        PathNullable,
                        TargetRowDoesAlwaysExists,
                        json::r(EstimatedNoOfRowsForLink),
                        json::s(PathString)
                    ])
            ||
                tuple(FromEntity, ReachableEntitiesMap) in SortedShortestPathMap,
                SortedReachableEntitiesMap =
                    list::sortBy({ (tuple(E1, _), tuple(E2, _)) = string::compareIgnoreCase(E1, E2) }, [ E || E in ReachableEntitiesMap ]),
                tuple(ToEntity, tuple(PathNullableP, TargetRowDoesAlwaysExistsP, EstimatedNoOfRowsForLink, _, Path)) in SortedReachableEntitiesMap,
                EntityRefPath = [FromEntity | [ V || ref(_, V, _, _, _, _) in Path ]],
                PathString = string::concatWithDelimiter(EntityRefPath, "."),
                PathNullable = if PathNullableP = true then json::t else json::f end if,
                TargetRowDoesAlwaysExists = if TargetRowDoesAlwaysExistsP = true then json::t else json::f end if
            ].

%=====================================================================================================
% Adding predefined Entities for Default datasource: #Attributes
%=====================================================================================================
predicates
    addAttributesPredefEntity : ().
clauses
    addAttributesPredefEntity() :-
        AttributeList =
            [
                tuple("Entity", s, "", ""),
                tuple("Attribute Name", s, "", ""),
                tuple("Type", s, "", ""),
                tuple("ReferEntity", s, "", ""),
                tuple("SQLCol", s, "", ""),
                tuple("IsNullable", b, "", ""),
                tuple("Length", i, "", ""),
                tuple("TargetRowDoesAlwaysExists", b, "", ""),
                tuple("EstimatedNoOfRowsForLink", r, "", "")
            ],
        Attributes = mapM_redBlack::new(),
        foreach tuple(Name, Type, Description, Label) in AttributeList do
            Attribute = attribute::newPredef(Name, Type, Description, Label),
            Attributes:set(Name, Attribute)
        end foreach,
        addPredefinedEntity("#Attributes", "", "", "", Attributes, "Built-in entity to inspect calculated properties for attributes", "", false,
            false, getAttributes).

predicates
    getAttributes : predefinedEntityCallBack.
clauses
    getAttributes(ODBCConnection, AQLQuery, ParamValueMap) =
            tuple(Result,
                [attribute::s, attribute::s, attribute::s, attribute::s, attribute::s, attribute::b, attribute::i, attribute::b, attribute::r]) :-
        AQLQuery = aql::aqlQuery(:Filter = Filter | _),
        if Filter = aql::relation(aql::attrRef(["wwDataSources", "name"], _), aql::eq, aql::parameter(X), _) and
            aql::s(DataSourceName) = ParamValueMap:tryGet(X)
        then
            EM = dataSources::getEntityModelByName(ODBCConnection, DataSourceName),
            EM:prepareForGenSQL(),
            tuple(_, EntityMap, _) = EM:getfacts()
        else
            prepareForGenSQL(),
            EntityMap = entityMap
        end if,
        Result =
            [ json::a(
                    [
                        json::s(EntityName),
                        json::s(AttributeName),
                        json::s(Type),
                        json::s(ReferEntity),
                        json::s(SQLCol),
                        IsNullable,
                        json::r(Length),
                        TargetRowDoesAlwaysExists,
                        EstimatedNoOfRowsForLink
                    ])
            ||
                tuple(EntityName, Entity) in EntityMap,
                tuple(AttributeName, Attribute) in Entity:attributes,
                Type = toString(Attribute:type),
                ReferEntity = Attribute:referEntity,
                SQLCol = Attribute:sqlCol,
                IsNullable = if Attribute:isNullable = true then json::t else json::f end if,
                Length = Attribute:length,
                TargetRowDoesAlwaysExists =
                    if ReferEntity = "" then json::n elseif Attribute:targetRowDoesAlwaysExists = true then json::t else json::f end if,
                EstimatedNoOfRowsForLink = if ReferEntity = "" then json::n else json::r(Attribute:estimatedNoOfRowsForLink) end if
            ].

%=====================================================================================================
%=====================================================================================================
% Collect count of records for entities (in background)
%=====================================================================================================
%=====================================================================================================
facts - entityCounting
    entityCountMap : mapM{string EntityName, integer Count} := mapM_redBlack_cas::new().
    cs_entityCounting : criticalSection := criticalSection::new() [immediate].
    countRecordsThreadRunning : boolean := false.

predicates
    countRecordsInEntities : (odbcConnection ODBCConnection).
clauses
% DataSourceConnection WILL be disconnected in the end!
    countRecordsInEntities(ODBCConnection) :-
        cs_entityCounting:enter(),
        IsThreadRunning = countRecordsThreadRunning,
        cs_entityCounting:leave(),
        if false = IsThreadRunning then
            _T = thread::start({  :- countRecords(ODBCConnection) })
        end if.

predicates
    countRecords : (odbcConnection ODBCConnection).
clauses
    countRecords(ODBCConnection) :-
        cs_entityCounting:enter(),
        countRecordsThreadRunning := true,
        cs_entityCounting:leave(),
        ServerType = getServerType(ODBCConnection),
        foreach
            tuple(_EntityName, Entity) in entityMap and Entity:isfunc = false and (Entity:isview = false or Entity:allowToAnalyzeView = true) and
            Entity:isvirtual = false and not(_ = entityCountMap:tryGet(Entity:sqlTable))
        do
            Records = getRecordCount(ODBCConnection, Entity:sQLTable, ServerType),
            entityCountMap:set(Entity:sQLTable, Records)
        end foreach,
        cs_entityCounting:enter(),
        countRecordsThreadRunning := false,
        cs_entityCounting:leave(),
        ODBCConnection:disconnect().

constants
    mssql_getRowCounts = "select count(*) from [%]".
    orasql_getRowCounts = "select count(*) from %".
    % quoted: PostgreSQL folds unquoted names to lower case
    postgresql_getRowCounts = "select CAST(count(*) AS integer) from \"%\"".

class predicates
    getRecordCount : (odbcConnection ODBCConnection, string SQLTable, sqlServerType ServerType) -> integer RecordCount.
clauses
    getRecordCount(ODBCConnection, SQLTable, ServerType) = RecordCount :-
        try
            SQLQuery =
                if ServerType = ms_sql then
                    mssql_getRowCounts
                elseif ServerType = postgreSql then
                    postgresql_getRowCounts
                else
                    orasql_getRowCounts
                end if,
            Stmt = ODBCConnection:execDirect(string::format(SQLQuery, SQLTable)),
            try
                Stmt:bindCol_integer(1),
                RecordCount = if Stmt:fetch() then Stmt:getColumnValue_integer(1) else 0 end if
            catch _ do
                RecordCount = -1
            finally
                Stmt:free()
            end try
        catch _ do
            RecordCount = -1
        end try.
%=====================================================================================================
%=====================================================================================================
% Local Cache handling for DBmetainfo
%=====================================================================================================
%=====================================================================================================

domains
    %Info for deep DB analysis
    targetRowAlwaysExistsMap = mapM{tuple{string SourceTable, string SourceCol, string TargetTable, string TargetCol}, boolean TargetMightBeMissing}.
    estimatedNoOfResultsForLinkMap = mapM{tuple{string TargetTable, string TargetCol}, integer MaxNoOfRows}.
    %
    primaryKeyMap = mapM{string SQLTable, string* ColNames}.
    foreignKeySet = setM{tuple{string FromTable, string FromCol, string ToTable}}.
%    primaryKeyBroken = mapM{tuple{string Table, string Attribute}, boolean Broken}.

domains
    attribTypeCache = mapM{string* LoweredTableObjectName, attributetype}.

facts - analysis_Cache
    %Info for deep DB analysis
    targetRowAlwaysExists_Cache : targetRowAlwaysExistsMap := mapM_redBlack::new().
    estimatedNoOfResultsForLink_Cache : estimatedNoOfResultsForLinkMap := mapM_redBlack::new().
    %
    primaryKeyMap_Cache : primaryKeyMap := mapM_redBlack::new().
    foreignKeyMap_Cache : foreignKeySet := setM_redBlack::new().
%    primaryKeyBroken_Cache : primaryKeyBroken := mapM_redBlack::new().
    %
    sqlObjectInfoMap_Cache : dbMetaInfo::sqlObjectInfoMap := mapM_redBlack::new().
    sqlAttribType_Cache : attribTypeCache := mapM_redBlack::new().

clauses
    clearLocalDBMetainfoCache() :-
        targetRowAlwaysExists_Cache := mapM_redBlack::new(),
        estimatedNoOfResultsForLink_Cache := mapM_redBlack::new(),
        primaryKeyMap_Cache := mapM_redBlack::new(),
%        primaryKeyBroken_Cache := mapM_redBlack::new(),
        foreignKeyMap_Cache := setM_redBlack::new(),
        sqlObjectInfoMap_Cache := mapM_redBlack::new(),
        sqlAttribType_Cache := mapM_redBlack::new().

predicates
    getPrimaryKeys : (odbcConnection, string* SQLTableList) -> primaryKeyMap.
clauses
    getPrimaryKeys(DataSourceConnection, SQLTableList) = primaryKeyMap_Cache :-
        Missing =
            [ SQLTable ||
                SQLTable in SQLTableList,
                not(_ = primaryKeyMap_Cache:tryGet(SQLTable))
            ],
        PrimaryKeys = dbMetaInfo::getPrimaryKeys(DataSourceConnection, Missing),
        if PrimaryKeys:keyList <> [] then
            foreach tuple(SQLTable, Key) in PrimaryKeys do
                if not(_ = primaryKeyMap_Cache:tryget(SQLTable)) then
                    primaryKeyMap_Cache:set(SQLTable, Key)
                end if
            end foreach
        end if.

predicates
    tryGetPrimaryKey : (odbcConnection, string SQLTableList) -> string* Cols determ.
clauses
    tryGetPrimaryKey(DataSourceConnection, SQLTable) = PrimaryKeyMap:tryGet(SQLTable) :-
        PrimaryKeyMap = getPrimaryKeys(DataSourceConnection, [SQLTable]).

predicates
    getForeignKeys : (odbcConnection, string* SQLTableList) -> foreignKeySet.
clauses
    getForeignKeys(DataSourceConnection, SQLTableList) = foreignKeyMap_Cache :-
        Missing =
            list::removeDuplicates(
                [ SQLTable ||
                    SQLTable in SQLTableList,
                    not(tuple(SQLTable, _, _) in foreignKeyMap_Cache)
                ]),
        NormalizedMissing = dbMetaInfo::getNormalizedTableList(DataSourceConnection, Missing),
        ForeignKeys = dbMetaInfo::getForeignKeys(DataSourceConnection, NormalizedMissing),
        foreach tuple(Table, FromCol, ToTable) in ForeignKeys and Table in Missing do
            ForeignKey = tuple(Table, FromCol, ToTable),
            if not(foreignKeyMap_Cache:contains(ForeignKey)) then
                foreignKeyMap_Cache:insert(ForeignKey)
            end if
        end foreach.

predicates
    getSQLObjectInfo : (odbcConnection, string* SQLTableList) -> dbMetaInfo::sqlObjectInfoMap.
clauses
    getSQLObjectInfo(DataSourceConnection, SQLObjectList) = sqlObjectInfoMap_Cache :-
        Missing =
            [ SQLObject ||
                SQLObject in SQLObjectList,
                not(_ = sqlObjectInfoMap_Cache:tryGet(SQLObject))
            ],
        NewMap = dbMetaInfo::getSQLObjectInfo(DataSourceConnection, Missing),
        foreach tuple(Name, Val) in NewMap do
            sqlObjectInfoMap_Cache:set(Name, Val)
        end foreach.

clauses
    getColsInSQLObject(DataSourceConnection, SQLTable) = Columns :-
        SqlObjectInfoMap = getSQLObjectInfo(DataSourceConnection, [SQLTable]),
        Columns = if tuple(_, _, _, Cols) = SqlObjectInfoMap:tryGet(string::toLowerCase(SQLTable)) then Cols else [] end if.

predicates
    isFunction : (odbcConnection, string Object) determ.
clauses
    isFunction(DataSourceConnection, Object) :-
        SqlObjectInfoMap = getSQLObjectInfo(DataSourceConnection, [Object]),
        tuple(Type, _, _, _) = SqlObjectInfoMap:tryGet(string::toLowerCase(Object)),
        Type in [dbMetainfo::function, dbMetainfo::scalar_function].

predicates
    isScalarFunction : (odbcConnection, string Object) determ.
clauses
    isScalarFunction(DataSourceConnection, Object) :-
        SqlObjectInfoMap = getSQLObjectInfo(DataSourceConnection, [Object]),
        tuple(Type, _, _, _) = SqlObjectInfoMap:tryGet(string::toLowerCase(Object)),
        Type = dbMetainfo::scalar_function.

predicates
    getSQLObjectTypeAndCols : (odbcConnection, string Object)
        -> tuple{dbMetaInfo::sqlObjectType, boolean IsSystemVersioned, string TableName, dbMetaInfo::tableCOlsInfo*}.
clauses
    getSQLObjectTypeAndCols(DataSourceConnection, Object) = TypeAndCols :-
        SqlObjectInfoMap = getSQLObjectInfo(DataSourceConnection, [Object]),
        TypeAndCols =
            SqlObjectInfoMap:tryGet(string::toLowerCase(Object)) otherwise serviceException::userError("Unknown table/view/function: ", Object).

constants
    mssql_CheckIfUnique = "SELECT ISNULL(MAX(VV),0) FROM (SELECT count(*) AS VV FROM [%] WHERE [%] IS NOT NULL GROUP BY [%]) tt".
    oracle_CheckIfUnique = "SELECT COALESCE(MAX(VV),0) FROM (SELECT count(*) AS VV FROM % WHERE % IS NOT NULL GROUP BY %) tt".
    postgresql_CheckIfUnique =
        "SELECT CAST(COALESCE(MAX(VV),0) AS integer) FROM (SELECT count(*) AS VV FROM \"%\" WHERE \"%\" IS NOT NULL GROUP BY \"%\") tt".

class predicates
    isUniqueKey : (odbcConnection, string Table, string KeyAttribute) determ.
clauses
    isUniqueKey(DataSourceConnection, Table, KeyAttribute) :-
        try
            SQLServerType = getServerType(DataSourceConnection),
            SQLQuery =
                if SQLServerType = ms_sql then
                    mssql_CheckIfUnique
                elseif SQLServerType = postgresql then
                    postgresql_CheckIfUnique
                else
                    oracle_CheckIfUnique
                end if,
            Query = string::format(SQLQuery, Table, KeyAttribute, KeyAttribute),
            Stmt = DataSourceConnection:execDirect(Query),
            try
                if SQLServerType = ms_sql then
                    % MSSQL: ISNULL/MAX returns a value without explicit bind
                else
                    Stmt:bindCol_integer(1)
                end if,
                if not(Stmt:fetch()) then
                    serviceexception::internalError()
                end if,
                Count = Stmt:getColumnValue_integer(1),
                Unique = if Count > 1 then false else true end if
            catch _ do
                Unique = false
            finally
                Stmt:free()
            end try
        catch _ do
            Unique = false
        end try,
        true = Unique.
%=====================================================================================================
%=====================================================================================================
%     Send Entity Model to Frontend
%=====================================================================================================
%=====================================================================================================

clauses
    getEntityModelForFrontend() = Result :-
        Result = jsonObject::new(),
        EntityJSONList =
            [ json::o(EntityObject) ||
                tuple(EntityName, Entity) in entityMap,
                DefaultAttributeName = Entity:defaultAttributeName,
                EntityObject = jsonObject::new(),
                EntityObject:set_string("name", EntityName),
                EntityObject:set_string("DefaultAttribute", DefaultAttributeName),
                KeyAttributeName = Entity:keyAttributeName,
                EntityObject:set_string("keyAttribute", KeyAttributeName),
                EntityObject:set_boolean("isUnique", Entity:isUniqueKey),
                EntityObject:set_string("label", Entity:label),
                EntityObject:set_boolean("IsFunc", Entity:isFunc),
                EntityObject:set_boolean("IsScalarFunc", Entity:isScalarFunc),
                EntityObject:set_boolean("IsVirtual", Entity:isVirtual),
                EntityObject:set_boolean("IsEditableVirtualEntity", Entity:isEditableVirtualEntity),
                EntityObject:set_boolean("IsView", Entity:isView),
                EntityObject:set_boolean("allowToAnalyzeView", Entity:allowToAnalyzeView),
                if Entity:keyIsAutoGen = true
                    or KeyAttributeName >< "" and KeyAttribute = Entity:tryGetAttribute(KeyAttributeName) and KeyAttribute:type = i
                then
                    EntityObject:set_boolean("keyIsAutoGen", true)
                end if,
                if Entity:isSystemVersioned = true then
                    EntityObject:set_boolean("isSystemVersioned", true),
                    EntityObject:set_string("historyEntity", Entity:historyEntity)
                end if,
                if Entity:isSysUserExists = true then
                    EntityObject:set_boolean("isSysUserExists", true)
                end if,
                if Entity:isSysDeletedExists = true then
                    EntityObject:set_boolean("isSysDeletedExists", true)
                end if,
                if DefaultAttributeName >< "" then
                    DefaultAttribute = Entity:getAttribute(DefaultAttributeName),
                    if s = DefaultAttribute:type then
                        EntityObject:set_boolean("is_enum", true)
                    else
                        EntityObject:set_boolean("is_enum", false)
                    end if
                end if,
                AttributeJSONList =
                    [ json::o(AttribObject) ||
                        tuple(AttributeName, Attribute) in Entity:attributes,
%                        Attribute:isAutoAddedReverseLink = false,
                        AttribObject = jsonObject::new(),
                        AttribObject:set_string("name", AttributeName),
                        AttribObject:set_string("label", Attribute:label),
                        AttribObject:set_boolean("input", Attribute:isInput),
                        AttribObject:set_integer("order", Attribute:order),
                        if Attribute:referEntity >< "" then
                            AttribObject:set_string("refer", Attribute:referEntity)
                        end if,
                        Type = getTypeAsString(Attribute:type),
                        AttribObject:set_string("type", Type),
                        if Attribute:expression <> "" then
                            o(Obj) = json::fromString(Attribute:expression),
                            AttribObject:set_object("Expression", Obj)
                        end if,
                        if Attribute:length >< 0 then
                            AttribObject:set_integer("length", Attribute:length)
                        end if,
                        if Attribute:isNullable >< false then
                            AttribObject:set_boolean("Nullable", true)
                        end if
                    ],
                EntityObject:set_array("attributes", AttributeJSONList)
            ],
        Result:set_array("entities", EntityJSONList).

%=====================================================================================================
%=====================================================================================================
%                                                                       SUPPORT FOR ENTITY MODEL EDITOR
%=====================================================================================================
%=====================================================================================================
%
%=====================================================================================================
% Get the list of Entities for the list in the Entity Model Editor
%=====================================================================================================
constants
    entityType_Table = 0.
    entityType_View = 1.
    entityType_Func = 2.
    entityType_Predef = 3.
    entityType_ScalarFunc = 4.

predicates
    getEntityType : (odbcConnection ODBCConnection, string EntitySQLTable) -> integer EntityType.
clauses
    getEntityType(ODBCConnection, EntitySQLTable) = EntityType :-
        try
            tuple(SQLType, _, _, _) = getSQLObjectTypeAndCols(ODBCConnection, EntitySQLTable),
            if SQLType = dbMetainfo::table then
                EntityType = entityType_Table
            elseif SQLType = dbMetainfo::view then
                EntityType = entityType_view
            elseif SQLType = dbMetainfo::scalar_function then
                EntityType = entityType_ScalarFunc
            else
                EntityType = entityType_Func
            end if
        catch _ do
            EntityType = entityType_Table
        end try.

clauses
    % DataSourceConnection is disconnected inside of countRecordsInEntities
    getEntityList(DataSourceConnection) = EntityList :-
        try
            EntityList =
                [ tuple(EntityName, Entity:description, Entity:label, Entity:sQLTable, NoOfValues, EntityType) ||
                    tuple(EntityName, Entity) in entityMap,
                    EntityType =
                        if '#' = string::frontChar(EntityName) then entityType_Predef else getEntityType(DataSourceConnection, Entity:sQLTable) end if,
                    SQLTable = Entity:sQLTable,
                    if NoOfValues = entityCountMap:tryGet(SQLTable) then
                    else
                        NoOfValues = -1
                    end if
                ]
        catch TraceID do
            exception::continue_user(TraceID, "Could not retrieve ENtityList")
        end try,
        countRecordsInEntities(DataSourceConnection).

%=====================================================================================================
% Get an Entity for editing in the GUI
%=====================================================================================================
clauses
    getEntityForFrontEndEditing(DataSourceConnection, EntityName) = JSONObject :-
        Entity = getEntity(EntityName),
        ServerType = getServerType(DataSourceConnection),
        SQLObjName = Entity:sqlTable,
        if SQLObjName = "" or true = Entity:isVirtual then
            % Predefined Entities
            IsFunction = false,
            IsScalarFunction = false,
            EntityType = entityType_Predef,
            Attributedefs =
                [ attrDefForGUI(AttribName, Attribute:description, Attribute:label, AQLTypeString,
                        suggestionsForGUI(AttribName, AQLTypeString, "", [AQLTypeString]), Attribute:referEntity, [], "", "", "", 0, false, true,
                        PeriodTypeAsString, false, -1)
                ||
                    tuple(AttribName, Attribute) in Entity:attributes,
                    Attribute:isAutoAddedReverseLink = false,
                    AQLTypeString = getTypeAsString(Attribute:type),
                    PeriodTypeAsString = getPeriodTypeAsString(Attribute:periodAttributeType)
                ]
        else
            IsFunction = if isFunction(DataSourceConnection, SQLObjName) then true else false end if,
            IsScalarFunction = if isScalarFunction(DataSourceConnection, SQLObjName) then true else false end if,
            EntityType = getEntityType(DataSourceConnection, SQLObjName),
            SQLCols1 = getColsInSQLObject(DataSourceConnection, SQLObjName),
            SQLColsExpressions =
                [ tuple(AttrNameNorm, "", false, false, 0, IsNullable, -1) ||
                    tuple(AttrName, Attribute) in Entity:attributes,
                    Attribute:expression <> "",
                    IsNullable = if Entity:isFunc = true and Attribute:isInput = false then true else false end if,
                    AttrNameNorm = AttrName
                ],
            SQLCols = list::append(SQLCols1, SQLColsExpressions),
            if SQLCols = [] then
                serviceException::userError("Unknown table/view/function: ", SQLObjName)
            end if,
            ForeignKeyMap = getForeignKeys(DataSourceConnection, [SQLObjName]),
            SQLTableKeyMap = [ tuple(SqlTabLe, FromCol, ToTable) || tuple(SqlTabLe, FromCol, ToTable) in ForeignKeyMap ],
            NormalAttributedefs =
                [ attrDefForGUI(AttribName, ADescription, ALabel, AQLTypeString,
                        suggestionsForGUI(SuggestAttribName, SuggestAQLType, ReferEntityName, SuggestAQLTypeList), ReferEntityName, [], SQLCOlinDB,
                        Expression, SQLType, SQLLength, Nullable, Include, PeriodTypeAsString, IsInput, Order)
                ||
                    tuple(SQLCOlinDB, SQLType, IsIdentity, IsInput, SQLLength, Nullable, Order) in SQLCols,
                    tuple(SuggestAttribName, SuggestAQLType, SuggestReferEntity1) =
                        getSuggestionForAttributeDef(SQLObjName, SQLCOlinDB, SQLType, IsIdentity, ServerType),
                    SuggestAQLTypeList = getTypeSuggestionList(getAQLTypeFromSQL(SQLType, ServerType), ServerType),
                    SuggestReferEntity = if SuggestAQLType in SuggestAQLTypeList then SuggestReferEntity1 else "" end if,
                    if tuple(AttribName, Attribute) in Entity:attributes and Attribute:isAutoAddedReverseLink = false and
                        (string::equalIgnoreCase(Attribute:sqlCol, SQLCOlinDB)
                            or Attribute:expression <> "" and string::equalIgnoreCase(Attribute:name, SQLCOlinDB))
                    then
                        Include =
                            if SQLType <> "" and tuple(SQLCOlinDB, "", _IsIdentity, _IsInput, _SQLLength, _Nullable, _Order) in SQLCols then
                                false
                            else
                                true
                            end if,
                        ReferEntityName = Attribute:referEntity,
                        ADescription = Attribute:description,
                        ALabel = Attribute:label,
                        Expression = Attribute:expression,
                        if "" <> Expression then
                            Attribute:sqlCol := ""
                        end if,
                        AQLTypeString =
                            if Expression <> "" or typeCompatible(Attribute:type, SQLType, ServerType) then
                                getTypeAsString(Attribute:type)
                            else
                                getAQLTypeFromSQL(SQLType, ServerType)
                            end if,
                        PeriodTypeAsString = getPeriodTypeAsString(Attribute:periodAttributeType)
                    else
                        Include = false,
                        AQLTypeString = "",
                        Expression = "",
                        ADescription = "",
                        ALabel = "",
                        PeriodTypeAsString = "",
                        tuple(AttribName, ReferEntityName) =
                            getAttrNameAndReferEntityName(SQLObjName, SQLTableKeyMap, SQLCOlinDB, SuggestAttribName, SuggestReferEntity)
                    end if
                ],
            MultiColJoinAttributedefs =
                [ attrDefForGUI(AttribName, Attribute:description, Attribute:label, "", suggestionsForGUI("", "", "", []), Attribute:referEntity,
                        Attribute:multiColJoin, "", "", "", 0, IsNullable, true, "", false, -1)
                ||
                    tuple(AttribName, Attribute) in Entity:attributes,
                    Attribute:isAutoAddedReverseLink = false,
                    Attribute:multiColJoin >< [],
                    IsNullable = if Entity:isFunc = true and Attribute:isInput = false then true else false end if
                ],
            Attributedefs = list::append(NormalAttributedefs, MultiColJoinAttributedefs)
        end if,
        JSONObject =
            entitydefFromGUIToJSON(
                entityDefForGUI(EntityName, Entity:description, SQLObjName, Entity:defaultAttributeName, Entity:keyAttributeName, Entity:label,
                    Attributedefs, Entity:sortAttributeName, EntityType, IsFunction, IsScalarFunction, Entity:isVirtual,
                    Entity:isEditableVirtualEntity, Entity:allowToAnalyzeView)).

predicates
    getAttrNameAndReferEntityName : (string SQLTable, tuple{string SqlTabLe, string FromCol, string ToTable}*, string SQLColInDB,
        string SuggestAttribName, string SuggestReferEntity) -> tuple{string AttribName, string ReferEntityName}.
clauses
    getAttrNameAndReferEntityName(SQLTable, SQLTableKeyMap, SQLCOlinDB, SuggestAttribName, SuggestReferEntity) = tuple(AttribName, ReferEntityName) :-
        if tuple(SQLTable, SQLCOlinDB, ReferSQLTable) in SQLTableKeyMap then
            if tuple(ReferEntityName, ReferEntity) in entityMap and string::equalIgnoreCase(ReferEntity:sqlTable, ReferSQLTable) then
            else
                ReferEntityName = ReferSQLTable
            end if,
            AttribName =
                if not((tuple(SQLTable, Col1, ReferSQLTable) in SQLTableKeyMap and SQLCOlinDB <> Col1)) and SQLCOlinDB <> "SysUser" then
                    ReferEntityName
                else
                    SQLColinDB
                end if
        else
            AttribName = SuggestAttribName,
            ReferEntityName = SuggestReferEntity
        end if.

%=====================================================================================================
% Get Defaults a new Entity
%=====================================================================================================
clauses
    getDefaultsForNewEntityForEditor(DataSourceConnection, SQLTableOrFunc) = JSONObject :-
        EntityName = SQLTableOrFunc,
        EntityType = getEntityType(DataSourceConnection, SQLTableOrFunc),
        ServerType = getServerType(DataSourceConnection),
        EntityLabel = "",
        IsFunction = if isFunction(DataSourceConnection, SQLTableOrFunc) then true else false end if,
        IsScalarFunction = if isScalarFunction(DataSourceConnection, SQLTableOrFunc) then true else false end if,
        SQLCols = getColsInSQLObject(DataSourceConnection, SQLTableOrFunc),
        if SQLCols = [] then
            serviceException::userError("Unknown table/view/function: ", SQLTableOrFunc)
        end if,
        ForeignKeyMap = getForeignKeys(DataSourceConnection, [SQLTableOrFunc]),
        SQLTableKeyMap = [ tuple(SqlTabLe, FromCol, ToTable) || tuple(SqlTabLe, FromCol, ToTable) in ForeignKeyMap ],
        Attributedefs1 =
            [ attrDefForGUI(AttribName, "", "", AQLTypeString,
                    suggestionsForGUI(SuggestAttribName, SuggestAQLType, ReferEntityName, SuggestAQLTypeList), ReferEntityName, [], SQLCol, "",
                    SQLType, SQLLength, Nullable, Include, PeriodTypeAsString, IsInput, Order)
            ||
                tuple(SQLCol, SQLType, IsIdentity, IsInput, SQLLength, Nullable, Order) in SQLCols,
                Include = if true = IsFunction and IsInput = true then true else false end if,
                AQLTypeString = "",
                PeriodTypeAsString = "",
                tuple(SuggestAttribName, SuggestAQLType, SuggestReferEntity1) =
                    getSuggestionForAttributeDef(SQLTableOrFunc, SQLCol, SQLType, IsIdentity, ServerType),
                SuggestAQLTypeList = getTypeSuggestionList(getAQLTypeFromSQL(SQLType, ServerType), ServerType),
                SuggestReferEntity = if SuggestAQLType in SuggestAQLTypeList then SuggestReferEntity1 else "" end if,
                tuple(AttribName, ReferEntityName) =
                    getAttrNameAndReferEntityName(SQLTableOrFunc, SQLTableKeyMap, SQLCOl, SuggestAttribName, SuggestReferEntity)
            ],
        % Calculate history table and add correspondent relation automatically
        if true = dbMetaInfo::isSystemVersionedTable(DataSourceConnection, SQLTableOrFunc) and
            HistoryTable = dbMetaInfo::tryGetHistoryTable(DataSourceConnection, SQLTableOrFunc) and
            tuple(SQLColIdentity, _, true, _, _, _, _) in SQLCols
        then
            Attributedefs =
                [
                    attrDefForGUI(HistoryTable, "", "", "", suggestionsForGUI("", "", "", []), HistoryTable, [join(SQLColIdentity, SQLColIdentity)], "",
                        "", "", 0, false, true, "", false, -1) |
                    Attributedefs1
                ],
            DefaultAttribute = SQLColIdentity
        else
            Attributedefs = Attributedefs1,
            DefaultAttribute = ""
        end if,
        if false = IsFunction then
            if tuple(SQLIdCollumn, _, true, _, _, _, _) in SQLCols then
            elseif [SQLIdCollumn] = tryGetPrimaryKey(DataSourceConnection, SQLTableOrFunc) and tuple(SQLIdCollumn, _, _, _, _, _, _) in SQLCols then
            else
                SQLIdCollumn = ""
            end if,
            if attrDefForGUI(_, _, _, _, suggestionsForGUI(KeyAttribute, _, _, _), _, _, SQLIdCollumn, _, _, _, _, _, _, _, _) in Attributedefs then
            else
                KeyAttribute = ""
            end if
        else
            KeyAttribute = ""
        end if,
        JSONObject =
            entitydefFromGUIToJSON(
                entityDefForGUI(EntityName, "", SQLTableOrFunc, DefaultAttribute, KeyAttribute, EntityLabel, Attributedefs, "", EntityType,
                    IsFunction, IsScalarFunction, false, true, false)).

predicates
    getSuggestionForAttributeDef : (string SQLTable, string SQLCol, string SQLType, boolean IsIdentityCol, sqlServerType)
        -> tuple{string AttribName, string AQLTypeString, string ReferEntity}.
clauses
    getSuggestionForAttributeDef(SQLTable, SQLCol, SQLType, false, ServerType) = tuple(AttributeName, Type, ReferEntity) :-
        tuple(_, Entity) in entityMap,
        string::equalIgnoreCase(Entity:sqlTable, SQLTable),
        tuple(AttributeName, Attribute) in Entity:attributes,
        string::equalIgnoreCase(SQLCol, Attribute:sqlCol),
        ReferEntity = Attribute:referEntity,
        if ReferEntity >< "" then
            Type = getTypeAsString(Attribute:type)
        else
            Type = getAQLTypeFromSQL(SQLType, ServerType)
        end if,
        !.

    getSuggestionForAttributeDef(_, SQLCol, SQLType, _, ServerType) = tuple(SQLCol, AQLTypeString, "") :-
        AQLTypeString = getAQLTypeFromSQL(SQLType, ServerType).

class predicates
    getTypeSuggestionList : (string AQLType, sqlServerType ServerType) -> string* SuggestionList.
clauses
    getTypeSuggestionList("", _) = [] :-
        !.

    getTypeSuggestionList("i", oracle) = ["i", "r", "b"] :-
        !.

    getTypeSuggestionList("i", _) = ["i", "b"] :-
        !.

    getTypeSuggestionList("r", _) = ["r", "b"] :-
        !.

    getTypeSuggestionList("b", _) = ["i", "b"] :-
        !.

    getTypeSuggestionList(Typ, _) = [Typ] :-
        !.

clauses
    getAttrTypeFromSQL(SQLType, ServerType, BigintAsInt) = getAQLTypeFromString(getAQLTypeFromSQL(SQLType, ServerType, BigIntAsInt)).

class predicates
    getAQLTypeFromOraSQL : (string SQLType, boolean BigIntAsInt) -> string AQLType.
    getAQLTypeFromMSSQL : (string SQLType, boolean BigIntAsInt) -> string AQLType.
    getAQLTypeFromPostgreSQL : (string SQLType, boolean BigIntAsInt) -> string AQLType.

clauses
    getAQLTypeFromSQL(SQLType, ServerType, BigintAsInt) = AQLType :-
        if ServerType = ms_sql then
            AQLType = getAQLTypeFromMSSQL(SQLType, BigintAsInt)
        elseif ServerType = postgreSql then
            % dbMetaInfo reports PostgreSQL columns with MS-SQL type names (int, bit, nvarchar, float, datetime2, ...),
            % the native PostgreSQL names are the fallback
            MSSQLNameType = getAQLTypeFromMSSQL(string::toLowerCase(SQLType), BigintAsInt),
            AQLType =
                if MSSQLNameType <> "" then MSSQLNameType else getAQLTypeFromPostgreSQL(string::toLowerCase(SQLType), BigintAsInt) end if
        else
            AQLType = getAQLTypeFromOraSQL(string::toLowerCase(SQLType), BigintAsInt)
        end if.
/**************************************************
    MS-SQL type mapping
**************************************************/

clauses
    getAQLTypeFromMSSQL("bigint", BigIntAsInt) = if BigIntAsInt = true then "i" else "bigint" end if :-
        !.

    getAQLTypeFromMSSQL("int", _) = "i" :-
        !.

    getAQLTypeFromMSSQL("smallint", _) = "i" :-
        !.

    getAQLTypeFromMSSQL("tinyint", _) = "i" :-
        !.

    getAQLTypeFromMSSQL("bit", _) = "b" :-
        !.

    getAQLTypeFromMSSQL("numeric", _) = "r" :-
        !.

    getAQLTypeFromMSSQL("float", _) = "r" :-
        !.

    getAQLTypeFromMSSQL("real", _) = "r" :-
        !.

    getAQLTypeFromMSSQL("decimal", _) = "r" :-
        !.

    getAQLTypeFromMSSQL("money", _) = "r" :-
        !.

    getAQLTypeFromMSSQL("smallmoney", _) = "r" :-
        !.

    getAQLTypeFromMSSQL("datetime", _) = "datetime" :-
        !.

    getAQLTypeFromMSSQL("datetime2", _) = "datetime" :-
        !.

    getAQLTypeFromMSSQL("datetimeoffset", _) = "datetime" :-
        !.

    getAQLTypeFromMSSQL("smalldatetime", _) = "datetime" :-
        !.

    getAQLTypeFromMSSQL("date", _) = "date" :-
        !.

    getAQLTypeFromMSSQL("time", _) = "time" :-
        !.

    getAQLTypeFromMSSQL("text", _) = "s" :-
        !.

    getAQLTypeFromMSSQL("varchar", _) = "s" :-
        !.

    getAQLTypeFromMSSQL("nchar", _) = "s" :-
        !.

    getAQLTypeFromMSSQL("char", _) = "s" :-
        !.

    getAQLTypeFromMSSQL("ntext", _) = "s" :-
        !.

    getAQLTypeFromMSSQL("nvarchar", _) = "s" :-
        !.

    getAQLTypeFromMSSQL("uniqueidentifier", _) = "s" :-
        !.

    getAQLTypeFromMSSQL(_, _) = "" :-
        !.

/**************************************************
    Oracle type mapping
**************************************************/
clauses
    getAQLTypeFromOraSQL("number", _) = "i" :-
        !.

    getAQLTypeFromOraSQL("bit", _) = "b" :-
        !.

    getAQLTypeFromOraSQL(Type, BigIntAsInt) = if BigIntAsInt = true then "i" else "bigint" end if :-
        string::hasPrefix(Type, "number(", _),
        string::hasSuffix(Type, "0)"),
        !.

    getAQLTypeFromOraSQL(Type, _) = "r" :-
        string::hasPrefix(Type, "number(", _),
        string::hasSuffix(Type, ")"),
        !.

    getAQLTypeFromOraSQL("timestamp(6)", _) = "datetime" :-
        !.

    getAQLTypeFromOraSQL("timestamp", _) = "datetime" :-
        !.

    getAQLTypeFromOraSQL("float", _) = "r" :-
        !.

    getAQLTypeFromOraSQL("real", _) = "r" :-
        !.

    getAQLTypeFromOraSQL("char", _) = "s" :-
        !.

    getAQLTypeFromOraSQL("varchar2", _) = "s" :-
        !.

    getAQLTypeFromOraSQL("nvarchar2", _) = "s" :-
        !.

    getAQLTypeFromOraSQL("clob", _) = "s" :-
        !.

    getAQLTypeFromOraSQL("datetime", _) = "datetime" :-
        !.

    getAQLTypeFromOraSQL("date", _) = "datetime" :-
        !.

    getAQLTypeFromOraSQL(_, _) = "" :-
        !.

/**************************************************
    PostgreSQL type mapping
**************************************************/
clauses
    getAQLTypeFromPostgreSQL("int2", _) = "i" :-
        !.
    getAQLTypeFromPostgreSQL("smallint", _) = "i" :-
        !.
    getAQLTypeFromPostgreSQL("int4", _) = "i" :-
        !.
    getAQLTypeFromPostgreSQL("integer", _) = "i" :-
        !.
    getAQLTypeFromPostgreSQL("int", _) = "i" :-
        !.
    getAQLTypeFromPostgreSQL("serial", _) = "i" :-
        !.
    getAQLTypeFromPostgreSQL("serial2", _) = "i" :-
        !.
    getAQLTypeFromPostgreSQL("serial4", _) = "i" :-
        !.

    getAQLTypeFromPostgreSQL("int8", BigIntAsInt) = if BigIntAsInt = true then "i" else "bigint" end if :-
        !.
    getAQLTypeFromPostgreSQL("bigint", BigIntAsInt) = if BigIntAsInt = true then "i" else "bigint" end if :-
        !.
    getAQLTypeFromPostgreSQL("bigserial", BigIntAsInt) = if BigIntAsInt = true then "i" else "bigint" end if :-
        !.

    getAQLTypeFromPostgreSQL("bool", _) = "b" :-
        !.
    getAQLTypeFromPostgreSQL("boolean", _) = "b" :-
        !.

    getAQLTypeFromPostgreSQL("numeric", _) = "r" :-
        !.
    getAQLTypeFromPostgreSQL("decimal", _) = "r" :-
        !.
    getAQLTypeFromPostgreSQL("real", _) = "r" :-
        !.
    getAQLTypeFromPostgreSQL("float4", _) = "r" :-
        !.
    getAQLTypeFromPostgreSQL("float8", _) = "r" :-
        !.
    getAQLTypeFromPostgreSQL("double precision", _) = "r" :-
        !.
    getAQLTypeFromPostgreSQL("money", _) = "r" :-
        !.

    getAQLTypeFromPostgreSQL("timestamp", _) = "datetime" :-
        !.
    getAQLTypeFromPostgreSQL("timestamptz", _) = "datetime" :-
        !.
    getAQLTypeFromPostgreSQL("timestamp without time zone", _) = "datetime" :-
        !.
    getAQLTypeFromPostgreSQL("timestamp with time zone", _) = "datetime" :-
        !.

    getAQLTypeFromPostgreSQL("date", _) = "date" :-
        !.
    getAQLTypeFromPostgreSQL("time", _) = "time" :-
        !.
    getAQLTypeFromPostgreSQL("timetz", _) = "time" :-
        !.
    getAQLTypeFromPostgreSQL("time without time zone", _) = "time" :-
        !.
    getAQLTypeFromPostgreSQL("time with time zone", _) = "time" :-
        !.

    getAQLTypeFromPostgreSQL("text", _) = "s" :-
        !.
    getAQLTypeFromPostgreSQL("varchar", _) = "s" :-
        !.
    getAQLTypeFromPostgreSQL("nvarchar", _) = "s" :-
        !.
    getAQLTypeFromPostgreSQL("character varying", _) = "s" :-
        !.
    getAQLTypeFromPostgreSQL("char", _) = "s" :-
        !.
    getAQLTypeFromPostgreSQL("bpchar", _) = "s" :-
        !.
    getAQLTypeFromPostgreSQL("character", _) = "s" :-
        !.
    getAQLTypeFromPostgreSQL("name", _) = "s" :-
        !.
    getAQLTypeFromPostgreSQL("uuid", _) = "s" :-
        !.
    getAQLTypeFromPostgreSQL("citext", _) = "s" :-
        !.
    getAQLTypeFromPostgreSQL("json", _) = "s" :-
        !.
    getAQLTypeFromPostgreSQL("jsonb", _) = "s" :-
        !.

    getAQLTypeFromPostgreSQL(_, _) = "" :-
        !.
%=====================================================================================================
% Create a List of Entities from a List of SQL Tables
%=====================================================================================================

clauses
    addMultiTables(ODBCConnection, DataSourceId, DataSourceConnection, SQLTableListFromFrontEnd, User) = ValidationResults :-
        AllSQLTables = dbMetaInfo::getSQLObjectList(DataSourceConnection),
        ServerType = getServerType(DataSourceConnection),
        SQLTableList =
            [ tuple(SQLTable, ObjType) ||
                UpperCaseName in SQLTableListFromFrontEnd,
                if tuple(SQLTable, ObjType) in AllSQLTables and string::compareIgnoreCase(SQLTable, UpperCaseName) = equal then
                    succeed
                else
                    serviceException::userError("The SQL table does not exist in server: ", UpperCaseName)
                end if
            ],
        ExistAlready =
            [ SQLTable ||
                tuple(SQLTable, _) in SQLTableList,
                tuple(_, Entity) in entityMap,
                SQLTable = Entity:sqlTable
            ],
        if ExistAlready >< [] then
            serviceException::userError("The tables already have entityMap defined: ", ExistAlready)
        else
            SQLTList = [ SQLTable || tuple(SQLTable, _) in SQLTableList ],
            ForeignKeyMap = getForeignKeys(DataSourceConnection, SQLTList),
            foreach tuple(SQLTable, ObjType) in SQLTableList do
                SQLTableKeyMap = [ tuple(SqlTabLe, FromCol, ToTable) || tuple(SqlTabLe, FromCol, ToTable) in ForeignKeyMap ],
                EntityName = SQLTable,
                IsFunction = if ObjType in [dbMetainfo::function, dbMetainfo::scalar_function] then true else false end if,
                IsScalarFunction = if ObjType = dbMetainfo::scalar_function then true else false end if,
                SQLCols = getColsInSQLObject(DataSourceConnection, SQLTable),
                if tuple(SQLIdCollumn, _, true, _, _, _, _) in SQLCols then
                elseif [SQLIdCollumn] = tryGetPrimaryKey(DataSourceConnection, SQLTable) and tuple(SQLIdCollumn, _, _, _, _, _, _) in SQLCols then
                else
                    SQLIdCollumn = ""
                end if,
                DefaultAttributeVar = varM_optional::new(),
                NoOfDateTimeAttribs =
                    list::length(
                        [ SQLType ||
                            tuple(_, SQLType, _, _, _, _, _) in SQLCols,
                            SQLTypeStr = getAQLTypeFromSQL(SQLType, ServerType),
                            SQLTypeStr in ["datetime", "date", "time"]
                        ]),
                Attributes = mapM_redBlack::new(),
                foreach tuple(SQLCol, SQLType, _, IsInput, _, _, Order) in SQLCols do
                    IsIdentity = if SQLCol <> SQLIdCollumn then false else true end if,
                    tuple(SuggestAttribName, AQLTypeString, SuggestReferEntity1) =
                        getSuggestionForAttributeDef(SQLTable, SQLCol, SQLType, IsIdentity, ServerType),
                    if AQLTypeString >< "" then
                        AttribType = getAQLTypeFromString(AQLTypeString),
                        SuggestAQLTypeList = getTypeSuggestionList(getAQLTypeFromSQL(SQLType, ServerType), ServerType),
                        SuggestReferEntity = if AQLTypeString in SuggestAQLTypeList then SuggestReferEntity1 else "" end if,
                        tuple(AttribName, ReferEntityName) =
                            getAttrNameAndReferEntityName(SQLTable, SQLTableKeyMap, SQLCol, SuggestAttribName, SuggestReferEntity),
                        AttribNameLowered = string::toLowerCase(AttribName),
                        if NoOfDateTimeAttribs = 1 and AttribType in [datetime, date] then
                            PeriodType = event
                        elseif NoOfDateTimeAttribs > 1 and AttribType in [datetime, date] and
                            (string::hasSuffix(AttribNameLowered, "start", _) or string::hasSuffix(AttribNameLowered, "from", _))
                        then
                            PeriodType = from_
                        elseif NoOfDateTimeAttribs > 1 and AttribType in [datetime, date] and
                            (string::hasSuffix(AttribNameLowered, "end", _) or string::hasSuffix(AttribNameLowered, "to", _))
                        then
                            PeriodType = to
                        else
                            % none for AttribType = time
                            PeriodType = attribute::none
                        end if,
                        MultiColJoinList = [],
                        ADescription = "",
                        ALabel = "",
                        if AttribType = s then
                            if string::compareIgnoreCase(AttribNameLowered, SQLTable) = equal
                                or AttribNameLowered = "name"
                                or AttribNameLowered = "label"
                            then
                                DefaultAttributeVar:set(some(AttribName))
                            end if
                        end if,
                        AttribNameNorm = string::replaceAll(AttribName, ".", "_"),
                        Attribute =
                            attribute::new(AttribNameNorm, AttribType, SQLCol, "", ReferEntityName, MultiColJoinList, ADescription, ALabel,
                                PeriodType, false, 0, IsInput, Order, false, false, false, false, -1, false),
                        Attributes:set(AttribNameNorm, Attribute)
                    end if
                end foreach,
                % Add relation attribute to the history table for system-versioned tables
                if true = dbMetaInfo::isSystemVersionedTable(DataSourceConnection, SQLTable) and
                    HT = dbMetaInfo::tryGetHistoryTable(DataSourceConnection, SQLTable) and tuple(SQLColIdentity, _, true, _, _, _, _) in SQLCols
                then
                    HistoryTable = HT,
                    Attribute =
                        attribute::new(HistoryTable, s, HistoryTable, "", HistoryTable, [join(SQLColIdentity, SQLColIdentity)], "", "",
                            attribute::none, false, 0, false, -1, false, false, false, false, -1, false),
                    Attributes:set(HistoryTable, Attribute)
                else
                    HistoryTable = ""
                end if,
                EDescription = "",
                SortAttribute = "",
                if tuple(KeyAttributeName, KeyAttribute) in Attributes and KeyAttribute:sqlCol = SQLIdCollumn then
                else
                    KeyAttributeName = ""
                end if,
                if some(DefaultAttributeName) = DefaultAttributeVar:tryGet() then
                else
                    DefaultAttributeName = KeyAttributeName
                end if,
                EntityNameNorm = string::replaceAll(EntityName, ".", "_"),
                Entity =
                    entity::new(EntityNameNorm, SQLTable, KeyAttributeName, true, DefaultAttributeName, "", Attributes, EDescription, SortAttribute,
                        dummyCallback, false, IsFunction, IsScalarFunction, false, false, false, false, false, false, false, false, HistoryTable),
                entityMap:set(EntityNameNorm, Entity),
                entityNamesMap:set(string::toLowerCase(EntityNameNorm), EntityNameNorm)
            end foreach,
            EntityModel = getEntityModel(ODBCConnection, DataSourceId),
            ValidationResults = EntityModel:validate(ODBCConnection),
            saveEntityModel(ODBCConnection, User)
        end if.

%=====================================================================================================
% Create a New Entitydefinition
%=====================================================================================================
clauses
    createNewEntity(ODBCConnection, DataSourceId, JSONObject, User) = ValidationResult :-
        createNewEntityLocal(jsonToEntitydefForGUI(JSONObject)),
        EntityModel = getEntityModel(ODBCConnection, DataSourceId),
        ValidationResult = EntityModel:validate(ODBCConnection),
        saveEntityModel(ODBCConnection, User).

%=====================================================================================================
% createNewEntityLocal
%=====================================================================================================
predicates
    createNewEntityLocal : (entityDefFromGUI EntityDef).
clauses
    createNewEntityLocal(EntityDef) :-
        entityDefFromGUI(EntityName, _Description, SQLTable, DefaultAttributeName, KeyAttributeName, EntityLabel, IsFunc, IsScalarFunc, IsVirtual,
                IsEditableVirtualEntity, Attributedefs, EDescription, SortAttribute, AllowToAnalyzeView)
            = EntityDef,
        foreach tuple(ExistingEntityName, Entity) in entityMap do
            if EntityName = ExistingEntityName then
                serviceException::userError("Entity does already Exist")
            elseif SQLTable = Entity:sqlTable then
                serviceException::userErrorf("Entity: '%' does already exist for SQLtable: '%'", ExistingEntityName, SQLTable)
            end if
        end foreach,
        Attributes = mapM_redBlack::new(),
        foreach
            attrDefFromGUI(AttribName, AQLTypeAsString, ReferEntity, MultiColJoinList, SQLCol, Expression, ADescription, ALabel, PeriodTypeAsString,
                    IsInput, IsNullable, Order) in
                Attributedefs
        do
            if MultiColJoinList >< [] then
                AttribType =
                    if ReferEntityObj = tryGetEntity(ReferEntity) and
                        ReferKeyAttribute = ReferEntityObj:tryGetAttribute(ReferEntityObj:keyAttributeName)
                    then
                        ReferKeyAttribute:type
                    else
                        i
                    end if
            else
                AttribType = getAQLTypeFromString(AQLTypeAsString)
            end if,
            PeriodType = getPeriodTypeFromString(PeriodTypeAsString),
            Attribute =
                attribute::new(AttribName, AttribType, SQLCol, Expression, ReferEntity, MultiColJoinList, ADescription, ALabel, PeriodType,
                    IsNullable, 0, IsInput, Order, false, false, false, false, -1, false),
            Attributes:set(AttribName, Attribute)
        end foreach,
        Entity =
            entity::new(EntityName, SQLTable, KeyAttributeName, true, DefaultAttributeName, EntityLabel, Attributes, EDescription, SortAttribute,
                dummyCallback, false, IsFunc, IsScalarFunc, false, IsVirtual, AllowToAnalyzeView, false, false, false, false, IsEditableVirtualEntity),
        entityMap:set(EntityName, Entity),
        entityNamesMap:set(string::toLowerCase(EntityName), EntityName).

%=====================================================================================================
% Update Entity Definition; EntityName and AttributeNames can be changed in GUI - NOT the refered SQLTable, this is the Key
%=====================================================================================================
clauses
    updateEntity(ODBCConnection, DataSourceId, JSONObject, User) = ValidationResults :-
        sqlAttribType_Cache:clear(),
        EntityDef = jsonToEntitydefForGUI(JSONObject),
        OldEntityModelAsJSON = This:getEntityModelAsJSON(),
        OldEntityModel = newByJSON(DataSourceId, OldEntityModelAsJSON),
        entityDefFromGUI(NewEntityName, _, SQLTable, _, _, _, _, _, _, _, Attributedefs, _, _, _) = EntityDef,
        if SQLTable = "" then
            serviceException::userError("Cannot update built-in Entities")
        end if,
        if tuple(OldEntityName, OldEntity) in entityMap and string::toLowerCase(OldEntity:sqlTable) = string::toLowerCase(SQLTable) then
            AttributeRenameList =
                [ tuple(OldAttributeName, NewAttributeName) ||
                    tuple(OldAttributeName, OldAttribute) in OldEntity:attributes,
                    attrDefFromGUI(NewAttributeName, _, OldAttribute:referEntity, _, OldAttribute:sqlCol, OldAttribute:expression, _, _, _, _, _, _) in
                        Attributedefs,
                    OldAttributeName >< NewAttributeName
                ],
            entityMap:removeKey(OldEntityName),
            entityNamesMap:removeKey(string::toLowerCase(OldEntityName)),
            createNewEntityLocal(EntityDef),
            if OldEntityName >< NewEntityName then
                renameEntityRefsInEntityModel(OldEntityName, NewEntityName)
            end if,
            EntityModel = getEntityModel(ODBCConnection, DataSourceId),
            ValidationResults = EntityModel:validate(ODBCConnection),
            if OldEntityName >< NewEntityName or AttributeRenameList >< [] then
                dataSources::notifyAQLRename(ODBCConnection, User, tuple(OldEntityModel, This), datasourceID, OldEntityName, NewEntityName,
                    AttributeRenameList),
                % rename in entity expressions
                foreach tuple(_, Entity) in entityMap do
                    foreach tuple(_, Attribute) in Entity:attributes do
                        if "" <> Attribute:expression then
                            Object = jsonObject::fromString(Attribute:expression),
                            jsonWithAQL::renameAttrInSyntaxTree(Object, This, OldEntityName, NewEntityName, AttributeRenameList, succeed),
                            NewExpr = Object:asString(),
                            Attribute:expression := NewExpr
                        end if
                    end foreach
                end foreach,
                % rename in wrong and correct paths
                renameEntitiesAndAttrsInWrongAndCorrectPaths(OldEntityModel, OldEntityName, NewEntityName, AttributeRenameList)
            end if,
            if OldEntityName >< NewEntityName then
                EntityModel:clearAnalysisInformation()
            end if,
            saveEntityModel(ODBCConnection, User),
            % Update history table entity if system-versioned entity is being updated
            if OldEntity:isSystemVersioned = true and HistoryTable = dbMetaInfo::tryGetHistoryTable(ODBCConnection, OldEntity:sqlTable) then
                JSONObject:set_string("Name", HistoryTable),
                JSONObject:set_string("SQLTable", HistoryTable),
                OldAttributes = JSONObject:get_array("Attributes"),
                NewAttributes =
                    [ o(Attr) ||
                        o(Attr) in OldAttributes,
                        AttrName = Attr:get_string("AtribName"),
                        AttrName <> HistoryTable
                    ],
                JSONObject:set_array("Attributes", NewAttributes),
                _ = updateEntity(ODBCConnection, DataSourceId, JSONObject, User)
            end if
        else
            serviceException::userErrorf("SQL table: '%' not found??", SQLTable)
        end if.

predicates
    renameEntityRefsInEntityModel : (string OldEntityName, string NewEntityName).
clauses
    renameEntityRefsInEntityModel(OldEntityName, NewEntityName) :-
        foreach tuple(_, Entity) in entityMap do
            foreach tuple(_, Attribute) in Entity:attributes do
                if Attribute:referEntity = OldEntityName then
                    Attribute:referEntity := NewEntityName
                end if
            end foreach
        end foreach.

%=====================================================================================================
% Rename entities/attributes in Wrong/Correct Paths
%=====================================================================================================
predicates
    renameEntitiesAndAttrsInWrongAndCorrectPaths : (entityModel EM, string OldEntityName, string NewEntityName, entityModel::attributeRenameList).
clauses
    renameEntitiesAndAttrsInWrongAndCorrectPaths(EM, OldEntityName, NewEntityName, AttributeRenameList) :-
        foreach notAllowedPaths(WrongPathOld) do
            WrongPathNew = getPaths(WrongPathOld, EM, OldEntityName, NewEntityName, AttributeRenameList),
            if WrongPathOld <> WrongPathNew then
                retractAll(notAllowedPaths(WrongPathOld)),
                assert(notAllowedPaths(WrongPathNew))
            end if
        end foreach,
        foreach correctPaths(CorrectPathOld) do
            CorrectPathNew = getPaths(CorrectPathOld, EM, OldEntityName, NewEntityName, AttributeRenameList),
            if CorrectPathOld <> CorrectPathNew then
                retractAll(correctPaths(CorrectPathOld)),
                assert(correctPaths(CorrectPathNew))
            end if
        end foreach.

class predicates
    getPaths : (string* PathOld, entityModel EM, string OldEntityName, string NewEntityName, entityModel::attributeRenameList) -> string* Paths.
clauses
    getPaths(PathOld, EM, OldEntityName, NewEntityName, AttributeRenameList) =
        [ RenamedEntityOrAttr ||
            First = varM_boolean::new(true),
            EntityOrAttr in PathOld,
            string::frontChar(EntityOrAttr, FrontChar, Rest),
            EntityOrAttrNorm = if FrontChar = '^' then Rest else EntityOrAttr end if,
            X =
                if (First:value = true or FrontChar = '^') and _ = EM:tryGetEntity(EntityOrAttrNorm) then
                    if EntityOrAttrNorm = OldEntityName then
                        NewEntityName
                    else
                        EntityOrAttrNorm
                    end if
                elseif tuple(EntityOrAttrNorm, NewAttrName) in AttributeRenameList and PathOld = [OldEntityName | _] then
                    NewAttrName
                elseif tuple(EntityOrAttrNorm, NewAttrName) in AttributeRenameList and PathOld = [E, A | _] and
                    RefEntity = EM:tryGetEntityFromReference([E, A]) and RefEntity:name = OldEntityName
                then
                    NewAttrName
                else
                    EntityOrAttrNorm
                end if,
            First:value := false,
            RenamedEntityOrAttr = if '^' = FrontChar then string::concat("^", X) else X end if
        ].

%=====================================================================================================
% Conversions of Entitydef to and From JSON for use with Entity Model Editor
%=====================================================================================================
class predicates
    jsonToEntitydefForGUI : (jsonObject) -> entityDefFromGUI EntityDef.
clauses
    jsonToEntitydefForGUI(JSONObject) =
            entityDefFromGUI(EntityName, Description, SQLTable, DefaultAttribute, KeyAttribute, EntityLabel, IsFunc, IsScalarFunc, IsVirtual,
                IsEditableVirtualEntity, Attributedefs, EDescription, SortAttribute, AllowToAnalyzeView) :-
        EntityName = JSONObject:get_string("Name"),
        Description = JSONObject:get_string("Description"),
        SQLTable = JSONObject:get_string("SQLTable"),
        DefaultAttribute = JSONObject:get_string("DefaultAttribute"),
        KeyAttribute = JSONObject:get_string_default("SQLIdCol", ""),
        EntityLabel = JSONObject:get_string_default("Label", ""),
        IsFunc = JSONObject:get_boolean_default("IsFunc", false),
        IsScalarFunc = JSONObject:get_boolean_default("IsScalarFunc", false),
        IsVirtual = JSONObject:get_boolean_default("IsVirtual", false),
        IsEditableVirtualEntity = JSONObject:get_boolean_default("IsEditableVirtualEntity", false),
        AllowToAnalyzeView = JSONObject:get_boolean_default("allowToAnalyzeView", false),
        SortAttribute = JSONObject:get_string_default("SQLColForSortOnValues", ""),
        EDescription = JSONObject:get_string("Description"),
        AttributesJSONArray = JSONObject:get_array("Attributes"),
        Attributedefs =
            [ attrDefFromGUI(AttribName, AQLType, ReferEntity, MultiColLink, SQLCol, Expression, ADescription, ALabel, PeriodType, IsInput,
                    IsNullable, AOrder)
            ||
                o(AttribJO) in AttributesJSONArray,
                if AttribJO:get_boolean("Include") = true then
                    %Spelling MISTAKE AtribName !!!
                    AttribName = AttribJO:get_string("AtribName"),
                    AQLType = AttribJO:get_string_default("AQLType", ""),
                    SQLCol = AttribJO:get_string_default("SQLCol", ""),
                    Expression = if EO = AttribJO:tryGet_object("Expression") then EO:asString() else "" end if,
                    ReferEntity = AttribJO:get_string("ReferEntity"),
                    MultiColLinkJSON = AttribJO:get("MultiColLink"),
                    ADescription = AttribJO:get_string("Description"),
                    ALabel = AttribJO:get_string_default("Label", ""),
                    IsInput = AttribJO:get_boolean_default("input", false),
                    IsNullable = AttribJO:get_boolean_default("isNullable", true),
                    AOrder = AttribJO:get_integer_default("order", -1),
                    PeriodType = AttribJO:get_string_default("PeriodType", ""),
                    if MultiColLinkJSON = a(MultiColLinkJSONList) then
                        MultiColLink =
                            [ attribute::join(SourceSQLCol, DestSQLCol) ||
                                o(MultiColLinkJO) in MultiColLinkJSONList,
                                SourceSQLCol = MultiColLinkJO:get_string("SourceSQLCol"),
                                DestSQLCol = MultiColLinkJO:get_string("DestSQLCol")
                            ]
                    else
                        MultiColLink = []
                    end if
                else
                    fail
                end if
            ].

class predicates
    entitydefFromGUIToJSON : (entityDefForGUI EntityDef) -> jsonObject.
clauses
    entitydefFromGUIToJSON(entityDefForGUI(EntityName, Description, SQLTable, DefaultAttribute, KeyAttribute, EntityLabel, Attributedefs,
                SortAttribute, EntityType, IsFunction, IsScalarFunction, IsVirtual, IsEditableVirtualEntity, AllowToAnalyzeView)) = JSONObject :-
        Attributes =
            [ o(JO) ||
                attrDefForGUI(AttribName, ADescription, ALabel, AQLType,
                        suggestionsForGUI(SuggestAttribName, SuggestAQLType, SuggestReferEntity, SuggestAQLTypeList), ReferEntity, MultiColLink,
                        SQLCol, Expression, SQLType, SQLLength, Nullable, Include, PeriodType, IsInput, Order) in
                    Attributedefs,
                JO = jsonObject::new(),
                JO:set_string("AtribName", AttribName),
                %Spelling MISTAKE!!!!
                JO:set_string("Description", ADescription),
                JO:set_string("Label", ALabel),
                JO:set_boolean("input", IsInput),
                JO:set_integer("order", Order),
                JO:set_string("AQLType", AQLType),
                JO:set_string("PeriodType", PeriodType),
                JOSuggestions = jsonObject::new(),
                JOSuggestions:set_string("SuggestAttribName", SuggestAttribName),
                JOSuggestions:set_string("SuggestAQLType", SuggestAQLType),
                JOSuggestions:set_string("SuggestReferEntity", SuggestReferEntity),
                JOSuggestions:set_array("AQLTypeList", [ json::s(AT) || AT in SuggestAQLTypeList ]),
                JO:set_object("Suggestions", JOSuggestions),
                JO:set_string("ReferEntity", ReferEntity),
                if MultiColLink = [] then
                    JO:setNull("MultiColLink")
                else
                    MultiColLinkAsJSON =
                        [ o(JOMultiColLink) ||
                            attribute::join(SourceSQLCol, DestSQLCol) in MultiColLink,
                            JOMultiColLink = jsonObject::new(),
                            JOMultiColLink:set_string("SourceSQLCol", SourceSQLCol),
                            JOMultiColLink:set_string("DestSQLCol", DestSQLCol)
                        ],
                    JO:set_array("MultiColLink", MultiColLinkAsJSON)
                end if,
                JO:set_string("SQLCol", SQLCol),
                if Expression <> "" then
                    JO:set_object("Expression", jsonObject::fromString(Expression)),
                    JO:set_string("SQLCol", "")
                end if,
                JO:set_string("SQLType", SQLType),
                JO:set_boolean("Nullable", Nullable),
                JO:set_integer("SQLLength", SQLLength),
                JO:set_boolean("Include", Include)
            ],
        JSONObject = jsonObject::new(),
        JSONObject:set_string("Name", EntityName),
        JSONObject:set_string("Description", Description),
        JSONObject:set_string("SQLTable", SQLTable),
        JSONObject:set_string("DefaultAttribute", DefaultAttribute),
        JSONObject:set_string("SQLIdCol", KeyAttribute),
        JSONObject:set_string("Label", EntityLabel),
        JSONObject:set_integer("EntityType", EntityType),
        JSONObject:set_boolean("IsFunc", IsFunction),
        JSONObject:set_boolean("IsScalarFunc", IsScalarFunction),
        JSONObject:set_boolean("IsVirtual", IsVirtual),
        JSONObject:set_boolean("IsEditableVirtualEntity", IsEditableVirtualEntity),
        JSONObject:set_string("SQLColForSortOnValues", SortAttribute),
        JSONObject:set_boolean("allowToAnalyzeView", AllowToAnalyzeView),
        JSONObject:set_array("Attributes", Attributes).

%=====================================================================================================
% Delete Entity
%=====================================================================================================
clauses
    deleteEntity(ODBCConnection, EntityName, User) = ValidationResults :-
        % Delete history table entity if applicable
        if Entity = tryGetEntity(EntityName) and Entity:isSystemVersioned = true and
            EntityHistoryTable = dbMetaInfo::tryGetHistoryTable(ODBCConnection, Entity:sqlTable)
        then
            _ = deleteEntity(ODBCConnection, EntityHistoryTable, User)
        end if,
        ValidationResults = deleteMultipleEntities(ODBCConnection, [EntityName], User).

%=====================================================================================================
% Delete deleteMultipleEntities
%=====================================================================================================
clauses
    deleteMultipleEntities(ODBCConnection, EntityList, User) = ValidationResults :-
        foreach EntityName in EntityList do
            entityMap:removeKey(EntityName),
            entityNamesMap:removeKey(string::toLowerCase(EntityName)),
            dataSources::notifyEntityDelete(ODBCConnection, datasourceID, EntityName)
        end foreach,
        foreach tuple(_, Entity) in entityMap do
            foreach
                Attributes = Entity:attributes and tuple(AttributeName, Attribute) in Attributes and Attribute:isAutoAddedReverseLink = true and
                Attribute:referEntity in EntityList
            do
                Attributes:removeKey(AttributeName)
            end foreach
        end foreach,
        ValidationResults = This:validate(ODBCConnection),
        saveEntityModel(ODBCConnection, User).

%=====================================================================================================
% Add predefined entityMap to the Entitymodel during startup
%=====================================================================================================
clauses
    addPredefinedEntity(EntityName, KeyAttrName, DefaultAttributeName, EntityLabel, Attributes, EntityDescription, AttribForSortOnValues, IsFunc,
            IsEditableVirtualEntity, CallBack) :-
        addPredefinedEntityEx(entityMap, EntityName, KeyAttrName, "", DefaultAttributeName, EntityLabel, Attributes, EntityDescription,
            AttribForSortOnValues, IsFunc, IsEditableVirtualEntity, CallBack).

clauses
    addPredefinedEntityEx(EntityMap, EntityName, EntityKeyAttrName, InternalEntityName, DefaultAttributeName, EntityLabel, Attributes,
            EntityDescription, AttribForSortOnValues, IsFunc, IsEditableVirtualEntity, CallBack) :-
        Entity =
            entity::new(EntityName, InternalEntityName, EntityKeyAttrName, true, DefaultAttributeName, EntityLabel, Attributes, EntityDescription,
                AttribForSortOnValues, CallBack, false, IsFunc, false, false, true, false, false, false, false, true, IsEditableVirtualEntity),
        EntityMap:set(EntityName, Entity).

%=====================================================================================================
% Dummy callback predicate
%=====================================================================================================
class predicates
    dummyCallback : predefinedEntityCallBack.
clauses
    dummyCallback(_, _, _) = _ :-
        serviceException::internalError().

%=====================================================================================================
% Save Entity model to DB
%=====================================================================================================
clauses
    saveEntityModel(ODBCConnection, User) :-
        try
            _ = analyze(ODBCConnection)
        catch _ do
            succeed
        end try,
        EntityModel = getEntityModelAsJSON(),
        datasources::saveEntityModel(ODBCConnection, datasourceID, EntityModel, [], User),
        reset_prepareForGenSQL().

%=====================================================================================================
% getEntityModelAsJSON
%=====================================================================================================
clauses
    getEntityModelAsJSON(SkipEnumerateDays) = EntityModel :-
        EntityList =
            [ o(EntityDef) ||
                tuple(EntityName, Entity) in entityMap,
                (EntityName = "#EnumerateDates" and SkipEnumerateDays = false or EntityName <> "#EnumerateDates"),
                SQLTable = Entity:sqlTable,
                SQLTable >< "",
                KeyAttribute = Entity:keyAttributeName,
                DefaultAttribute = Entity:defaultAttributeName,
                EntityDescription = Entity:description,
                SortAttribute = Entity:sortAttributeName,
                EntityLabel = Entity:label,
                EntityDef = jsonObject::new(),
                EntityDef:set_string("Entity", EntityName),
                EntityDef:set_string("SQLTable", SQLTable),
                set_string_optional(EntityDef, "DefaultAttribute", DefaultAttribute),
                set_boolean_optional(EntityDef, "isFunc", Entity:isFunc),
                set_boolean_optional(EntityDef, "IsScalarFunc", Entity:isScalarFunc),
                set_boolean_optional(EntityDef, "isVirtual", Entity:isVirtual),
                set_boolean_optional(EntityDef, "IsEditableVirtualEntity", Entity:isEditableVirtualEntity),
                set_string_optional(EntityDef, "SQLIdCollumn", KeyAttribute),
                if Entity:isUniqueKey = false then
                    EntityDef:set_boolean("IsUnique", Entity:isUniqueKey)
                end if,
                set_string_optional(EntityDef, "Description", EntityDescription),
                set_string_optional(EntityDef, "SQLColForSortOnValues", SortAttribute),
                set_string_optional(EntityDef, "Label", EntityLabel),
                set_boolean_optional(EntityDef, "keyIsAutoGen", Entity:keyIsAutoGen),
                set_boolean_optional(EntityDef, "isSystemVersioned", Entity:isSystemVersioned),
                set_string_optional(EntityDef, "historyEntity", Entity:historyEntity),
                set_boolean_optional(EntityDef, "isSysUserExists", Entity:isSysUserExists),
                set_boolean_optional(EntityDef, "isSysDeletedExists", Entity:isSysDeletedExists),
                set_boolean_optional(EntityDef, "isView", Entity:isView),
                set_boolean_optional(EntityDef, "AllowToAnalyzeView", Entity:allowToAnalyzeView),
                set_boolean_optional(EntityDef, "isAnalyzed", Entity:isAnalyzed),
                Attributes =
                    [ o(JO) ||
                        tuple(AttributeName, Attribute) in Entity:attributes,
                        JO = jsonObject::new(),
                        JO:set_string("Type", getTypeAsString(Attribute:type)),
                        JO:set_string("Attribute", AttributeName),
                        set_string_optional(JO, "SQLCol", Attribute:sqlCol),
                        if Attribute:expression <> "" then
                            o(Obj) = json::fromString(Attribute:expression),
                            JO:set_object("Expression", Obj)
                        end if,
                        set_boolean_optional(JO, "input", Attribute:isInput),
                        set_integer_optional(JO, "order", Attribute:order),
                        set_string_optional(JO, "ReferEntity", Attribute:referEntity),
                        if Attribute:periodAttributeType >< attribute::none then
                            JO:set_string("PeriodType", getPeriodTypeAsString(Attribute:periodAttributeType))
                        end if,
                        if Attribute:multiColJoin >< [] then
                            MultiColLinkAsJSON =
                                [ o(JOMultiColLink) ||
                                    join(SourceSQLCol, DestSQLCol) in Attribute:multiColJoin,
                                    JOMultiColLink = jsonObject::new(),
                                    JOMultiColLink:set_string("SourceSQLCol", SourceSQLCol),
                                    JOMultiColLink:set_string("DestSQLCol", DestSQLCol)
                                ],
                            JO:set_array("MultiColLink", MultiColLinkAsJSON)
                        end if,
                        set_string_optional(JO, "Description", Attribute:description),
                        set_string_optional(JO, "Label", Attribute:label),
                        set_boolean_optional(JO, "isAutoAddedReverseLink", Attribute:isAutoAddedReverseLink),
                        set_boolean_optional(JO, "isLinkToPrimaryKey", Attribute:isLinkToPrimaryKey),
                        set_boolean_optional(JO, "hasForeignKey", Attribute:hasForeignKey),
                        set_boolean_optional(JO, "targetRowDoesAlwaysExists", Attribute:targetRowDoesAlwaysExists),
                        set_integer_optional(JO, "estimatedNoOfRowsForLink", Attribute:estimatedNoOfRowsForLink),
                        set_boolean_optional(JO, "isAnalyzed", Attribute:isAnalyzed),
                        if Attribute:isNullable <> true then
                            JO:set_boolean("isNullable", false)
                        end if,
                        if Attribute:length <> 0 then
                            JO:set_integer("length", Attribute:length)
                        end if
                    ],
                EntityDef:set_array("AttributeList", Attributes)
            ],
        EntityModel = jsonObject::new(),
        EntityModel:set_array("EntityList", EntityList),
        tuple(NotAllowedPaths, CorrectPaths) = getPaths(),
        EntityModel:set_array("NotAllowedPath", [ s(X) || X in NotAllowedPaths ]),
        EntityModel:set_array("CorrectPath", [ s(X) || X in CorrectPaths ]).

class predicates
    set_string_optional : (jsonObject, string AttribName, string Value).
clauses
    set_string_optional(JO, AttribName, Value) :-
        if Value >< "" then
            JO:set_string(AttribName, Value)
        end if.

class predicates
    set_integer_optional : (jsonObject, string AttribName, integer Value).
clauses
    set_integer_optional(JO, AttribName, Value) :-
        if Value >< -1 then
            JO:set_integer(AttribName, Value)
        end if.

class predicates
    set_boolean_optional : (jsonObject, string AttribName, boolean Value).
clauses
    set_boolean_optional(JO, AttribName, Value) :-
        if Value >< false then
            JO:set_boolean(AttribName, Value)
        end if.

%=====================================================================================================
% Load Entity Model From JSON Object
%=====================================================================================================
predicates
    tryGetWrongPathsFromJSON : (jsonObject) -> string* NotAllowedPath determ.
clauses
    tryGetWrongPathsFromJSON(EntityModelAsJSON) = NotAllowedPaths :-
        if Paths = EntityModelAsJSON:tryGet_array("NotAllowedPath") then
            NotAllowedPaths = getPathsHelper(Paths)
        else
            fail
        end if.

predicates
    tryGetCorrectPathsFromJSON : (jsonObject) -> string* CorrectPath determ.
clauses
    tryGetCorrectPathsFromJSON(EntityModelAsJSON) = CorrectPaths :-
        if Paths = EntityModelAsJSON:tryGet_array("CorrectPath") then
            CorrectPaths = getPathsHelper(Paths)
        else
            fail
        end if.

predicates
    getPathsHelper : (jsonValue* Paths) -> string* Paths.
clauses
    getPathsHelper(Paths) =
        [ X ||
            s(X) in Paths,
            EntityRef = string::split_delimiter(X, "."),
            [EntityName | _] = Entityref,
            _ = tryGetEntity(EntityName)
        ].

class predicates
    getEntityModelFromJSON : (integer DataSourceID, jsonObject) -> entityMap.
clauses
    getEntityModelFromJSON(_DataSourceId, EntityModelAsJSON) = EntityModel :-
        EntityModel = mapM_redBlack_cas::new(),
        %ServerType = if ST = tryGetServerTypeByID(DataSourceID) then ST else ms_sql end if,
        EntityList = EntityModelAsJSON:get_array("EntityList"),
        foreach o(EntityDef) in EntityList do
            EntityName = EntityDef:get_string("Entity"),
            SQLTableVal = EntityDef:get_string("SQLTable"),
            SQLTable = SQLTableVal,
            DefaultAttribute = EntityDef:get_string_default("DefaultAttribute", ""),
            EntityDescription = EntityDef:get_string_default("Description", ""),
            KeyAttribute = EntityDef:get_string_default("SQLIdCollumn", ""),
            IsUniqueKey = EntityDef:get_boolean_default("IsUnique", true),
            EntityLabel = EntityDef:get_string_default("Label", ""),
            EntityIsFunc = EntityDef:get_boolean_default("isFunc", false),
            EntityIsScalarFunc = EntityDef:get_boolean_default("IsScalarFunc", false),
            EntityIsVirtual = EntityDef:get_boolean_default("isVirtual", false),
            IsEditableVirtualEntity = EntityDef:get_boolean_default("IsEditableVirtualEntity", false),
            EntityIsView = EntityDef:get_boolean_default("isView", false),
            SortAttribute = EntityDef:get_string_default("SQLColForSortOnValues", ""),
            KeyIsAutoGen = EntityDef:get_boolean_default("keyIsAutoGen", false),
            IsSystemVersioned = EntityDef:get_boolean_default("isSystemVersioned", false),
            HistoryEntity = EntityDef:get_string_default("historyEntity", ""),
            IsSysUserExists = EntityDef:get_boolean_default("isSysUserExists", false),
            IsSysDeletedExists = EntityDef:get_boolean_default("isSysDeletedExists", false),
            AllowToAnalyzeView = EntityDef:get_boolean_default("AllowToAnalyzeView", false),
            EntityIsAnalysed = EntityDef:get_boolean_default("isAnalyzed", false),
            JSONAttributes = EntityDef:get_array("AttributeList"),
            Attributes = mapM_redBlack::new(),
            foreach o(JO) in JSONAttributes do
                AttributeName = JO:get_string("Attribute"),
                SQLColVal = JO:get_string_default("SQLCol", ""),
                SQLCol = SQLColVal,
                Expression = if T = JO:tryGet_object("Expression") then T:asString() else "" end if,
                ReferEntity = JO:get_string_default("ReferEntity", ""),
                AttributeDescription = JO:get_string_default("Description", ""),
                AttributeLabel = JO:get_string_default("Label", ""),
                AttributeIsInput = JO:get_boolean_default("input", false),
                AttributeOrder = JO:get_integer_default("order", -1),
                if V = JO:tryGet_string("Type") then
                    AttributeTypeAsString = V
                elseif V = JO:tryGet_string("TYPE") then
                    AttributeTypeAsString = V
                else
                    ErrorMsg = string::format("Type is not defined for entity '%s' (attribute: '%s')'' model", EntityName, AttributeName),
                    serviceException::internalError(ErrorMsg)
                end if,
                if AttributeTypeAsString = "datetime_event" then
                    AttributeType = datetime,
                    PeriodType = event,
                    serviceException::internalError("Should NOT be called anymore")
                else
                    AttributeType = getAQLTypeFromString(AttributeTypeAsString),
                    if PeriodTypeAsString = JO:tryGet_string("PeriodType") then
                        PeriodType = getPeriodTypeFromString(PeriodTypeAsString)
                    else
                        PeriodType = attribute::none
                    end if
                end if,
                OptionalMultiColJoinList = JO:get_array_optional("MultiColLink"),
                if OptionalMultiColJoinList = some(MultiColJoinJSONList) then
                    MultiColJoinList =
                        [ join(SourceSQLCol, DestSQLCol) ||
                            o(MultiColJoinDef) in MultiColJoinJSONList,
                            SourceSQLColVal = MultiColJoinDef:get_string("SourceSQLCol"),
                            SourceSQLCol = SourceSQLColVal,
                            DestSQLColVal = MultiColJoinDef:get_string("DestSQLCol"),
                            DestSQLCol = DestSQLColVal
                        ]
                else
                    MultiColJoinList = []
                end if,
                IsNullable = JO:get_boolean_default("isNullable", true),
                Length = JO:get_integer_default("length", 0),
                IsAutoAddedReverseLink = JO:get_boolean_default("isAutoAddedReverseLink", false),
                IsLinkToKeyAttribute = JO:get_boolean_default("isLinkToPrimaryKey", false),
                HasForeignKey = JO:get_boolean_default("HasForeignKey", false),
                TargetRowDoesAlwaysExists = JO:get_boolean_default("targetRowDoesAlwaysExists", false),
                EstimatedNoOfRowsForLink = JO:get_integer_default("estimatedNoOfRowsForLink", -1),
                AttributeIsAnalysed = JO:get_boolean_default("isAnalyzed", false),
                Attribute =
                    attribute::new(AttributeName, AttributeType, SQLCol, Expression, ReferEntity, MultiColJoinList, AttributeDescription,
                        AttributeLabel, PeriodType, IsNullable, Length, AttributeIsInput, AttributeOrder, IsAutoAddedReverseLink,
                        IsLinkToKeyAttribute, HasForeignKey, TargetRowDoesAlwaysExists, EstimatedNoOfRowsForLink, AttributeIsAnalysed),
                Attributes:set(AttributeName, Attribute)
            end foreach,
            Entity =
                entity::new(EntityName, SQLTable, KeyAttribute, IsUniqueKey, DefaultAttribute, EntityLabel, Attributes, EntityDescription,
                    SortAttribute, dummyCallback, KeyIsAutoGen, EntityIsFunc, EntityIsScalarFunc, EntityIsView, EntityIsVirtual, AllowToAnalyzeView,
                    IsSystemVersioned, IsSysUserExists, IsSysDeletedExists, EntityIsAnalysed, IsEditableVirtualEntity, HistoryEntity),
            EntityModel:set(EntityName, Entity)
        end foreach.

%=====================================================================================================
%=====================================================================================================
%                    Misc. Utility predicates
%=====================================================================================================
%=====================================================================================================
%
%=====================================================================================================
% Conversion between Periode type and string
%=====================================================================================================
class predicates
    getPeriodTypeAsString : (periodAttributeType PeriodType) -> string PeriodTypeAsString.
clauses
    getPeriodTypeAsString(from_) = "from_".
    getPeriodTypeAsString(to) = "to".
    getPeriodTypeAsString(event) = "event".
    getPeriodTypeAsString(attribute::none) = "none".

class predicates
    getPeriodTypeFromString : (string PeriodTypeAsString) -> periodAttributeType PeriodType.
clauses
    getPeriodTypeFromString("from_") = from_ :-
        !.

    getPeriodTypeFromString("to") = to :-
        !.

    getPeriodTypeFromString("event") = event :-
        !.

    getPeriodTypeFromString("none") = attribute::none :-
        !.

    getPeriodTypeFromString("") = attribute::none :-
        !.

    getPeriodTypeFromString(Typ) = _ :-
        serviceException::frontendError("Unknown Period Type: ", Typ).

%=====================================================================================================
% Conversion between AQL type and string
%=====================================================================================================
clauses
    getTypeAsString(r) = "r".
    getTypeAsString(s) = "s".
    getTypeAsString(i) = "i".
    getTypeAsString(b) = "b".
    getTypeAsString(datetime) = "datetime".
    getTypeAsString(time) = "time".
    getTypeAsString(date) = "date".
    getTypeAsString(bigint) = "bigint".

class predicates
    getAQLTypeFromString : (string) -> attributetype.
clauses
    getAQLTypeFromString("r") = r :-
        !.

    getAQLTypeFromString("s") = s :-
        !.

    getAQLTypeFromString("i") = i :-
        !.

    getAQLTypeFromString("bigint") = bigint :-
        !.

    getAQLTypeFromString("b") = b :-
        !.

    getAQLTypeFromString("datetime") = datetime :-
        !.

    getAQLTypeFromString("date") = date :-
        !.

    getAQLTypeFromString("time") = time :-
        !.

    getAQLTypeFromString(Typ) = _ :-
        serviceException::frontendError("Unknown AQL Type: ", Typ).

%=====================================================================================================
%=====================================================================================================
%                               VALIDATION of Entitymodel internals and against the Data Source
%=====================================================================================================
%=====================================================================================================
%
%=====================================================================================================
% Validate
%=====================================================================================================
clauses
    validate(ODBCConnection) = ValidateResult :-
        tuple(DataSourceName, _, _, _, _, SkipNullError, SkipNotUniqueError, _) = dataSources::getDataSource(ODBCConnection, dataSourceID),
        try
            DataSourceConnection = dataSources::getConnection(ODBCConnection, dataSourceID),
            try
                S = outputStream_string::new(),
                validateModelInternals(S, DataSourceName),
                validateModelAgainstSQL(DataSourceConnection, S, DataSourceName, SkipNullError, SkipNotUniqueError),
                validateWrongAndCorrectPaths(S),
                validateIsAnalyzed(S, DatasourceName),
                ValidateResult = S:getString()
            finally
                DataSourceConnection:disconnect()
            catch _ do
                ValidateResult = string::concat("Error during validation of DataSource: ", DataSourceName)
            end try
        catch _ do
            %
            ValidateResult = string::concat("Could not open connection to DataSource: ", DataSourceName)
        end try.

predicates
    validateIsAnalyzed : (outputStream_string S, string DatasourceName).
clauses
    validateIsAnalyzed(S, DatasourceName) :-
        IsDataSourceAnalyzed = varM_boolean::new(true),
        foreach tuple(_, Entity) in entityMap and IsDataSourceAnalyzed:value = true do
            IsDataSourceAnalyzed:value := Entity:isAnalyzed,
            foreach tuple(_, Attribute) in Entity:attributes and Attribute:referEntity >< "" and IsDataSourceAnalyzed:value = true do
                IsDataSourceAnalyzed:value := Attribute:isAnalyzed
            end foreach
        end foreach,
        if IsDataSourceAnalyzed:value = false then
            S:writef("\nDATA SOURCE WARNING: DataSource='%' is not analyzed", DataSourceName)
        end if.

predicates
    validateWrongAndCorrectPaths : (outputStream_string).
clauses
    validateWrongAndCorrectPaths(S) :-
        tuple(WrongPaths, CorrectPaths) = getPaths(),
        R1 = validatePaths(WrongPaths),
        if R1 <> "" then
            R11 = string::replaceAll(R1, "<PRE>", "\n"),
            R12 = string::replaceAll(R11, "</PRE>", ""),
            S:writef("\n *** Wrong paths errors *** %", R12)
        end if,
        R2 = validatePaths(CorrectPaths),
        if R2 <> "" then
            R21 = string::replaceAll(R2, "<PRE>", "\n"),
            R22 = string::replaceAll(R21, "</PRE>", ""),
            S:writef("\n *** Correct paths errors *** %", R22)
        end if.

%=====================================================================================================
% Validate the Entity model against Internal mistakes
%=====================================================================================================
predicates
    validateForLoopsInDefaultAttr : (entity Entity, string* SeenEntities) -> string* OutputRefList.
clauses
    validateForLoopsInDefaultAttr(Entity, SeenEntities) = OutputRefList :-
        if DefAttr = Entity:attributes:tryGet(Entity:defaultAttributeName) and ReferredEntity = entityMap:tryGet(DefAttr:referEntity) then
            OutputRefList =
                if DefAttr:referEntity in SeenEntities then
                    list::reverse([DefAttr:referEntity | SeenEntities])
                else
                    validateForLoopsInDefaultAttr(ReferredEntity, [DefAttr:referEntity | SeenEntities])
                end if
        else
            OutputRefList = []
        end if.

predicates
    validateModelInternals : (outputStream_string, string DataSourceName).
clauses
    validateModelInternals(S, DataSourceName) :-
        foreach tuple(EntityName, Entity) in entityMap and Entity:isVirtual = false do
            if Entity:defaultAttributeName >< "" then
                if _ = Entity:attributes:tryGet(Entity:defaultAttributeName) then
                    EntityRefList = validateForLoopsInDefaultAttr(Entity, [EntityName]),
                    if EntityRefList >< [] then
                        S:writef("\nENTITY MODEL WARNING: Data source: '%'. Loop in Entity Default Attribute references: %", DataSourceName,
                            string::concatWithDelimiter(EntityRefList, "->"))
                    end if
                else
                    S:writef("\nENTITY MODEL ERROR: DataSource='%'. Entity='%', the Default Attribute='%' does not exist in the Attributelist",
                        DataSourceName, EntityName, Entity:defaultAttributeName)
                end if
            end if,
            if Entity:keyAttributeName >< "" and not(_ = ENtity:attributes:tryGet(Entity:keyAttributeName)) then
                S:writef("\nENTITY MODEL ERROR: DataSource='%'. Entity='%', the Key Attribute='%' does not exist in the Attributelist",
                    DataSourceName, EntityName, Entity:keyAttributeName)
            end if,
            if Entity:sortAttributeName >< "" and not(_ = ENtity:attributes:tryGet(Entity:sortAttributeName)) then
                S:writef("\nENTITY MODEL ERROR: DataSource='%'. Entity='%', the Sort Attribute='%' does not exist in the Attributelist",
                    DataSourceName, EntityName, Entity:sortAttributeName)
            end if,
            foreach tuple(AttributeName, Attribute) in Entity:attributes do
                ReferEntityName = Attribute:referEntity,
                if ReferEntityName >< "" then
                    if ReferEntity = entityMap:tryGet(ReferEntityName) then
                        if Attribute:multiColJoin = [] then
                            if ReferEntity:keyAttributeName = "" then
                                S:writef(
                                    "\nENTITY MODEL ERROR: DataSource='%'. For the Entity Link='%.%', the referred entity='%' has no Key Attribute",
                                    DataSourceName, EntityName, AttributeName, ReferEntityName)
                            elseif ReferKeyAttribute = ReferEntity:tryGetAttribute(ReferEntity:keyAttributeName) then
                                if Attribute:type >< ReferKeyAttribute:type then
                                    S:writef(
                                        "\nENTITY MODEL ERROR: DataSource='%'. The Entity Link='%.%' has incompatiple types, check the Key Attribute in Entity='%'",
                                        DataSourceName, EntityName, AttributeName, ReferEntityName)
                                end if
                            else
                                S:writef(
                                    "\nENTITY MODEL ERROR: DataSource='%'. The Entity Link='%.%' is broken, check the Key Attribute in Entity='%'",
                                    DataSourceName, EntityName, AttributeName, ReferEntityName)
                            end if,
                            if ReferEntity:defaultAttributeName = "" then
                                S:writef(
                                    "\nENTITY MODEL WARNING: DataSource='%'. For the Entity Link='%.%', the referred entity='%' has no Default Attribute",
                                    DataSourceName, EntityName, AttributeName, ReferEntityName)
                            end if
                        end if
                    else
                        S:writef("\nENTITY MODEL ERROR: DataSource='%'. Entity='%', the Attribute='%' refer to the unknown entity='%'",
                            DataSourceName, EntityName, AttributeName, ReferEntityName)
                    end if
                end if
            end foreach,
            AttrMap = mapM_redBlack_cas::new(),
            foreach tuple(AttributeName, Attribute) in Entity:attributes do
                if Attribute:periodAttributeType <> attribute::none then
                    if AttrName = AttrMap:tryGet(Attribute:periodAttributeType) then
                        PeriodType = Attribute:getPeriodType(Attribute:periodAttributeType),
                        logError(S, DataSourceName, EntityName, AttributeName, AttrName, PeriodType, PeriodType)
                    elseif Attribute:periodAttributeType = attribute::event then
                        if AttrName = AttrMap:tryGet(attribute::to) then
                            logError(S, DataSourceName, EntityName, AttributeName, AttrName, "Event", "End")
                        elseif AttrName = AttrMap:tryGet(attribute::from_) then
                            logError(S, DataSourceName, EntityName, AttributeName, AttrName, "Event", "Start")
                        end if
                    elseif Attribute:periodAttributeType in [attribute::to, attribute::from_] and AttrName = AttrMap:tryGet(attribute::event) then
                        PeriodType1 = Attribute:getPeriodType(Attribute:periodAttributeType),
                        logError(S, DataSourceName, EntityName, AttributeName, AttrName, PeriodType1, "Event")
                    end if,
                    AttrMap:set(Attribute:periodAttributeType, AttributeName)
                end if
            end foreach
        end foreach.

class predicates
    logError : (outputStream_string, string DataSourceName, string EntityName, string Attr1, string Attr2, string PeriodType1, string PeriodType2).
clauses
    logError(S, DataSourceName, EntityName, Attr1, Attr2, PeriodType1, PeriodType2) :-
        Error =
            string::format(
                @"ENTITY MODEL ERROR: DataSource='%'. Entity='%', Period Type '%s' cannot be set for attribute '%s', because another attribute '%s' has Period Type '%s')",
                DataSourceName, EntityName, PeriodType1, Attr1, Attr2, PeriodType2),
        S:writef(Error).

predicates
    validateModelAgainstSQL : (odbcConnection DataSourceODBCConnection, outputStream_string, string DataSourceName, boolean SkipNullableError,
        boolean SkipNotUniqueError).
clauses
    validateModelAgainstSQL(DataSourceODBCConnection, S, DataSourceName, SkipNullableError, SkipNotUniqueError) :-
        ServerType = getServerType(DataSourceODBCConnection),
        SQLObjectNameList =
            [ T ||
                tuple(_EntityName, Entity) in entityMap,
                T = Entity:sqlTable,
                T >< ""
            ],
        SQLObjectMap = getSQLObjectInfo(DataSourceODBCConnection, SQLObjectNameList),
        %
        foreach tuple(EntityName, Entity) in entityMap and SQLTableOrFunc = Entity:sqlTable and Entity:isVirtual = false do
            if tuple(_, _, _, SQLCols) = SQLObjectMap:tryGet(string::toLowerCase(SQLTableOrFunc)) then
                %
                KeyAttributeName = Entity:keyAttributeName,
                if KeyAttributeName >< "" then
                    if KeyAttribute = Entity:attributes:tryGet(KeyAttributeName) then
                        if true = KeyAttribute:isNullable and SkipNullableError = false and Entity:isFunc = false then
                            S:writef("\nENTITY MODEL WARNING: DataSource='%'. Entity='%', the specified KeyAttribute '%' contains NULLs",
                                DataSourceName, EntityName, KeyAttributeName)
                        end if,
                        if Entity:isUniqueKey = false and SkipNotUniqueError = false then
                            S:writef("\nENTITY MODEL ERROR: DataSource='%'. Entity='%', the specified KeyAttribute '%' is not Unique",
                                DataSourceName, EntityName, KeyAttributeName)
                        end if
                    else
                        S:writef("\nENTITY MODEL ERROR: DataSource='%'. Entity='%', the specified KeyAttribute='%' does not exists", DataSourceName,
                            EntityName, KeyAttributeName)
                    end if
                end if,
                %
                SortAttributeName = Entity:sortAttributeName,
                if SortAttributeName >< "" and not(_ = Entity:attributes:tryGet(SortAttributeName)) then
                    S:writef("\nENTITY MODEL ERROR: DataSource='%'. Entity='%', the specified SortAttribute='%' does not exists", DataSourceName,
                        EntityName, SortAttributeName)
                end if,
                %
                SQLColsLower =
                    [ tuple(string::toLowerCase(SourceCol), X1, X2, X3, X4, X5, X6) || tuple(SourceCol, X1, X2, X3, X4, X5, X6) in SQLCOls ],
                %
                if Entity:isFunc = true then
                    AttrSQLColList = [ Attribute:sqlCol || tuple(_, Attribute) in Entity:attributes ],
                    foreach tuple(SourceCol, _, _, true, _, _, _) in SQLCOls do
                        if not(SourceCol in AttrSQLColList) then
                            S:writef("\nENTITY MODEL ERROR: DataSource='%'. Entity='%'. Input Attribute='%' is not defined", DataSourceName,
                                EntityName, SourceCol)
                        end if
                    end foreach
                end if,
                foreach tuple(AttribName, Attribute) in Entity:attributes and Attribute:isAutoAddedReverseLink = false do
                    %
                    ReferEntityName = Attribute:referEntity,
                    if ReferEntityName >< "" and MultiCOlJoin = Attribute:multiColJoin and MultiCOlJoin >< [] and
                        ReferEntity = entityMap:tryGet(ReferEntityName) and ReferSQLName = ReferEntity:sqlTable and
                        tuple(_, _, _, ReferCols) = SQLObjectMap:tryGet(ReferSQLName)
                    then
                        ReferColsLower =
                            [ tuple(string::toLowerCase(ReferCol), X1, X2, X3, X4, X5, X6) || tuple(ReferCol, X1, X2, X3, X4, X5, X6) in ReferCols ],
                        foreach join(SourceCol, DestCol) in MultiCOlJoin do
                            if not(tuple(string::toLowerCase(SourceCol), _, _, _, _, _, _) in SQLColsLower) then
                                S:writef(
                                    "\nENTITY MODEL ERROR: DataSource='%'. Entity='%'. The JOIN in the Attribute '%' refers to SOURCE SQL column='%' that does not exist in the SQL Table='%'",
                                    DataSourceName, EntityName, AttribName, SourceCol, SQLTableOrFunc)
                            end if,
                            if not(tuple(string::toLowerCase(DestCol), _, _, _, _, _, _) in ReferColsLower) then
                                S:writef(
                                    "\nENTITY MODEL ERROR: DataSource='%'. Entity='%'. The JOIN in the Attribute '%' refers to TARGET SQL column='%' that does not exist in the SQL Table='%'",
                                    DataSourceName, EntityName, AttribName, DestCol, ReferSQLName)
                            end if
                        end foreach
                    end if,
                    %
                    if tuple(SQLCOlinDB, SQLType, _, _, _, _, _) in SQLCols and string::equalIgnoreCase(Attribute:sqlCol, SQLCOlinDB) then
                        if not(typeCompatible(Attribute:type, SQLType, ServerType)) then
                            S:writef("\nENTITY MODEL TYPE ERROR: DataSource='%'. Entity='%'. Attribute='%'. SQLCol='%'. Type='%'. SQLType='%'",
                                DataSourceName, EntityName, AttribName, Attribute:sqlCol, Attribute:type, SQLType)
                        end if
                    elseif Attribute:expression <> "" then
                        try
                            JSONObj = jsonObject::fromString(Attribute:expression),
                            AttrRefs = getAttrRefFromExpr(JSONObj),
                            Compiler = exprcompiler::new(S),
                            foreach AttrRefList in AttrRefs do
                                try
                                    Compiler:validateAttrRefList(This, AttrRefList)
                                catch _ do
                                    S:writef("\nENTITY MODEL ERROR: DataSource='%'. Entity='%'. Attribute='%' is invalid expression,",
                                        DataSourceName, EntityName, AttribName)
                                end try
                            end foreach
                        catch _ do
                            S:writef("\nENTITY MODEL ERROR: DataSource='%'. Entity='%'. Attribute='%' is invalidexpression,", DataSourceName,
                                EntityName, AttribName)
                        end try
                    elseif Attribute:multiColJoin = [] then
                        S:writef("\nENTITY MODEL ERROR: DataSource='%'. Entity='%'. Attribute='%'. The SQLCol='%' does not exist in database,",
                            DataSourceName, EntityName, AttribName, Attribute:sqlCol)
                    end if
                end foreach
            else
                S:writef("\nENTITY MODEL ERROR: DataSource='%'. Entity='%'. Table/View/Function='%' does not exist in database,", DataSourceName,
                    EntityName, SQLTableOrFunc)
            end if
        end foreach.

predicates
    typeCompatible : (attributetype Type, string SQLType, sqlServerType) determ.
clauses
    typeCompatible(Type, SQLType, ServerType) :-
        T = getAQLTypeFromString(getAQLTypeFromSQL(SQLType, ServerType)),
        if T = Type
            or T = b and Type = i
            or T = i and Type = b
            or T = b and Type = r
            or T = r and Type = b
            or T = i and Type = bigint
            or T = bigint and Type = i
        then
            succeed
        elseif ServerType = oracle and Type = r and T = i then
            succeed
        elseif ServerType = postgreSql and Type = r and T = i then
            % numeric with scale 0 may map to int
            succeed
        else
            fail
        end if.

clauses
    getAttrRefFromExpr(Expr) = AttrRefList :-
        if BinOp = Expr:tryGet_object("binop") then
            Left = BinOp:get_object("left"),
            LeftExpr = getAttrRefFromExpr(Left),
            Right = BinOp:get_object("right"),
            RightExpr = getAttrRefFromExpr(Right),
            AttrRefListVar = varM{string**}::new([]),
            AttrRefListVar:value := list::append(AttrRefListVar:value, LeftExpr),
            AttrRefListVar:value := list::append(AttrRefListVar:value, RightExpr),
            AttrRefList = AttrRefListVar:value
        elseif AttrRef = Expr:tryGet_array("attr") then
            AttrListArray = [ X || json::s(X) in AttrRef ],
            AttrRefList = [AttrListArray]
        elseif Func = Expr:tryGet_Object("func") then
            Params = Func:get_array("params"),
            AttrRefListVar = varM{string**}::new([]),
            foreach json::o(Param) in Params do
                ParamExpr = getAttrRefFromExpr(Param),
                AttrRefListVar:value := list::append(AttrRefListVar:value, ParamExpr)
            end foreach,
            AttrRefList = AttrRefListVar:value
        else
            AttrRefList = []
        end if.

%=====================================================================================================
%=====================================================================================================
%                               ANALYSIS of the Datasource   Incremential - only changed entities are analysed
%
% Retrieve info like Nullable, Length, Primary keys, Foreign keys etc.
% And Calculate Expense of all links, so it is possible to generate Paths from Any entity to any other entity
%=====================================================================================================
%=====================================================================================================
%
%=====================================================================================================
% Clear all info
%=====================================================================================================
clauses
    clearAnalysisInformation() :-
        foreach tuple(_, Entity) in entityMap do
            Entity:isAnalyzed := false,
            Entity:isSystemVersioned := false,
            Entity:isSysUserExists := false,
            Entity:isSysDeletedExists := false,
            Entity:keyIsAutoGen := false,
            Entity:isFunc := false,
            Entity:isScalarFunc := false,
            Entity:isView := false,
            foreach tuple(_, Attribute) in Entity:attributes and Attribute:referEntity >< "" do
                Attribute:isNullable := true,
                Attribute:length := -1,
                Attribute:isLinkToPrimaryKey := false,
                Attribute:hasForeignKey := false,
                Attribute:targetRowDoesAlwaysExists := false,
                Attribute:estimatedNoOfRowsForLink := -1,
                Attribute:isAnalyzed := false
            end foreach
        end foreach,
        reset_prepareForGenSQL(),
        clearLocalDBMetainfoCache().

%=====================================================================================================
% Analyse the datasource and calculate then expenses of all Link's
% We analyse only Tables; anything expensive can be done in SQL Views...
%
% We analyse Only Entities where flag isAnalyzed=false!
%=====================================================================================================
clauses
    analyze(ODBCConnection) = SaveNeeded :-
        %
        StartTime = performanceCounter::getTick(),
        if tuple(_, SomeEntity) in entityMap and SomeEntity:isAnalyzed = false then
            SaveNeeded = true,
            DataSourceConnection = dataSources::getConnection(ODBCConnection, dataSourceID),
            try
                getPropertiesFromDB(DataSourceConnection),
                updateLinks(),
                setNullableFlagForAttributesWithMulticoljoins(DataSourceConnection),
                analyseLinksToPrimaryKeys(DataSourceConnection),
                analyseForeignKeyLinks(DataSourceConnection),
                %
                DataSourceName = dataSources::getNameByID(ODBCConnection, dataSourceID),
                log::write(log::debug, "analyseIftargetRowAlwaysExists"),
                analyseIftargetRowAlwaysExists(DataSourceConnection, DataSourceName),
                log::write(log::debug, "analyseEstimatedNoOfRowsForLink"),
                analyseEstimatedNoOfRowsForLink(DataSourceConnection, DataSourceName),
                log::write(log::debug, "checkIfPrimaryKeyIsUnique"),
                checkIfPrimaryKeyIsUnique(DataSourceConnection)
            finally
                DataSourceConnection:disconnect()
            end try,
            %
            foreach tuple(_, Entity) in entityMap do
                Entity:isAnalyzed := true,
                foreach tuple(_, Attribute) in Entity:attributes and Attribute:referEntity >< "" do
                    Attribute:isAnalyzed := true
                end foreach
            end foreach
        else
            SaveNeeded = false
        end if,
        EndTime = performanceCounter::getTick(),
        ExecTime = (EndTime - StartTime) / 10 ^ 7,
        log::write(log::debug, "End of Analysis, Time=", ExecTime).

%=====================================================================================================
% Set Nullable flag for Attributes with Multicoljoins
%=====================================================================================================
predicates
    setNullableFlagForAttributesWithMulticoljoins : (odbcConnection).
clauses
    setNullableFlagForAttributesWithMulticoljoins(ODBCConnection) :-
        foreach
            tuple(_, Entity) in entityMap and Entity:isFunc = false and Entity:isView = false and Entity:isVirtual = false and
            Attributes = Entity:attributes and Attributes = Entity:attributes and tuple(_, Attribute) in Attributes and
            Attribute:isAnalyzed = false and MultiCOlJoin = Attribute:multiColJoin and MultiCOlJoin >< []
        do
            SQLTable = Entity:sqlTable,
            SQLTableCols = getColsInSQLObject(ODBCConnection, SQLTable),
            SQLTableColsLowered =
                [ tuple(string::toLowerCase(ColName), X1, X2, X3, X4, X5, X6) || tuple(ColName, X1, X2, X3, X4, X5, X6) in SQLTableCols ],
            SQLCols = [ SourceSQLCol || join(SourceSQLCol, _) in MultiCOlJoin ],
            if SQLCol in SQLCols and tuple(string::toLowerCase(SQLCol), _, _, _, _, true, _) in SQLTableColsLowered then
                Attribute:isNullable := true
            else
                Attribute:isNullable := false
            end if
        end foreach.

%=====================================================================================================
% Collect some properties from the DB
%=====================================================================================================
predicates
    getPropertiesFromDB : (odbcConnection).
clauses
    getPropertiesFromDB(DataSourceConnection) :-
        foreach tuple(_b, Entity) in entityMap and Entity:isAnalyzed = false and Attributes = Entity:attributes do
            if Entity:isVirtual = false then
                tuple(SQLObjectType, _, _, SQLCOls) = getSQLObjectTypeAndCols(DataSourceConnection, Entity:sqlTable),
                %
                Entity:isFunc := if SQLObjectType in [dbMetainfo::function, dbMetainfo::scalar_function] then true else false end if,
                Entity:isScalarFunc := if SQLObjectType = dbMetainfo::scalar_function then true else false end if,
                Entity:isView := if SQLObjectType = dbMetainfo::view then true else false end if,
                Entity:isSystemVersioned := dbMetaInfo::isSystemVersionedTable(DataSourceConnection, Entity:sqlTable),
                Entity:historyEntity :=
                    if HistoryTable = dbMetaInfo::tryGetHistoryTable(DataSourceConnection, Entity:sqlTable) then HistoryTable else "" end if,
                %
                LoweredSQLCols = [ tuple(string::toLowerCase(SQLCol), X1, X2, X3, X4, X5, X6) || tuple(SQLCol, X1, X2, X3, X4, X5, X6) in SQLCols ],
                Entity:isSysUserExists := if tuple("sysuser", _, _, _, _, _, _) in LoweredSQLCols then true else false end if,
                Entity:isSysDeletedExists := if tuple("sysdeleted", _, _, _, _, _, _) in LoweredSQLCols then true else false end if,
                if KeyAttribute = Attributes:tryGet(Entity:keyAttributeName) and
                    tuple(string::toLowerCase(KeyAttribute:sqlCol), _, true, _, _, _, _) in LoweredSQLCOls
                then
                    Entity:keyIsAutoGen := true
                end if,
                foreach tuple(_, Attribute) in Attributes do
                    if tuple(string::toLowerCase(Attribute:sqlCol), _ColType, _, IsInput, Length, Nullable, Order) in LoweredSQLCols then
                        Attribute:length := Length,
                        Attribute:isNullable :=
                            if Entity:isFunc = false and Attribute = Attributes:tryGet(Entity:keyAttributeName) then
                                if isNullableKey(DataSourceConnection, Entity:sqlTable, Attribute:sqlCol) then
                                    true
                                else
                                    false
                                end if
                            else
                                Nullable
                            end if,
                        Attribute:isInput := IsInput,
                        Attribute:order := Order
                    end if,
                    if join(SourceSQLCol, _) in Attribute:multiColJoin and tuple(SourceSQLCol, _, _, _, _, true, _) in LoweredSQLCols then
                        Attribute:isNullable := true
                    end if
                end foreach
            end if
        end foreach.

constants
    mssql_CheckIfNullable = "SELECT TOP 1 % FROM [%] WHERE % is NULL".
    oracle_CheckIfNullable = "SELECT % FROM % WHERE % is NULL and rownum=1".
    postgresql_CheckIfNullable = "SELECT \"%\" FROM \"%\" WHERE \"%\" is NULL LIMIT 1".

class predicates
    isNullableKey : (odbcConnection DataSourceConnection, string Table, string KeyAttribute) determ.
clauses
    isNullableKey(DataSourceConnection, Table, KeyAttribute) :-
        try
            SQLServerType = getServerType(DataSourceConnection),
            SQLQuery =
                if SQLServerType = ms_sql then
                    mssql_CheckIfNullable
                elseif SQLServerType = postgreSql then
                    postgresql_CheckIfNullable
                else
                    oracle_CheckIfNullable
                end if,
            Query = string::format(SQLQuery, KeyAttribute, Table, KeyAttribute),
            Stmt = DataSourceConnection:execDirect(Query),
            try
                Nullable = if Stmt:fetch() then true else false end if
            catch _ do
                Nullable = false
            finally
                Stmt:free()
            end try
        catch _ do
            Nullable = false
        end try,
        %
        true = Nullable.

%=====================================================================================================
% Check if primary key is unique
%=====================================================================================================
predicates
    checkIfPrimaryKeyIsUnique : (odbcConnection).
clauses
    checkIfPrimaryKeyIsUnique(DataSourceConnection) :-
        foreach tuple(_, Entity) in entityMap and Entity:isAnalyzed = false and Entity:isVirtual = false do
            if Entity:isFunc = false then
                KeyAttributeName = Entity:keyAttributeName,
                if KeyAttributeName >< "" and KeyAttribute = Entity:attributes:tryGet(KeyAttributeName) then
                    Entity:isUniqueKey := if isUniqueKey(DataSourceConnection, Entity:sqlTable, KeyAttribute:sqlCol) then true else false end if
                end if
            end if
        end foreach.

%=====================================================================================================
% Insert Automatic Reverse Links
%
% First, delete reverse Link if target entity do not exist or target is updated
%=====================================================================================================
predicates
    updateLinks : ().
clauses
    updateLinks() :-
        %
        % Remove Reverse Links from all Changed Entities
        foreach tuple(_, Entity) in entityMap and Entity:isAnalyzed = false do
            foreach Attributes = Entity:attributes and tuple(AttributeName, Attribute) in Attributes and Attribute:isAutoAddedReverseLink = true do
                Attributes:removeKey(AttributeName)
            end foreach
        end foreach,
        %
        % Remove Inserted Reverse Links from all Entities, which refer to changed entities - or refer to a missing Entity
        foreach tuple(_, Entity) in entityMap and Entity:isAnalyzed = false do
            foreach
                Attributes = Entity:attributes and tuple(AttributeName, Attribute) in Attributes and Attribute:isAutoAddedReverseLink = true and
                ReferEntityName = Attribute:referEntity and
                (ReferEntityName = ""
                    or not(_ = entityMap:tryGet(ReferEntityName))
                    or ReferEntity = entityMap:tryGet(ReferEntityName) and ReferEntity:isAnalyzed = false)
            do
                Attributes:removeKey(AttributeName)
            end foreach
        end foreach,
        %
        % Now Insert Missing Reverse Links for updated Entities and for Entities that is refered by updated Entities
        foreach tuple(EntityName, Entity) in entityMap and Entity:isFunc = false and Entity:isVirtual = false do
            foreach
                Attributes = Entity:attributes and tuple(_, Attribute) in Attributes and ReferEntityName = Attribute:referEntity and
                ReferEntityName >< "" and ReferEntity = entityMap:tryGet(ReferEntityName)
            do
                if Entity:isAnalyzed = false or ReferEntity:isAnalyzed = false then
                    RefAttributes = ReferEntity:attributes,
                    if tuple(_, RefAttribute) in RefAttributes and EntityName = RefAttribute:referEntity then
                        %There is already a reverse link
                    elseif not((Attribute:multiColJoin = [] and not(_ = ReferEntity:tryGetAttribute(ReferEntity:keyAttributeName)))) then
                        % Insert a Reverse Link with a Reverse MultiCol Join, so the same Attributes are used in the reverse link
                        if Attribute:multiColJoin = [] then
                            DefaultDestAttribute = ReferEntity:getAttribute(ReferEntity:keyAttributeName),
                            MultiColJoin = [join(DefaultDestAttribute:sqlcol, Attribute:sqlcol)]
                        else
                            MultiColJoin = [ join(DestCol, SrcCol) || join(SrcCol, DestCol) in Attribute:multiColJoin ]
                        end if,
                        NewAttributeName = string::concat("^", EntityName),
                        Type =
                            if OriginDefaultAttribute = Entity:tryGetAttribute(Entity:keyAttributeName) then
                                OriginDefaultAttribute:type
                            else
                                i %(Type will not be used for the Automatic reverse links...)
                            end if,
                        NewAttribute =
                            attribute::new(NewAttributeName, Type, "", "", EntityName, MultiColJoin, "", "", attribute::none, false, 0, false, -1,
                                true, false, false, false, -1, false),
                        RefAttributes:set(NewAttributeName, NewAttribute),
                        Entity:isAnalyzed := false
                    end if
                end if
            end foreach
        end foreach.

%=====================================================================================================
% Analyse Links to Primary Keys
%
% Primary key is the Entity primary key attribute or a normal DB primary Key
% Note: We assume that all links to Entity primary key Give ONE row
%=====================================================================================================
predicates
    analyseLinksToPrimaryKeys : (odbcConnection).
clauses
    analyseLinksToPrimaryKeys(DataSourceConnection) :-
        %
        SQLTableList =
            [ T ||
                tuple(_EntityName, Entity) in entityMap,
                ENtity:isAnalyzed = false,
                ENtity:isFunc = false,
                ENtity:isView = false,
                Entity:isVirtual = false,
                T = Entity:sqlTable,
                T >< ""
            ],
        %
        PrimaryKeyMap = getPrimaryKeys(DataSourceConnection, SQLTableList),
        %
        foreach tuple(_, Entity) in entityMap do
            foreach
                tuple(_, Attribute) in Entity:attributes and DestEntityName = Attribute:referEntity and DestEntityName >< "" and
                Attribute:isAnalyzed = false and DestEntity = tryGetEntity(DestEntityName)
            do
                MultiColJoin = Attribute:multiColJoin,
                if MultiColJoin = [] or MultiColJoin = [join(_, KeySQLCol)] and tuple(_, KeySQLCol) = tryGetKeyAttribute(DestEntityName) then
                    Attribute:isLinkToPrimaryKey := true,
                    % Note: We assume that all links to Entity Primary Key give one row
                    Attribute:targetRowDoesAlwaysExists := true,
                    Attribute:estimatedNoOfRowsForLink := 1
                elseif DestPrimaryKey = PrimaryKeyMap:tryGet(DestEntity:sqlTable) and list::length(DestPrimaryKey) = list::length(MultiColJoin) then
                    Included =
                        [ DestColFromKey ||
                            DestColFromKey in DestPrimaryKey,
                            join(_, DestColFromEntityModel) in MultiColJoin,
                            string::equalIgnoreCase(DestColFromKey, DestColFromEntityModel)
                        ],
                    if list::length(Included) = list::length(DestPrimaryKey) then
                        Attribute:isLinkToPrimaryKey := true,
                        Attribute:estimatedNoOfRowsForLink := 1
                    end if
                end if
            end foreach
        end foreach.

%=====================================================================================================
% Analyse Foreign Key Relations
%=====================================================================================================
predicates
    analyseForeignKeyLinks : (odbcConnection).
clauses
    analyseForeignKeyLinks(DataSourceConnection) :-
        %
        SQLTableList =
            [ Entity:sqlTable ||
                tuple(_, Entity) in entityMap,
                ENtity:isFunc = false,
                ENtity:isView = false,
                Entity:isVirtual = false,
                Entity:sqlTable >< "",
                if tuple(_, Attribute) in Entity:attributes and Attribute:isAnalyzed = false and DestEntityName = Attribute:referEntity and
                    DestEntityName >< ""
                then
                else
                    fail
                end if
            ],
        %
        ForeignKeyMap = getForeignKeys(DataSourceConnection, SQLTableList),
        L = ForeignKeyMap:asList,
        LoweredForeignKeyMap = setM_redBlack::new(),
        foreach tuple(X1, X2, X3) in L do
            LoweredForeignKeyMap:insert(tuple(string::toLowerCase(X1), string::toLowerCase(X2), string::toLowerCase(X3)))
        end foreach,
        %
        foreach tuple(_, Entity) in entityMap and SQLTable = Entity:sqlTable and Entity:isVirtual = false do
            foreach
                tuple(_, Attribute) in Entity:attributes and Attribute:isAnalyzed = false and DestEntityName = Attribute:referEntity and
                DestEntityName >< "" and DestEntity = tryGetEntity(DestEntityName)
            do
                if Attribute:multiColJoin = [] and
                    LoweredForeignKeyMap:contains(
                        tuple(string::toLowerCase(SQLTable), string::toLowerCase(Attribute:sqlCol), string::toLowerCase(DestEntity:sqlTable)))
                    or Attribute:multiColJoin = [join(FromCol, _)] and
                    LoweredForeignKeyMap:contains(
                        tuple(string::toLowerCase(SQLTable), string::toLowerCase(FromCol), string::toLowerCase(DestEntity:sqlTable)))
                then
                    Attribute:hasForeignKey := true,
                    Attribute:targetRowDoesAlwaysExists := true,
                    Attribute:estimatedNoOfRowsForLink := 1
                end if
            end foreach
        end foreach.

%=====================================================================================================
% Calculate Max no of Rows for Links that are not link to primary key, or has foreign key
%
% Investifate only Entities that are not analysed and links from entities to not analysed entities
% We investigate here only the target table for a link to a given Col (Not primary key atribute)
%=====================================================================================================
predicates
    analyseEstimatedNoOfRowsForLink : (odbcConnection, string DataSourceName).
clauses
    analyseEstimatedNoOfRowsForLink(DataSourceConnection, _DataSourceName) :-
        AttributesToAnalyse =
            [ tuple(Attribute, tuple(TargetTable, TargetCol)) ||
                tuple(_, Entity) in entityMap,
                Entity:isFunc = false,
                (Entity:isView = false or Entity:allowToAnalyzeView = true),
                Entity:isVirtual = false,
                Entity:sqlTable >< "",
                %
                tuple(_, Attribute) in Entity:attributes,
                Attribute:isAnalyzed = false,
                Attribute:hasForeignKey = false,
                Attribute:isLinkToPrimaryKey = false,
                %
                % If it is not link to Key attribute; it has to be a multicol join!
                %2DO: we need to support more cols in join!
                Attribute:multiColJoin = [join(_, TargetCol)],
                DestEntityName = Attribute:referEntity,
                DestEntityName >< "",
                DestEntity = tryGetEntity(DestEntityName),
                DestEntity:isFunc = false,
                DestEntity:isVirtual = false,
                (DestEntity:isView = false or DestEntity:allowToAnalyzeView = true),
                TargetTable = DestEntity:sqlTable
            ],
        TargetTableColPairs = list::removeDuplicates([ Target || tuple(_, Target) in AttributesToAnalyse ]),
        MaxNoOfResultsMap = getEstimatedNoOfResultsForLink(DataSourceConnection, TargetTableColPairs),
        foreach tuple(Attribute, TargetTableColPair) in AttributesToAnalyse do
            Attribute:estimatedNoOfRowsForLink := MaxNoOfResultsMap:get(TargetTableColPair)
        end foreach,
        %
        % Find the Maximum number of rows for any links
        MaxNoOfRowsForAnyLink = varM_integer::new(0),
        foreach tuple(_, Entity) in entityMap do
            foreach tuple(_, Attribute) in Entity:attributes and Attribute:referEntity >< "" do
                if Attribute:estimatedNoOfRowsForLink > MaxNoOfRowsForAnyLink:value then
                    MaxNoOfRowsForAnyLink:value := Attribute:estimatedNoOfRowsForLink
                end if
            end foreach
        end foreach,
        MaxRowsPerKeyForAnyLink = MaxNoOfRowsForAnyLink:value,
        %
        foreach tuple(_, Entity) in entityMap do
            foreach tuple(_, Attribute) in Entity:attributes and Attribute:referEntity >< "" do
                if Attribute:estimatedNoOfRowsForLink < 1 then
                    Attribute:estimatedNoOfRowsForLink := MaxRowsPerKeyForAnyLink
                end if
            end foreach
        end foreach.

constants
    mssql_NoOfResults = "SELECT ISNULL(MAX(V),0) FROM (SELECT COUNT (*) as V FROM [%] WITH(NOLOCK) GROUP BY [%]) tt".
    oracle_NoOfResults = "SELECT COALESCE(MAX(V),0) FROM (SELECT COUNT (*) as V FROM % GROUP BY %) tt".
    % count(*) is bigint in PostgreSQL; cast it so the value is read as an integer like on MS-SQL
    postgresql_NoOfResults = "SELECT CAST(COALESCE(MAX(V),0) AS integer) FROM (SELECT COUNT (*) as V FROM \"%\" GROUP BY \"%\") tt".

predicates
    getEstimatedNoOfResultsForLink : (odbcConnection, tuple{string TargetTable, string TargetCol}*) -> estimatedNoOfResultsForLinkMap.
clauses
    getEstimatedNoOfResultsForLink(_ODBCConnection, []) = estimatedNoOfResultsForLink_Cache :-
        !.
    getEstimatedNoOfResultsForLink(DataSourceConnection, TargetTableColPairs) = estimatedNoOfResultsForLink_Cache :-
        TargetTableColPairsNotAlreadyInvestigated =
            [ TargetTableColPair ||
                TargetTableColPair in TargetTableColPairs,
                not(_ = estimatedNoOfResultsForLink_Cache:tryGet(TargetTableColPair))
            ],
        SQLServerType = getServerType(DataSourceConnection),
        QueryStr =
            if SQLServerType = ms_sql then
                mssql_NoOfResults
            elseif SQLServerType = postgreSql then
                postgresql_NoOfResults
            else
                oracle_NoOfResults
            end if,
        foreach tuple(TargetTable, TargetCol) in TargetTableColPairsNotAlreadyInvestigated do
            StartTime = performanceCounter::getTick(),
            Query = string::format(QueryStr, TargetTable, TargetCol),
            try
                Stmt = DataSourceConnection:execDirect(Query),
                try
                    if SQLServerType = oracle then
                        Stmt:bindCol_integer(1)
                    end if,
                    if not(Stmt:fetch()) then
                        serviceexception::internalError()
                    end if,
                    Count = Stmt:getColumnValue_integer(1),
                    EndTime = performanceCounter::getTick(),
                    ExecTime = (EndTime - StartTime) / 10 ^ 7,
                    log::writef(log::debug, "MaxRows(%.%)=%: %    Time=%", TargetTable, TargetCol, Count, Query, ExecTime),
                    estimatedNoOfResultsForLink_Cache:set(tuple(TargetTable, TargetCol), Count)
                finally
                    Stmt:free()
                end try
            catch TraceId do
                if D = exception::tryGetDescriptor(TraceId, odbc_exception::native) and
                    ErrorDescription = exception::tryGetExtraInfo(D, "ErrorDescription")
                then
                    ErrorMessage = string::write(log::debug, ErrorDescription)
                else
                    ErrorMessage = string::write(log::error, "Problem during Datasource Analysis; probably bad entitymodel?")
                end if,
                exception::continue_definiteUser(TraceId, ErrorMessage)
            end try
        end foreach.

%=====================================================================================================
% See target row might not exist for a link
% We investigate links not to Primary key and not with Foreign Keys
%=====================================================================================================
predicates
    analyseIftargetRowAlwaysExists : (odbcConnection, string DataSourceName).
clauses
    analyseIftargetRowAlwaysExists(DataSourceConnection, _DataSourceName) :-
        AttributesToAnalyse =
            list::removeDuplicates(
                [ tuple(Attribute, tuple(SourceTable, SourceCol, TargetTable, TargetCol)) ||
                    tuple(_, SourceEntity) in entityMap,
                    SourceEntity:isFunc = false,
                    SourceEntity:isVirtual = false,
                    (SourceEntity:isView = false or SourceEntity:allowToAnalyzeView = true),
                    SourceTable = SourceEntity:sqlTable,
                    SourceTable >< "",
                    tuple(_, Attribute) in SourceEntity:attributes,
                    Attribute:isAnalyzed = false,
                    Attribute:hasForeignKey = false,
                    %
                    if Attribute:multiColJoin = [join(SourceCol, _)] then
                    elseif Attribute:multiColJoin = [] then
                        SourceCol = Attribute:sqlCol
                    else
                        % 2DO we must handle Join for multiple cols
                        fail
                    end if,
                    DestEntityName = Attribute:referEntity,
                    DestEntityName >< "",
                    DestEntity = tryGetEntity(DestEntityName),
                    DestEntity:isFunc = false,
                    DestEntity:isVirtual = false,
                    (DestEntity:isView = false or DestEntity:allowToAnalyzeView = true),
                    TargetTable = DestENtity:sqlTable,
                    if Attribute:multiColJoin = [join(_, TargetCol)] then
                    else
                        tuple(_, TargetCol) = tryGetKeyAttribute(DestEntityName)
                    end if
                ]),
        Links = [ tuple(Attribute:isNullable, Link) || tuple(Attribute, Link) in AttributesToAnalyse ],
        TargetRowAlwaysExistsMAP = checkIfTargetRowAlwaysExistsSQL(DataSourceConnection, Links),
        foreach tuple(Attribute, Link) in AttributesToAnalyse do
            Attribute:targetRowDoesAlwaysExists := TargetRowAlwaysExistsMAP:get(Link)
        end foreach.

constants
    mssql_CheckIfTargetRowAlwaysExists =
        "SELECT TOP 1 [%s] FROM [%s] WITH(NOLOCK) WHERE %s [%s] NOT IN (select [%s] from [%s] WITH(NOLOCK) WHERE [%s] IS NOT NULL)".
    oracle_CheckIfTargetRowAlwaysExists = "SELECT count(%) FROM % WHERE rownum=1 AND % % NOT IN (select % from % WHERE % IS NOT NULL)".
    postgresql_CheckIfTargetRowAlwaysExists =
        "SELECT \"%s\" FROM \"%s\" WHERE %s \"%s\" NOT IN (select \"%s\" from \"%s\" WHERE \"%s\" IS NOT NULL) LIMIT 1".

predicates
    checkIfTargetRowAlwaysExistsSQL : (odbcConnection,
        tuple{boolean SrcAttrIsNullable, tuple{string SourceTable, string SourceCol, string TargetTable, string TargetCol}}*)
        -> targetRowAlwaysExistsMap.
clauses
    checkIfTargetRowAlwaysExistsSQL(_ODBCConnection, []) = targetRowAlwaysExists_Cache :-
        !.
    checkIfTargetRowAlwaysExistsSQL(DataSourceConnection, Links) = targetRowAlwaysExists_Cache :-
        LinksNotAlreadyInvestigated =
            [ tuple(SrcAttrIsNullable, Link) ||
                tuple(SrcAttrIsNullable, Link) in Links,
                not(_ = targetRowAlwaysExists_Cache:tryGet(Link))
            ],
        SQLServerType = getServerType(DataSourceConnection),
        SQLQuery =
            if SQLServerType = ms_sql then
                mssql_CheckIfTargetRowAlwaysExists
            elseif SQLServerType = postgreSql then
                postgresql_CheckIfTargetRowAlwaysExists
            else
                oracle_CheckIfTargetRowAlwaysExists
            end if,
        foreach tuple(SrcAttrIsNullable, tuple(SourceTable, SourceCol, TargetTable, TargetCol)) in LinksNotAlreadyInvestigated do
            StartTime = performanceCounter::getTick(),
            CheckIfSrcIsNULL =
                if SQLServerType = ms_sql then
                    if SrcAttrIsNullable = true then
                        string::format("[%] IS NOT NULL and ", SourceCol)
                    else
                        ""
                    end if
                elseif SQLServerType = postgreSql and SrcAttrIsNullable = true then
                    string::format("\"%\" IS NOT NULL and ", SourceCol)
                elseif SrcAttrIsNullable = true then
                    string::format("% IS NOT NULL and ", SourceCol)
                else
                    ""
                end if,
            Query = string::format(SQLQuery, SourceCol, SourceTable, CheckIfSrcIsNULL, SourceCol, TargetCol, TargetTable, TargetCol),
            try
                Stmt = DataSourceConnection:execDirect(Query),
                try
                    if SQLServerType = oracle then
                        Stmt:bindCol_integer(1),
                        if Stmt:fetch() then
                            Count = Stmt:getColumnValue_integer(1),
                            Val = if Count > 0 then false else true end if
                        else
                            Val = true
                        end if
                    else
                        Val = if Stmt:fetch() then false else true end if
                    end if,
                    EndTime = performanceCounter::getTick(),
                    ExecTime = (EndTime - StartTime) / 10 ^ 7,
                    log::writef(log::debug, "AlwaysExist(%.%->%.%)=%: %    Time=%", TargetTable, TargetCol, SourceTable, SourceCol, Val, Query,
                        ExecTime),
                    targetRowAlwaysExists_Cache:set(tuple(SourceTable, SourceCol, TargetTable, TargetCol), Val)
                finally
                    Stmt:free()
                end try
            catch TraceId do
                if D = exception::tryGetDescriptor(TraceId, odbc_exception::native) and
                    ErrorDescription = exception::tryGetExtraInfo(D, "ErrorDescription")
                then
                    ErrorMessage = string::write(log::debug, ErrorDescription)
                else
                    ErrorMessage =
                        string::format(
                            "Problem during Datasource Analysis of '%' reference to '%'; probably bad entitymodel for one of these two Entities? Try Validate ENtity model.",
                            SourceTable, TargetTable)
                end if,
                exception::continue_definiteUser(TraceId, ErrorMessage)
            end try
        end foreach.

%=====================================================================================================
%=====================================================================================================
%           Prepar for Ussage of ENtitymodel for GENSQL.PRO
%=====================================================================================================
%=====================================================================================================
%
facts - preparing
    prepared : boolean := false.
    cs_preparing : criticalSection := criticalSection::new() [immediate].

clauses
    prepareForGenSQL() :-
        cs_preparing:enter(),
        try
            if prepared = false then
                genDefaultPaths(),
                prepared := true
            end if
        finally
            cs_preparing:leave()
        end try.

predicates
    reset_prepareForGenSQL : ().
clauses
    reset_prepareForGenSQL() :-
        cs_preparing:enter(),
        prepared := false,
        cs_preparing:leave().

%=====================================================================================================
%=====================================================================================================
% Generate DefaultPaths
%
% See: https://en.wikipedia.org/wiki/Dijkstra%27s_algorithm
%=====================================================================================================
%=====================================================================================================
%
%
facts - attributePaths
    % These are edited in GUI, and saved together with the entitymodel
    notAllowedPaths : (string* NotAllowedPath).
    correctPaths : (string* NotAllowedPath).
    %
    % This is generated during preparation for optimization purposes
    notAllowedPaths_Reversed : (string* NotAllowedPathReversed).
    correctPaths_Reversed : (string FromEntity, string ToEntity, string* CorrectPathReversed).
    %
    % And this is the result of calculating the shortest paths
    shortestPathMap : mapM{string OriginEntity, reachableEntities ReachableEntities} := mapM_redBlack::new().

predicates
    genDefaultPaths : ().
clauses
    genDefaultPaths() :-
        shortestPathMap:clear(),
        %
        % Find MAx Link Expense
        MaxNoOfRowsForAnyLink = varM_integer::new(0),
        foreach tuple(_, Entity) in entityMap do
            foreach tuple(_, Attribute) in Entity:attributes and Attribute:referEntity >< "" do
                if Attribute:estimatedNoOfRowsForLink > MaxNoOfRowsForAnyLink:value then
                    MaxNoOfRowsForAnyLink:value := Attribute:estimatedNoOfRowsForLink
                end if
            end foreach
        end foreach,
        %
        retractAll(notAllowedPaths_Reversed(_)),
        foreach notAllowedPaths(Path) do
            assert(notAllowedPaths_Reversed(list::reverse(Path)))
        end foreach,
        %
        retractAll(correctPaths_Reversed(_, _, _)),
        foreach correctPaths(Path) and pathCombinations_nd(Path, FromEntity, ToEntity, NewPath) do
            if not(correctPaths_Reversed(FromEntity, ToEntity, _)) then
                assert(correctPaths_Reversed(FromEntity, ToEntity, list::reverse(NewPath)))
            end if
        end foreach,
        %
        foreach tuple(OriginEntityName, OriginEntity) in entityMap do
            Visited = mapM_redBlack::new(),
            visitNextCandidates(Visited, [nextCandidate(OriginEntity, [], [OriginEntityName], false, true, 1, 0)], MaxNoOfRowsForAnyLink:value),
            Visited:removeKey(OriginEntityName),
            if not(Visited:isEmpty()) then
                shortestPathMap:set(OriginEntityName, Visited)
            end if
        end foreach.

predicates
    pathCombinations_nd : (string* Path, string FromEntity [out], string ToEntity [out], string* NewPath [out]) nondeterm.
    pathCombinations1_nd : (string* Path, string FromEntity [out], string ToEntity [out], string* NewPath [out]) nondeterm.
    pathCombinations2_nd : (string* Path, string FromEntity [out], string ToEntity [out], string* NewPath [out]) nondeterm.

clauses
    pathCombinations_nd(Path, FromEntityName, ToEntityName, NewPath) :-
        pathCombinations1_nd(Path, FromEntityName, ToEntityName, NewPath),
        isAllowedPath(NewPath).

    pathCombinations1_nd(Path, FromEntityName, ToEntityName, NewPath) :-
        pathCombinations2_nd(Path, FromEntityName, ToEntityName, NewPath).
    pathCombinations1_nd(Path, FromEntityName, ToEntityName, NewPath) :-
        ReversedPath = genReversedAttribPath(Path, []),
        pathCombinations2_nd(ReversedPath, FromEntityName, ToEntityName, NewPath).

    pathCombinations2_nd(Path, FromEntityName, ToEntityName, Path) :-
        Path = [FromEntityName, _ | _],
        ToEntityName = tryGetReferredEntityNameFromEntityPath(Path).
    pathCombinations2_nd([EntityName, AttributeName | RestPath], FromEntityName, ToEntityName, NewPath) :-
        tuple(ReferEntity, _) = tryGetReferEntity(EntityName, AttributeName),
        pathCombinations2_nd([ReferEntity | RestPath], FromEntityName, ToEntityName, NewPath).
    pathCombinations2_nd(Path, FromEntityName, ToEntityName, NewPath) :-
        ShorterPath = tryDropLastFromPath(Path),
        pathCombinations2_nd(ShorterPath, FromEntityName, ToEntityName, NewPath).

predicates
    isAllowedPath : (string* Path) determ.
clauses
    isAllowedPath([]).
    isAllowedPath([E | RemainingPath]) :-
        notAllowedPaths([E | RemainingNotAllowedPath]),
        hasSameStartPath(RemainingNotAllowedPath, RemainingPath),
        !,
        fail.
    isAllowedPath([_]) :-
        !.
    isAllowedPath([EntityName, AttributeName | RemainingPath]) :-
        Attribute = tryGetAttribute(EntityName, AttributeName),
        ReferedEntityName = Attribute:referEntity,
        isAllowedPath([ReferedEntityName | RemainingPath]).

class predicates
    hasSameStartPath : (string* NotAllowed, string* Path) determ.
clauses
    hasSameStartPath([], _).
    hasSameStartPath([H | T1], [H | T2]) :-
        hasSameStartPath(T1, T2).

class predicates
    tryDropLastFromPath : (string*) -> string* determ.
clauses
    tryDropLastFromPath([_]) = [] :-
        !.
    tryDropLastFromPath([H | T]) = [H | tryDropLastFromPath(T)].

predicates
    genReversedAttribPath : (string* Path, string* BuildUpPath) -> string* ReversePath nondeterm.
clauses
    genReversedAttribPath([E], BuildUpPath) = [E | BuildUpPath] :-
        !.
    genReversedAttribPath([EntityName, AttributeName | RemainingPath], BuildUpPath) = Result :-
        Attribute = getAttribute(EntityName, AttributeName),
        ReferedEntityName = Attribute:referEntity,
        RefeferedEntity = getEntity(ReferedEntityName),
        tuple(AttributeNameForReferredEntity, AttributeForReferredEntity) in RefeferedEntity:attributes,
        AttributeForReferredEntity:referEntity = EntityName,
        Result = genReversedAttribPath([ReferedEntityName | RemainingPath], [AttributeNameForReferredEntity | BuildUpPath]).

domains
    nextCandidate =
        nextCandidate(
            entity Entity,
            ref* Path,
            string* EntityPathReversed,
            boolean PathNullable,
            boolean TargetRowDoesAlwaysExists,
            real EstimatedNoOfRowsForLink,
            integer PathLength).

%The list of Next Candidates is sorted so the nearest is first
predicates
    visitNextCandidates : (reachableEntities Visited, nextCandidate* NextCandidates, integer MaxNoOfRowsForAnyLink).
clauses
    visitNextCandidates(Visited, NextCandidates, MaxNoOfRowsForAnyLink) :-
        [
                nextCandidate(Entity, Path, EntityPath, OldPathIsNullable, OldPathTargetRowDoesAlwaysExists, OldEstimatedNoOfRowsForLink, OldPathLength) |
                RestNextCandidates
            ]
            = NextCandidates,
        !,
        if _ = Visited:tryGet(Entity:name) then
            visitNextCandidates(Visited, RestNextCandidates, MaxNoOfRowsForAnyLink)
        else
            Visited:set(Entity:name,
                tuple(OldPathIsNullable, OldPathTargetRowDoesAlwaysExists, OldEstimatedNoOfRowsForLink, OldPathLength, list::reverse(Path))),
            NewCandidatesFromThisStep =
                [ nextCandidate(ReferEntity, NewRefPath, NewEntityPath, NewIsPathIsNullable, NewPathTargetRowDoesAlwaysExists,
                        NewPathEstimatedNoOfRowsForLink, OldPathLength + 1)
                ||
                    tuple(AttributeName, Attribute) in Entity:attributes,
                    ReferEntityName = Attribute:referEntity,
                    ReferEntityName <> "",
                    ReferEntity = entityMap:tryGet(ReferEntityName),
                    ReferEntity:isFunc = false,
                    (ReferEntity:isView = false or ReferEntity:allowToAnalyzeView = true),
                    ReferEntity:isVirtual = false,
                    not(_ = Visited:tryGet(ReferEntityName)),
                    EstimatedNoOfRowsForLink = Attribute:estimatedNoOfRowsForLink,
                    IsNullable = Attribute:isNullable,
                    NewIsPathIsNullable = if IsNullable = true then true else OldPathIsNullable end if,
                    TargetRowDoesAlwaysExists = Attribute:targetRowDoesAlwaysExists,
                    NewPathTargetRowDoesAlwaysExists = if TargetRowDoesAlwaysExists = true then OldPathTargetRowDoesAlwaysExists else false end if,
                    NewPathEstimatedNoOfRowsForLink = OldEstimatedNoOfRowsForLink * EstimatedNoOfRowsForLink,
                    NewEntityPath = [AttributeName | EntityPath],
                    NewRefPath =
                        [ref(Entity:name, AttributeName, ReferEntity, IsNullable, TargetRowDoesAlwaysExists, EstimatedNoOfRowsForLink) | Path],
                    isCorrectPath(NewEntityPath, NewRefPath, ReferEntityName),
                    not(isNotAllowedPath(NewEntityPath, NewRefPath))
                ],
            if NewCandidatesFromThisStep = [] then
                visitNextCandidates(Visited, RestNextCandidates, MaxNoOfRowsForAnyLink)
            else
                NewNextCandidates =
                    list::sortBy(
                        { (nextCandidate(_, _, _, _Nullable1, _TargetRowDoesAlwaysExists1, EstimatedNoOfRowsForLink1, PathLength1),
                                    nextCandidate(_, _, _, _Nullable2, _TargetRowDoesAlwaysExists2, EstimatedNoOfRowsForLink2, PathLength2)) =
                                CompareResult :-
                            if EstimatedNoOfRowsForLinkCompareResult = ::compare(EstimatedNoOfRowsForLink1, EstimatedNoOfRowsForLink2) and
                                EstimatedNoOfRowsForLinkCompareResult >< equal
                            then
                                CompareResult = EstimatedNoOfRowsForLinkCompareResult
                            else
                                CompareResult = ::compare(PathLength1, PathLength2)
                            end if
                        },
                        list::append(NewCandidatesFromThisStep, RestNextCandidates), ascending),
                visitNextCandidates(Visited, NewNextCandidates, MaxNoOfRowsForAnyLink)
            end if
        end if.
    visitNextCandidates(_, _, __).

predicates
    isNotAllowedPath : (string* NewEntityPathReversed, ref* NewRefPathReversed) determ.
clauses
    isNotAllowedPath(NewEntityPathReversed, NewRefPathReversed) :-
        [ref(EntityName, _, _, _, _, _) | _] == NewRefPathReversed,
        notAllowedPaths_Reversed(NotAllowedPathReversed), %Nondeterm
        pathInPath(EntityName, NotAllowedPathReversed, NewEntityPathReversed, NewRefPathReversed),
        !.

predicates
    isCorrectPath : (string* NewEntityPathReversed, ref* NewRefPathReversed, string ToEntitNamey) determ.
clauses
    isCorrectPath(NewEntityPathReversed, NewRefPathReversed, ToEntityName) :-
        if correctPaths_Reversed(FromEntityName, ToEntityName, CorrectPathReversed) and ref(FromEntityName, _, _, _, _, _) in NewRefPathReversed and
            [ref(EntityName, _, _, _, _, _) | _] == NewRefPathReversed and
            not(pathInPath(EntityName, CorrectPathReversed, NewEntityPathReversed, NewRefPathReversed))
        then
            fail
        end if.

class predicates
    pathInPath : (string EntityName, string* PathReversed, string* NewEntityPathReversed, ref* NewRefPathReversed) determ.
clauses
    % We allow single ENtity as Start
    pathInPath(_, [ENtityNameInsidePath], [ENtityNameInsidePath | _], _) :-
        !,
        fail.
        % But not single ENtity INSIDE path
    pathInPath(_, [ENtityNameInsidePath], [_ | NewEntityPathReversed], [ref(EntityName, _, _, _, _, _) | NewRefPathReversed]) :-
        !,
        restOfPathIsMatching(EntityName, [ENtityNameInsidePath], NewEntityPathReversed, NewRefPathReversed).

    pathInPath(_, [AttributeName | PathReversed], [AttributeName | NewEntityPathReversed], [ref(EntityName, _, _, _, _, _) | NewRefPathReversed]) :-
        !,
        restOfPathIsMatching(EntityName, PathReversed, NewEntityPathReversed, NewRefPathReversed).

    pathInPath(_, PathReversed, [_ | NewEntityPathReversed], [ref(EntityName, _, _, _, _, _) | NewRefPathReversed]) :-
        pathInPath(EntityName, PathReversed, NewEntityPathReversed, NewRefPathReversed).

class predicates
    restOfPathIsMatching : (string EntityName, string* NotAllowedPathReversed, string* NewEntityPathReversed, ref* NewRefPathReversed) determ.
clauses
    restOfPathIsMatching(EntityName, [EntityName], _, _) :-
        !.
    restOfPathIsMatching(_, [AttributeName | NotAllowedPathReversed], [AttributeName | NewEntityPathReversed],
            [ref(EntityName, _, _, _, _, _) | NewRefPathReversed]) :-
        !,
        restOfPathIsMatching(EntityName, NotAllowedPathReversed, NewEntityPathReversed, NewRefPathReversed).

%=====================================================================================================
%=====================================================================================================
% Calculate a Commonroot for a Query
%  Each Attribute reference starts with an Entity, and the input is the list of top entities.
%=====================================================================================================
%=====================================================================================================
clauses
    tryFindCommonRoot([]) = "" :-
        !.
    tryFindCommonRoot([Entity]) = Entity :-
        % If we come with just one entity; we have the result immidiately
        !.
    tryFindCommonRoot(InputEntityList) = FoundCommonRoot :-
        % Otherwith we find ALL entities that can reach the input entity list given; and then return the best
        AllRootCandidates =
            [ tuple(CommonRootName, RefPaths, DataSetNullable, DataSetTargetRowDoesAlwaysExists, DataSetEstimatedNoOfRows, EntitiesInDataset) ||
                %
                tuple(CommonRootName, ReachableEntitiesMap) in shortestPathMap,
                %
                %Unless specified by the user; don't use functions or Views as root
                if CommonRootName in InputEntityList then
                else
                    CommonRoot = getEntity(CommonRootName),
                    CommonRoot:isFunc = false,
                    (CommonRoot:isView = false or CommonRoot:allowToAnalyzeView = true),
                    CommonRoot:isVirtual = false
                end if,
                %
                % Collect the Paths from this CommonRootCandidate to each of the Input Entities
                RefPaths =
                    [ tuple(Nullable, TargetRowDoesAlwaysExists, EstimatedNoOfRows, PathLength, RefPath) ||
                        EntityToReach in InputEntityList,
                        if EntityToReach = CommonRootName then
                            EstimatedNoOfRows = 1,
                            Nullable = false,
                            TargetRowDoesAlwaysExists = true,
                            PathLength = 0,
                            RefPath = []
                        else
                            tuple(Nullable, TargetRowDoesAlwaysExists, EstimatedNoOfRows, PathLength, RefPath) =
                                ReachableEntitiesMap:tryget(EntityToReach)
                        end if
                    ],
                % Check that there is a Path to every Entity in the Input list
                list::length(InputEntityList) = list::length(RefPaths),
                %
                % Construct the Dataset of JOIN's from Common Root to each Entity in the InputEntityList
                DataSet = mapM_redBlack::new(),
                foreach tuple(_, _, _, _, RefPath) in RefPaths do
                    foreach ref(EntityName, _, ReferEntity, Nullable, TargetRowDoesAlwaysExists, EstimatedNoOfRows) in RefPath do
                        if _ = DataSet:tryGet(tuple(EntityName, ReferEntity)) then
                        else
                            DataSet:set(tuple(EntityName, ReferEntity), tuple(Nullable, TargetRowDoesAlwaysExists, EstimatedNoOfRows))
                        end if
                    end foreach
                end foreach,
                %
                % Now calculate the expense of this Dataset
                JOINs = [ V || V = DataSet:getValue_nd() ],
                DataSetNullable = if tuple(true, _, _) in JOINs then true else false end if,
                DataSetTargetRowDoesAlwaysExists = if tuple(false, _, _) in JOINs then false else true end if,
                DataSetEstimatedNoOfRows = list::fold(list::map(JOINs, { (tuple(_, _, V)) = V }), { (V1, V2) = V1 * V2 }, 1),
                EntitiesInDataset = list::length(JOINs)
            ],
        %Now find the best Root Candidate
        AllRootCandidates >< [],
        tuple(FoundCommonRoot, _, _, _, _, _) =
            list::minimumBy(
                { (tuple(_, _, _Nullable1, _TargetRowDoesAlwaysExists1, EstimatedNoOfRowsForLink1, EntitiesInDataset1),
                            tuple(_, _, _Nullable2, _TargetRowDoesAlwaysExists2, EstimatedNoOfRowsForLink2, EntitiesInDataset2)) =
                        CompareResult :-
                    if EstimatedNoOfRowsForLinkCompareResult = ::compare(EstimatedNoOfRowsForLink1, EstimatedNoOfRowsForLink2) and
                        EstimatedNoOfRowsForLinkCompareResult >< equal
                    then
                        CompareResult = EstimatedNoOfRowsForLinkCompareResult
                    else
                        CompareResult = ::compare(EntitiesInDataset1, EntitiesInDataset2)
                    end if
                },
                AllRootCandidates).

clauses
    findCommonRoot(EntityList) =
        tryFindCommonRoot(EntityList) otherwise serviceException::userError("Common Root entity does not exist for the selections").

%=====================================================================================================
% For Attribute references within in the query
% Expand Abreviated Attr references to Path FROM the query dataset
%=====================================================================================================
clauses
    tryMakeFullPathToRoot("", Path) = Path :-
        !.
    tryMakeFullPathToRoot(CommonRoot, [CommonRoot | RestPath]) = [CommonRoot | RestPath] :-
        !.
    tryMakeFullPathToRoot(_, [PredefinedEntity | RestPath]) = [PredefinedEntity | RestPath] :-
        '#' = string::frontChar(PredefinedEntity),
        !.
    tryMakeFullPathToRoot(CommonRoot, [Entity | RestPath]) = FullPath :-
        ReachableEntitiesMap = shortestPathMap:tryGet(CommonRoot),
        tuple(_, _, _, _, Path) = ReachableEntitiesMap:tryget(Entity),
        FullPath = [CommonRoot | list::append([ A || ref(_, A, _, _, _, _) in Path ], RestPath)].

clauses
    makeFullPathToRoot(CommonRoot, AttrRef) =
        tryMakeFullPathToRoot(CommonRoot, AttrRef) otherwise serviceException::userError("Common Root entity does not exist for the selections").

%=====================================================================================================
% Get / Save Correct and NotAllowed Paths
%=====================================================================================================
clauses
    getPaths() = tuple(list::sort(L, ascending), list::sort(L1, ascending)) :-
        L =
            [ NormPath ||
                notAllowedPaths(Path),
                NormPath = string::concatWithDelimiter(Path, ".")
            ],
        L1 =
            [ NormPath ||
                correctPaths(Path),
                NormPath = string::concatWithDelimiter(Path, ".")
            ].

clauses
    updateWrongPathsFromGUI(ODBCConnection, PathsAsString, User) :-
        S = validatePaths(PathsAsString),
        if S >< "" then
            serviceException::frontendError(S)
        else
            updateWrongPaths(PathsAsString),
            saveEntityModel(ODBCConnection, User),
            reset_prepareForGenSQL()
        end if.

clauses
    updateCorrectPathsFromGUI(ODBCConnection, PathsAsString, User) :-
        S = validatePaths(PathsAsString),
        if S >< "" then
            serviceException::frontendError(S)
        else
            updateCorrectPaths(PathsAsString),
            saveEntityModel(ODBCConnection, User),
            reset_prepareForGenSQL()
        end if.

predicates
    updateWrongPaths : (string* PathsAsString).
clauses
    updateWrongPaths(PathsAsString) :-
        retractAll(notAllowedPaths(_)),
        foreach PathAsString in PathsAsString do
            Path = string::split_delimiter(PathAsString, "."),
            assert(notAllowedPaths(Path))
        end foreach.

predicates
    updateCorrectPaths : (string* PathsAsString).
clauses
    updateCorrectPaths(PathsAsString) :-
        retractAll(correctPaths(_)),
        foreach PathAsString in PathsAsString do
            Path = string::split_delimiter(PathAsString, "."),
            assert(correctPaths(Path))
        end foreach.

facts
    correctPaths_Test : (string FromEntity, string ToEntity, string* Path, string* PathDefinition).

predicates
    validatePaths : (string* PathsAsString) -> string ValidationResult.
clauses
    validatePaths(PathsAsString) = Result :-
        S = outputStream_string::new(),
        if list::length(list::removeDuplicates(PathsAsString)) >< list::length(PathsAsString) then
            S:write("<PRE>Path hints contains duplicates</PRE>")
        end if,
        Paths = [ string::split_delimiter(PathAsString, ".") || PathAsString in PathsAsString ],
        foreach Path in Paths do
            if Path = [E] and not(_ = tryGetEntity(E)) then
                S:writef("<PRE>Invalid Entity: %</PRE>", E)
            elseif not(_ = tryGetReferredEntityNameFromEntityPath(Path)) then
                S:writef("<PRE>Invalid Path: %</PRE>", string::concatWithDelimiter(Path, "."))
            end if
        end foreach,
        if S:getString() = "" then
            retractAll(correctPaths_test(_, _, _, _)),
            foreach Path in Paths and pathCombinations_nd(Path, FromEntity, ToEntity, NewPath) do
                if correctPaths_test(FromEntity, ToEntity, PreviousPath, PreviousPathDefinition) then
                    if PreviousPath >< NewPath then
                        S:writef("<PRE>Invalid Path: detected from % to %:\n%  generated  %\n%  generated  %</PRE>", FromEntity, ToEntity,
                            string::concatWithDelimiter(Path, "."), string::concatWithDelimiter(NewPath, "."),
                            string::concatWithDelimiter(PreviousPathDefinition, "."), string::concatWithDelimiter(PreviousPath, "."))
                    end if
                else
                    assert(correctPaths_test(FromEntity, ToEntity, NewPath, Path))
                end if
            end foreach
        end if,
        Result = S:getString(),
        S:close().

%=====================================================================================================
% Small utility predicates for handling of Attribute Refferences Paths
%=====================================================================================================
clauses
    tryGetAttributeFromPath([EntityName, AttributeName]) = getAttribute(EntityName, AttributeName) :-
        !.
    tryGetAttributeFromPath([Entity, Attrib | Rest]) = getAttributeFromPath([DestEntity | Rest]) :-
        tuple(DestEntity, _) = tryGetReferEntity(Entity, Attrib),
        !.

clauses
    getAttributeFromPath(AttributeRef) = tryGetAttributeFromPath(AttributeRef) otherwise serviceException::internalError().

clauses
    tryGetReferredEntityNameFromEntityPath([Entity]) = Entity.
    tryGetReferredEntityNameFromEntityPath([Entity, Attrib | Rest]) = tryGetReferredEntityNameFromEntityPath([DestEntity | Rest]) :-
        tuple(DestEntity, _) = tryGetReferEntity(Entity, Attrib).

clauses
    getReferredEntityNameFromEntityPath(EntityRef) =
        tryGetReferredEntityNameFromEntityPath(EntityRef) otherwise serviceException::userErrorf("Wrong attribute reference: %", EntityRef).

%=====================================================================================================
% Diff between entity models
%=====================================================================================================
clauses
    diff(ConnectionString, EMFileBase, DataSourceNameOrEMFileNew, UseDataSourceName) :-
        if UseDataSourceName = true then
            ODBCConnection = dbManagement::openNoCheck(ConnectionString),
            if DataSourceID = tryGetIDByName(ODBCConnection, DataSourceNameOrEMFileNew) then
                EMCurrent1 = getEntityModelFromDB(ODBCConnection, DataSourceID),
                EMCurrent11 = getEntityModelFromDB(ODBCConnection, DataSourceID)
            else
                log::write(log::error, string::format("Unknown Data Source Name: %s", DataSourceNameOrEMFileNew)),
                windowsAPI::exitProcess(1)
            end if
        else
            if not(file::existExactFile(DataSourceNameOrEMFileNew)) then
                log::write(log::error, string::format("File %s does not exist", DataSourceNameOrEMFileNew)),
                windowsAPI::exitProcess(1)
            end if,
            SNew = file::readString(DataSourceNameOrEMFileNew),
            JSONNew = json::fromString(SNew),
            EMCurrent1 = newByJSON(-1, getEntityModelFromExportedFile(JSONNew)),
            EMCurrent11 = newByJSON(-1, getEntityModelFromExportedFile(JSONNew))
        end if,
        if not(file::existExactFile(EMFileBase)) then
            log::write(log::error, string::format("File %s does not exist", EMFileBase))
        else
            SBase = file::readString(EMFileBase),
            JSONBase = json::fromString(SBase),
            EMBase21 = newByJSON(-1, getEntityModelFromExportedFile(JSONBase)),
            MissedEntitiesFromBase = getMissedEntitiesFromBase(EMCurrent1, EMBase21),
            EMBase22 = newByJSON(-1, getEntityModelFromExportedFile(JSONBase)),
            MissedEntitiesFromCurrent = getMissedEntitiesFromCurrent(EMCurrent1, EMBase22),
            EMBase23 = newByJSON(-1, getEntityModelFromExportedFile(JSONBase)),
            DifferentEntities = getDifferentEntities(EMCurrent11, EMBase23),
            JSONObject = jsonObject::new(),
            JSONObject:set_object("Delete", MissedEntitiesFromCurrent),
            JSONObject:set_object("Add", MissedEntitiesFromBase),
            DifferentEntitiesArray = DifferentEntities:get_array("Different"),
            JSONObject:set_array("Different", DifferentEntitiesArray),
            console::nl(),
            console::write(JSONObject:asString())
        end if.

clauses
    addDiff(ConnectionString, EMFileBase, DataSourceName, Override) :-
        ODBCConnection = dbManagement::openNoCheck(ConnectionString),
        if DataSourceID = tryGetIDByName(ODBCConnection, DataSourceName) then
            EMCurrent = getEntityModelFromDB(ODBCConnection, DataSourceID),
            EMCurrent1 = getEntityModelFromDB(ODBCConnection, DataSourceID),
            EMCurrent2 = getEntityModelFromDB(ODBCConnection, DataSourceID)
        else
            log::write(log::error, string::format("Unknown Data Source Name: %s", DataSourceName)),
            windowsAPI::exitProcess(1)
        end if,
        if not(file::existExactFile(EMFileBase)) then
            log::write(log::error, string::format("File %s does not exist", EMFileBase))
        else
            tuple(_, EntityMap, _) = EMCurrent:getfacts(),
            SBase = file::readString(EMFileBase),
            JSONBase = json::fromString(SBase),
            EMBase = newByJSON(-1, getEntityModelFromExportedFile(JSONBase)),
            MissedEntitiesFromCurrent = getMissedEntitiesFromCurrent(EMCurrent1, EMBase),
            EMDiffEntityMap = getEntityModelFromJSON(DataSourceId, MissedEntitiesFromCurrent),
            EMDiff = newByJSON(DataSourceId, MissedEntitiesFromCurrent),
            foreach KeyName in EMDiffEntityMap:keyList do
                EntityMap:set(KeyName, EMDiff:getEntity(KeyName)),
                EMCurrent:getEntityNamesMap():set(string::toLowerCase(KeyName), KeyName)
            end foreach,
            if Override = true then
                ExistingEntitiesFromBase = getExistingEntitiesFromBase(EMCurrent2, EMBase),
                EMExistingEntityMap = getEntityModelFromJSON(DataSourceId, ExistingEntitiesFromBase),
                EMExistingDiff = newByJSON(DataSourceId, ExistingEntitiesFromBase),
                foreach KeyNameExisting in EMExistingEntityMap:keyList do
                    EntityMap:set(KeyNameExisting, EMExistingDiff:getEntity(KeyNameExisting)),
                    EMCurrent:getEntityNamesMap():set(string::toLowerCase(KeyNameExisting), KeyNameExisting)
                end foreach
            end if,
            % min() instead of TOP 1 ... ORDER BY: valid on MS-SQL, Oracle and PostgreSQL
            UserID = getUserId(ODBCConnection, "SELECT coalesce(min(userID), -1) FROM wwUsers"),
            EMCurrent:saveEntityModel(ODBCConnection, UserID),
            log::write(log::debug,
                string::format("Entity model differences added from '%s' file to the '%s' data source", EMFileBase, DataSourceName))
        end if.

class predicates
    getUserId : (odbcConnection ODBCCOnnection, string SQL) -> integer UserID.
clauses
    getUserId(ODBCConnection, SQL) = UserID :-
        Stmt = ODBCConnection:execDirect(SQL),
        Stmt:bindCol_integer(1),
        try
            UserID = if Stmt:fetch() then Stmt:getColumnValue_integer(1) else -1 end if
        finally
            Stmt:free()
        end try.

class predicates
    getEntityModelFromExportedFile : (jsonValue JSONValue) -> jsonObject.
clauses
    getEntityModelFromExportedFile(JSONValue) = EntityModel :-
        if o(O1) = JSONVALUE and Array = O1:tryGet_array(importExport::section_entityModels) and Array = [o(O2)] and
            O3 = O2:tryGet_object("EntityModel")
        then
            EntityModel = O3
        else
            serviceException::userError("Diff is invalid")
        end if.

class predicates
    getMissedEntitiesFromBase : (entityModel CurrentEM, entityModel BaseEM) -> jsonObject MissedEntities.
clauses
    getMissedEntitiesFromBase(CurrentEM, BaseEM) = MissedEntities :-
        tuple(_, EntityMapCurrent, _) = CurrentEM:getfacts(),
        tuple(_, EntityBase, _) = BaseEM:getfacts(),
        MissedEntitiesInEM2 =
            [ tuple(EntityName, Entity) ||
                tuple(EntityName, Entity) in EntityMapCurrent,
                '#' <> string::frontChar(EntityName),
                not(tuple(EntityName, _) in EntityBase)
            ],
        EntityBase:clear(),
        foreach tuple(EN, E) in MissedEntitiesInEM2 do
            EntityBase:set(EN, E)
        end foreach,
        MissedEntities = BaseEM:getEntityModelAsJSON().

class predicates
    getMissedEntitiesFromCurrent : (entityModel CurrentEM, entityModel BaseEM) -> jsonObject MissedEntities.
clauses
    getMissedEntitiesFromCurrent(CurrentEM, BaseEM) = MissedEntities :-
        tuple(_, EntityMapCurrent, _) = CurrentEM:getfacts(),
        tuple(_, EntityBase, _) = BaseEM:getfacts(),
        MissedEntitiesInEM1 =
            [ tuple(EntityName, Entity) ||
                tuple(EntityName, Entity) in EntityBase,
                '#' <> string::frontChar(EntityName),
                not(tuple(EntityName, _) in EntityMapCurrent)
            ],
        EntityMapCurrent:clear(),
        foreach tuple(EN, E) in MissedEntitiesInEM1 do
            EntityMapCurrent:set(EN, E)
        end foreach,
        MissedEntities = CurrentEM:getEntityModelAsJSON().

class predicates
    getExistingEntitiesFromBase : (entityModel CurrentEM, entityModel BaseEM) -> jsonObject ExistingEntities.
clauses
    getExistingEntitiesFromBase(CurrentEM, BaseEM) = ExistingEntities :-
        tuple(_, EntityMapCurrent, _) = CurrentEM:getfacts(),
        tuple(_, EntityBase, _) = BaseEM:getfacts(),
        ExistingEntitiesInEM1 =
            [ tuple(EntityName, Entity) ||
                tuple(EntityName, Entity) in EntityMapCurrent,
                '#' <> string::frontChar(EntityName),
                tuple(EntityName, _) in EntityBase
            ],
        EntityBase:clear(),
        foreach tuple(EN, E) in ExistingEntitiesInEM1 do
            EntityBase:set(EN, E)
        end foreach,
        ExistingEntities = BaseEM:getEntityModelAsJSON().

class predicates
    getDifferentEntities : (entityModel EM1, entityModel EM2) -> jsonObject DifferentEntities.
clauses
    getDifferentEntities(EM1, EM2) = DifferentEntities :-
        tuple(_, EntityMap1, _) = EM1:getfacts(),
        tuple(_, EntityMap2, _) = EM2:getfacts(),
        DifferentEntitiesList =
            [ tuple(EntityName, Entity) ||
                tuple(EntityName, Entity1) in EntityMap1,
                tuple(EntityName, Entity2) in EntityMap2,
                '#' <> string::frontChar(EntityName),
                Entity = getEntityDifference(Entity1, Entity2)
            ],
        EntityList = [ s(EntityName) || tuple(EntityName, _Entity) in DifferentEntitiesList ],
        DifferentEntities = jsonObject::new(),
        DifferentEntities:set_array("Different", EntityList).

class predicates
    getEntityDifference : (entity Entity1, entity Entity2) -> entity Entity determ.
clauses
    getEntityDifference(Entity1, Entity2) = Entity1 :-
        Entity1:sqlTable <> Entity2:sqlTable.

end implement entityModel
