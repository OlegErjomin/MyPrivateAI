% Copyright PDC

namespace wwPlatform

implement jsonWithAQL
    open core, json, pfc\log

%=====================================================================================================
% Process JSONValue for AQL Attribute references
% the teserved property for this is "attribute"
% If the "datasourceID" attribute is found at same and higher level, then this defines the Datasource ID.
%=====================================================================================================
domains
    nodereftype =
        p(string PropertyName);
        a.
    path = nodereftype*.

class facts
    attributeref : (path).
    themeref : (path).
    workspaceref : (path).
    folderref : (path).
    htmlref : (path).
    datasourceref : (path).
    workspacerefinimport : (path).

clauses
    themeref([p("_keys"), p("theme")]).
    themeref([p("_keys"), p("themeinner")]).

clauses
    workspaceref([p("workspace"), p("workspace"), p("pdc-widget-workspace")]).
    workspaceref([p("drill-through-workspace-id"), p("_custom"), p("theme")]).

clauses
    workspacerefinimport([p("workspace"), p("workspace"), p("workspace"), p("pdc-widget-workspace")]).

clauses
    folderref([p("folder"), p("pdc-widget-folder-ws"), p("values"), a, p("widgets")]).

clauses
    htmlref([p("html"), p("pdc-widget-html")]).

clauses
    datasourceref([p("dataSourceID"), a, p("entities-model-color-mapping")]).
    datasourceref([p("dataSourceID"), a, p("attrQueries"), p("attrQueryMulti"), p("pdc-widget-chart")]).
    datasourceref([p("dataSourceID"), a, p("dataQuery"), a, p("chartConstantLines"), p("pdc-widget-chart")]).
    datasourceref([p("dataSourceID"), a, p("dataQueryStart"), a, p("chartStrips"), p("pdc-widget-chart")]).
    datasourceref([p("dataSourceID"), a, p("dataQueryEnd"), a, p("chartStrips"), p("pdc-widget-chart")]).
    datasourceref([p("dataSourceID"), p("dataProperties"), p("pdc-widget-pivot")]).
    datasourceref([p("dataSourceID"), a, p("attributes"), p("pdc-widget-filter-attributes")]).
    datasourceref([p("dataSourceID"), p("gaugeFromToField"), p("pdc-widget-gauge")]).
    datasourceref([p("dataSourceID"), a, p("values"), p("pdc-widget-gauge")]).
    datasourceref([p("dataSourceID"), a, p("layers"), p("pdc-widget-gis")]).
    datasourceref([p("dataSourceID"), p("dataProperties"), p("pdc-widget-grid")]).
    datasourceref([p("dataSourceID"), a, p("values"), p("pdc-widget-kpi")]).
    datasourceref([p("dataSourceID"), p("pdc-widget-data-edit")]).
    datasourceref([p("dataSourceID"), p("pdc-widget-data-edit-dialog")]).
    datasourceref([p("dataSourceID"), p("dataScheduler"), p("pdc-widget-gantt")]).
    datasourceref([p("dataSourceID"), a, p("schedulerResources"), p("pdc-widget-gantt")]).
    datasourceref([p("dataSourceID"), a, p("dataCard"), p("pdc-widget-cards")]).
    datasourceref([p("dataSourceID1"), a, p("dataCard"), p("pdc-widget-cards")]).
    datasourceref([p("dataSourceID"), p("dataCard"), a, p("multiCard"), p("pdc-widget-cards2")]).
    datasourceref([p("dataSourceID1"), p("dataCard"), a, p("multiCard"), p("pdc-widget-cards2")]).
    datasourceref([p("dataSourceID"), p("diagramData"), p("pdc-widget-diagram")]).
    datasourceref([p("dataSourceID"), p("attributeRoles"), p("pdc-helpesk-widget-onduty-supporter")]).
    datasourceref([p("dataSourceID"), p("attributeRoles"), p("pdc-helpdesk-issue-grid")]).
    datasourceref([p("dataSourceID"), p("dataProperties"), p("pdc-helpdesk-issue-grid")]).
    datasourceref([p("dataSourceID"), p("AGattributeRoles"), p("pdc-helpesk-widget-actions")]).
    datasourceref([p("dataSourceID"), p("attributeRoles"), p("pdc-helpesk-widget-actions")]).
    datasourceref([p("dataSourceID"), p("AGattributeRoles"), p("pdc-widget-release-notes")]).
    datasourceref([p("dataSourceID"), p("attributeRoles"), p("pdc-widget-release-notes")]).
    datasourceref([p("dataSourceID"), a, p("dataQueries"), p("add"), p("customizedEditing"), p("entitiesTree"), p("pdc-widget-data-edit")]).
    datasourceref([p("dataSourceID"), a, p("dataQueries"), p("edit"), p("customizedEditing"), p("entitiesTree"), p("pdc-widget-data-edit")]).
    datasourceref([
                p("dataSourceID"),
                a,
                p("dataQueries"),
                p("edit"),
                p("customizedEditing"),
                a,
                p("relations"),
                p("entitiesTree"),
                p("pdc-widget-data-edit")
            ]).
    datasourceref([p("dataSourceID"), a, p("values"), p("pdc-widget-half-pivot-grid")]).
    datasourceref([p("dataSourceID"), p("dataProperties_Periods"), p("pdc-widget-calendar")]).
    datasourceref([p("dataSourceID"), p("dataProperties_DaysSummary"), p("pdc-widget-calendar")]).
        % Note, we do not speciy Path for dataSourceID in statestorage since this is not Exported....

clauses
    %
    % Statestorage
    attributeref([p("attribute"), a, p("1"), p("attributesFilter"), p("business-intelligence"), p("state")]).
        %
        % Attribute references in Local filters
    attributeref([p("attribute"), a, p("attrQueryFilter")]).
    attributeref([p("attribute"), a, p("attrQueryFilter1")]).
    attributeref([p("attribute"), a, p("filter")]).
    attributeref([p("attribute"), a, p("left")]).
    attributeref([p("attribute"), a, p("right")]).
        %
        % Theme color mapping
    attributeref([p("attribute"), a, p("entities-model-color-mapping"), p("_custom")]).
    attributeref([p("attribute"), a, p("entities-model-color-mapping")]).
        %
        %Gauges
    attributeref([p("attribute"), p("endValueLookup"), p("pdc-widget-gauge")]).
    attributeref([p("attribute"), p("endValueLookup"), p("gaugeFromToField"), p("pdc-widget-gauge")]).
    attributeref([p("attribute"), p("startValueLookup"), p("gaugeFromToField"), p("pdc-widget-gauge")]).
    attributeref([p("attribute"), p("startValueLookup"), p("pdc-widget-gauge")]).
    attributeref([p("attribute"), p("attribute"), a, p("values"), p("pdc-widget-gauge")]).
    attributeref([p("attribute"), a, p("filters"), p("startValueLookup"), p("gaugeFromToField"), p("pdc-widget-gauge")]).
    attributeref([p("attribute"), a, p("filters"), p("endValueLookup"), p("gaugeFromToField"), p("pdc-widget-gauge")]).
    attributeref([p("queryRootEntity"), a, p("values"), p("pdc-widget-gauge")]).
        %
        %Attribute filter
    attributeref([p("attribute"), a, p("attributes"), a, p("attributes"), p("pdc-widget-filter-attributes")]).
    attributeref([p("attribute"), p("dataQuery"), p("options"), a, p("attributes"), a, p("attributes"), p("pdc-widget-filter-attributes")]).
    attributeref([
                p("attribute"),
                p("attributeToShow"),
                p("dataQuery"),
                p("options"),
                a,
                p("attributes"),
                a,
                p("attributes"),
                p("pdc-widget-filter-attributes")
            ]).
    attributeref([
                p("attribute"),
                p("idAttribute"),
                p("dataQuery"),
                p("options"),
                a,
                p("attributes"),
                a,
                p("attributes"),
                p("pdc-widget-filter-attributes")
            ]).
    attributeref([p("attribute"), p("defaultValueDataQuery"), p("options"), a, p("attributes"), a, p("attributes"), p("pdc-widget-filter-attributes")]).
    attributeref([
                p("attribute"),
                p("attributeToShow"),
                p("defaultValueDataQuery"),
                p("options"),
                a,
                p("attributes"),
                a,
                p("attributes"),
                p("pdc-widget-filter-attributes")
            ]).
        %
        % Chart widget
    attributeref([p("attribute"), a, p("dataDescriptor"), a, p("attrQueries"), p("attrQueryMulti"), p("pdc-widget-chart")]).
    attributeref([p("attribute"), p("clickToFilterAttribute"), a, p("dataDescriptor"), a, p("attrQueries"), p("attrQueryMulti"), p("pdc-widget-chart")
            ]).
    attributeref([p("attribute"), p("attribute"), a, p("dataQuery"), a, p("chartConstantLines"), p("pdc-widget-chart")]).
    attributeref([p("attribute"), p("attribute"), a, p("dataQueryStart"), a, p("chartStrips"), p("pdc-widget-chart")]).
    attributeref([p("attribute"), p("attribute"), a, p("dataQueryEnd"), a, p("chartStrips"), p("pdc-widget-chart")]).
    attributeref([p("queryRootEntity"), p("parameters"), a, p("attrQueries"), p("attrQueryMulti"), p("pdc-widget-chart")]).
    attributeref([
                p("attribute"),
                p("attribute"),
                a,
                p("dataQuery"),
                a,
                p("widget-chart-var-AxisConstantLines-ActualConstantLines"),
                p("_custom"),
                p("theme"),
                p("pdc-widget-chart")
            ]).
    attributeref([
                p("attribute"),
                p("attribute"),
                a,
                p("dataQueryStart"),
                a,
                p("widget-chart-var-AxisStrips-ActualStrips"),
                p("_custom"),
                p("theme"),
                p("pdc-widget-chart")
            ]).
    attributeref([
                p("attribute"),
                p("attribute"),
                a,
                p("dataQueryEnd"),
                a,
                p("widget-chart-var-AxisStrips-ActualStrips"),
                p("_custom"),
                p("theme"),
                p("pdc-widget-chart")
            ]).
        %
        %Grid
    attributeref([p("attribute"), a, p("attrQuery"), p("dataProperties"), p("pdc-widget-grid")]).
    attributeref([p("attribute"), p("clickToFilterAttribute"), a, p("attrQuery"), p("dataProperties"), p("pdc-widget-grid")]).
    attributeref([p("queryRootEntity"), p("dataProperties"), p("pdc-widget-grid")]).
        %
        %KPI
    attributeref([p("attribute"), p("attribute"), a, p("values"), p("pdc-widget-kpi")]).
    attributeref([p("queryRootEntity"), a, p("values"), p("pdc-widget-kpi")]).
        %
        % data edit is Special ...
        %
        %GIS
    attributeref([p("attribute"), p("areaAutoColor"), p("attrQuery"), a, p("layers"), p("pdc-widget-gis")]).
    attributeref([p("attribute"), p("autoColor"), p("attrQuery"), a, p("layers"), p("pdc-widget-gis")]).
    attributeref([p("attribute"), p("autoSize"), p("attrQuery"), a, p("layers"), p("pdc-widget-gis")]).
    attributeref([p("attribute"), p("destinationLatitude"), p("attrQuery"), a, p("layers"), p("pdc-widget-gis")]).
    attributeref([p("attribute"), p("destinationLongitude"), p("attrQuery"), a, p("layers"), p("pdc-widget-gis")]).
    attributeref([p("attribute"), p("latitude"), p("attrQuery"), a, p("layers"), p("pdc-widget-gis")]).
    attributeref([p("attribute"), p("longitude"), p("attrQuery"), a, p("layers"), p("pdc-widget-gis")]).
    attributeref([p("attribute"), p("pieArgument"), p("attrQuery"), a, p("layers"), p("pdc-widget-gis")]).
    attributeref([p("attribute"), p("pieValue"), p("attrQuery"), a, p("layers"), p("pdc-widget-gis")]).
    attributeref([p("attribute"), p("pointDGrouping"), p("attrQuery"), a, p("layers"), p("pdc-widget-gis")]).
    attributeref([p("attribute"), p("pointSGrouping"), p("attrQuery"), a, p("layers"), p("pdc-widget-gis")]).
    attributeref([p("attribute"), p("sourceLatitude"), p("attrQuery"), a, p("layers"), p("pdc-widget-gis")]).
    attributeref([p("attribute"), p("sourceLongitude"), p("attrQuery"), a, p("layers"), p("pdc-widget-gis")]).
    attributeref([p("attribute"), p("iconAttr"), p("attrQuery"), a, p("layers"), p("pdc-widget-gis")]).
    attributeref([p("attribute"), p("pointGrouping"), p("attrQuery"), a, p("layers"), p("pdc-widget-gis")]).
    attributeref([p("attribute"), p("text"), p("attrQuery"), a, p("layers"), p("pdc-widget-gis")]).
    attributeref([p("attribute"), p("polygonidentifier"), p("attrQuery"), a, p("layers"), p("pdc-widget-gis")]).
    attributeref([p("attribute"), p("orderpointsby"), p("attrQuery"), a, p("layers"), p("pdc-widget-gis")]).
    attributeref([p("attribute"), p("kmlAttr"), p("attrQuery"), a, p("layers"), p("pdc-widget-gis")]).
    attributeref([p("attribute"), a, p("popup"), a, p("layers"), p("pdc-widget-gis")]).
    attributeref([p("queryRootEntity"), a, p("layers"), p("pdc-widget-gis")]).
        %
        %Card
    attributeref([p("attribute"), a, p("attrQuery"), a, p("dataCard"), p("pdc-widget-cards")]).
    attributeref([p("attribute"), a, p("attrQuery1"), a, p("dataCard"), p("pdc-widget-cards")]).
        %
        %Gantt
    attributeref([p("attribute"), a, p("attrQuery"), p("dataScheduler"), p("pdc-widget-gantt")]).
    attributeref([p("attribute"), a, p("attrQuery"), a, p("schedulerResources"), p("pdc-widget-gantt")]).
        %
        %Pivot
    attributeref([p("attribute"), a, p("attrQuery"), p("dataProperties"), p("pdc-widget-pivot")]).
    attributeref([p("attribute"), p("clickToFilterAttribute"), a, p("attrQuery"), p("dataProperties"), p("pdc-widget-pivot")]).
    attributeref([p("queryRootEntity"), p("dataProperties"), p("pdc-widget-pivot")]).
        %
        %New Card
    attributeref([p("attribute"), a, p("attrQuery"), p("dataCard"), a, p("multiCard"), p("pdc-widget-cards2")]).
    attributeref([p("attribute"), a, p("attrQuery1"), p("dataCard"), a, p("multiCard"), p("pdc-widget-cards2")]).
    attributeref([p("queryRootEntity"), p("dataCard"), a, p("multiCard"), p("pdc-widget-cards2")]).
        %
        % Sunkey Diagram
    attributeref([p("attribute"), a, p("attributes"), p("data"), p("diagramData"), p("pdc-widget-diagram")]).
        %
        % Release Notes
    attributeref([p("attribute"), a, p("roles"), p("attributeRoles"), p("pdc-widget-release-notes")]).
    attributeref([p("attribute"), a, p("roles"), p("AGattributeRoles"), p("pdc-widget-release-notes")]).
        %
        % Half-Pivot-Grid
    attributeref([p("attribute"), p("dataAttribute"), a, p("values"), p("pdc-widget-half-pivot-grid")]).
    attributeref([p("attribute"), p("groupingAttribute"), a, p("values"), p("pdc-widget-half-pivot-grid")]).
    attributeref([p("queryRootEntity"), a, p("values"), p("pdc-widget-half-pivot-grid")]).
    attributeref([p("attribute"), a, p("filters"), p("localFilter"), a, p("values"), p("pdc-widget-half-pivot-grid")]).
        %
        % Calendar
    attributeref([p("queryRootEntity"), p("dataProperties_DaysSummary"), p("pdc-widget-calendar")]).
    attributeref([p("attribute"), a, p("attrQuery"), p("dataProperties_DaysSummary"), p("pdc-widget-calendar")]).
    attributeref([p("queryRootEntity"), p("dataProperties_Periods"), p("pdc-widget-calendar")]).
    attributeref([p("attribute"), a, p("attrQuery"), p("dataProperties_Periods"), p("pdc-widget-calendar")]).
    attributeref([p("queryRootEntity"), p("dataProperties_Holidays"), p("pdc-widget-calendar")]).
    attributeref([p("attribute"), a, p("attrQuery"), p("dataProperties_Holidays"), p("pdc-widget-calendar")]).
    attributeref([p("queryRootEntity"), p("widget-calendar-markers-dataQuery")]).
    attributeref([p("attribute"), a, p("attrQuery"), p("widget-calendar-markers-dataQuery")]).
    attributeref([p("attribute"), a, p("widget-calendar-markers")]).
        %
        % Data Edit: special handling

%=====================================================================================================
% Check to see if Current path is within the defined paths
%=====================================================================================================
class predicates
    pathIsFound : (path LocationDefinitionPath, path SeenPath) determ.
clauses
    pathIsFound([], _).

    pathIsFound([H | T1], [H | T2]) :-
        pathIsFound(T1, T2).

%=====================================================================================================
% Walk recursive down through the JSON structure, path specifications identify the locations for actions
% Actions are: Validate, Rename, Export, Import, Migrate
%=====================================================================================================
domains
    processCallback = (integer DataSourceID, string Name, jsonValue Val, jsonObject O, path, string* NestedWidgets, string WidgetName) determ.
    htmlProcessCallback = (jsonValue Val, varM_boolean ProcessedFlag).

class predicates
    processJSON : (odbcConnection ODBCConnection, processCallback, jsonValue, string* NestedWidgets, string ObjectType, string WidgetName = "").
    processHtml : (htmlProcessCallback, jsonObject O).

clauses
    processJSON(ODBCConnection, CallBack, JSON, NestedWidgets, ObjectType, WidgetName) :-
        processJSON(ODBCConnection, CallBack, 0, JSON, [], NestedWidgets, ObjectType, WidgetName).

class predicates
    processJSON : (odbcConnection ODBCConnection, processCallback, integer DataSourceId, jsonValue, path, string* NestedWidgets, string ObjectType,
        string WidgetName).
clauses
    processJSON(ODBCConnection, CallBack, OldDataSourceId, o(O), Path, NestedWidgets, ObjectType, WidgetName) :-
        !,
        if json::r(NewDataSourceIDReal) = O:tryGet("dataSourceID") and NewDataSourceID = math::round(NewDataSourceIDReal) then
        else
            NewDataSourceID = OldDataSourceId
        end if,
        foreach tuple(Name, Val) = O:getAll_nd() do
            NW =
                if Val = o(Obj) and s(N) = Obj:tryGet("name") and
                    Name in
                        [
                            "pdc-widget-multiple",
                            "pdc-widget-pivot",
                            "pdc-widget-chart",
                            "pdc-widget-grid",
                            "pdc-widget-gis",
                            "pdc-widget-gauge",
                            "pdc-widget-cards",
                            "pdc-widget-cards2",
                            "pdc-widget-gantt",
                            "pdc-widget-kpi",
                            "pdc-widget-html",
                            "pdc-widget-drill-down",
                            "pdc-widget-data-edit",
                            "pdc-widget-data-edit-dialog",
                            "pdc-widget-half-pivot-grid",
                            "pdc-widget-calendar"
                        ]
                then
                    [N | NestedWidgets]
                else
                    NestedWidgets
                end if,
            WidgetName1 = if Name = "pdc-widget-filter-attributes" then "Attribute Filter" elseif WidgetName <> "" then WidgetName else "" end if,
            if pathIsFound([p("htmlTemplate")], Path) then
                processHTML(
                    { (JSONValue, ProcessedFlag) :-
                        processJSON(ODBCConnection, CallBack, JSONValue, NestedWidgets, ObjectType, WidgetName),
                        ProcessedFlag:value := true
                    },
                    O)
            elseif pathIsFound([p("pdc-widget-html")], Path) then
                if o(O2) = O:tryGet("html") then
                    processHTML(
                        { (JSONValue, ProcessedFlag) :-
                            processJSON(ODBCConnection, CallBack, JSONValue, NestedWidgets, ObjectType, WidgetName),
                            ProcessedFlag:value := true
                        },
                        O2)
                end if
            end if,
            if CallBack(NewDataSourceID, Name, VAL, O, Path, NW, WidgetName1) then
            else
                processJSON(ODBCConnection, CallBack, NewDataSourceID, Val, [p(Name) | Path], NW, ObjectType, WidgetName1)
            end if
        end foreach.

    processJSON(ODBCConnection, CallBack, DataSourceId, a(Array), Path, NestedWidgets, ObjectType, WidgetName) :-
        !,
        foreach Val in Array do
            processJSON(ODBCConnection, CallBack, DataSourceId, Val, [a | Path], NestedWidgets, ObjectType, WidgetName)
        end foreach.

    processJSON(_, _, _, _, _, _, _, _).

%=====================================================================================================
% Rename attribute references and datasources in HTML template
%=====================================================================================================
constants
    startText : string = "__WIDGET_CONFIG_START__".
    endText : string = "__WIDGET_CONFIG_END__".

clauses
    processHTML(CallBack, Object) :-
        if s(Text) = Object:tryGet("text") then
            NewText = varM{string}::new(""),
            IsFirst = varM_boolean::new(true),
            ProcessedFlag = varM_boolean::new(false),
            L = string::split_delimiter(Text, startText),
            if list::length(L) > 1 then
                foreach Elem in L do
                    if IsFirst:value = false then
                        NewText:value := string::concat(NewText:value, startText)
                    end if,
                    IsFirst:value := false,
                    L1 = string::split_delimiter(Elem, endText),
                    Len = list::length(L1),
                    if Len = 1 then
                        L1 == [E],
                        NewText:value := string::concat(NewText:value, E)
                    elseif Len = 2 then
                        L1 == [TemplateTextBase64Old, E2],
                        if TemplateTextBase64Old <> "" then
                            TemplateTextOld = binary::fromBinary_utf8(cryptography::base64_decode(TemplateTextBase64Old)),
                            JSONValue = json::fromString(TemplateTextOld),
                            Callback(JSONValue, ProcessedFlag),
                            if ProcessedFlag:value = true then
                                TemplateTextNew = json::asString(JSONValue),
                                TemplateTextBase64New = cryptography::base64_encode(binary::mkBinary_utf8(TemplateTextNew))
                            else
                                TemplateTextBase64New = TemplateTextBase64Old
                            end if
                        else
                            TemplateTextBase64New = TemplateTextBase64Old
                        end if,
                        NewText:value := string::concat(NewText:value, TemplateTextBase64New, endText, E2)
                    end if
                end foreach
            else
                NewText:value := Text
            end if,
            if ProcessedFlag:value = true then
                Object:set_string("text", NewText:value)
            end if
        end if.

%=====================================================================================================
% Validation of AQL
%=====================================================================================================
clauses
    validate(ODBCConnection, JSON, CallBack, ObjectType, ObjectName) :-
        validate(ODBCConnection, JSON, CallBack, ObjectType, [], ObjectName).

clauses
    validate(ODBCConnection, JSON, CallBack, ObjectType, NestedWidgets, ObjectName, WidgetName) :-
        AttributeValidateCallBack =
            { (DataSourceID, Name, Val, O, Path, NestedWidgets1, WidgetName1) :-
                if collect_datasourceid_references = true then
                    if Name = "dataSourceID" and Val = json::r(_) then
                        addNodePath([p("dataSourceID") | Path], ObjectType, ObjectName)
                    end if
                end if,
                if collect_attribute_references = true then
                    if Name >< "label" and Name >< "attrRefer" and Val = json::s(AttributeRefString_X) then
                        EntityModel_X = dataSOurces::getEntityModelNoValidation(ODBCConnection, DataSourceID),
                        AttributeReference_X = string::split_delimiter(AttributeRefString_X, "."),
                        if isValidAttributeReference(EntityModel_X, AttributeReference_X) then
                            addNodePath([p(Name) | Path], ObjectType, ObjectName)
                        end if
                    end if
                end if,
                WPath =
                    if NestedWidgets1 = [] then
                        ""
                    else
                        string::concat(" in ", string::concatWithDelimiter(list::reverse(NestedWidgets1), "\\"))
                    end if,
                if Name = "attrib" and ObjectType = "Data Permission Filter" then
                    if EntityModelDPF = tryGetEntityModel(ODBCConnection, Callback, DataSourceID) then
                        AttrList =
                            [ Attr ||
                                Array = O:get_array("attrib"),
                                s(Attr) in Array
                            ],
                        if not(isValidAttributeReference(EntityModelDPF, AttrList)) then
                            Callback(tuple(error_InvalidAttrRef, string::concatWithDelimiter(AttrList, ".")))
                        end if
                    else
                        Callback(tuple(error_UnknownDataSource, toString(DataSourceID)))
                    end if
                end if,
                if Name = "drill-through-workspace-id" then
                    if Val = r(WSID) and not(_Name = wSManager::tryGetNameByID(ODBCConnection, math::round(WSID))) then
                        Callback(tuple(error_NotExistingWS, toString(WSID)))
                    end if
                end if,
                if themeref([p(Name) | LocationDefinitionPath]) and pathIsFound(LocationDefinitionPath, Path) then
                    if a(ThemeIdList) = O:tryGet("_keys") then
                        foreach r(ThemeId) in ThemeIdList do
                            ThemeIdInt = math::floor(ThemeId),
                            if not(_ = themeManager::tryGetNameByID(ODBCConnection, ThemeIdInt)) then
                                Callback(tuple(error_NotExistingTheme, string::format("% %", ThemeIdInt, WPath)))
                            end if
                        end foreach
                    end if
                end if,
                if [p("pdc-widget-data-edit") | _] = Path and r(DataSourceIDForDataEdit) = O:tryGet("dataSourceID") then
                    if EntityModelDS = tryGetEntityModel(ODBCConnection, Callback, math::round(DataSourceIDForDataEdit)) then
                        validateAttrInJSON(o(O), EntityModelDS, Callback, WPath)
                    else
                        Callback(tuple(error_UnknownDataSource, toString(math::round(DataSourceIDForDataEdit))))
                    end if
                end if,
                if [p("pdc-widget-data-edit-dialog") | _] = Path and r(DataSourceIDForDataEditDialog) = O:tryGet("dataSourceID") then
                    if EntityModelDataSource = tryGetEntityModel(ODBCConnection, Callback, math::round(DataSourceIDForDataEditDialog)) then
                        validateAttrInJSON(o(O), EntityModelDataSource, Callback, WPath)
                    else
                        Callback(tuple(error_UnknownDataSource, toString(math::round(DataSourceIDForDataEditDialog))))
                    end if
                end if,
                if [p("pdc-widget-workspace"), p("values"), a, p("widgets"), p("pdc-widget-multiple") | _] = Path then
                    if Name = "workspace" and s(WSReferredName) = O:tryGet("name") and WSObj = O:tryGet_Object("workspace") and
                        ReferredWSDir = WSObj:tryGet_integer("dir") and o(ReferredWS) = WSObj:tryGet("workspace") and
                        a(RefferedWSPath) = ReferredWS:tryGet("path")
                    then
                        if not(_ = wSManager::tryGetWSID(ODBCConnection, WSReferredName, ReferredWSDir)) then
                            RefferedWSPathNorm = [ X || s(X) in RefferedWSPath ],
                            RelativePath = string::concatWithDelimiter(RefferedWSPathNorm, @"\"),
                            Callback(tuple(error_NotExistingWS, string::concat(RelativePath, @"\", WSReferredName)))
                        end if
                    end if
                end if,
                if Val = json::s(AttributeRefString) and AttributeRefString >< "" and attributeref([p(Name) | LocationDefinitionPath1]) and
                    pathIsFound(LocationDefinitionPath1, Path) and not(p("pdc-widget-data-edit") in LocationDefinitionPath1) and
                    not(p("pdc-widget-data-edit-dialog") in LocationDefinitionPath1)
                then
                    if DataSourceID = 0 then
                        Callback(tuple(error_InvalidAttrRef, string::format("dataSourceID missing for: %", list::reverse([p(Name) | Path]))))
                    else
                        IsPredefinedAttribute = if string::toLowerCase(AttributeRefString) in ["#delta", "#deltapct"] then true else false end if,
                        AttributeReference = string::split_delimiter(AttributeRefString, "."),
                        IsVariable = if s("variable") = O:tryGet("valueType") then true else false end if,
                        IsTimePart = if s("timePart") = O:tryGet("valueType") then true else false end if,
                        if IsVariable = false and IsTimePart = false and IsPredefinedAttribute = false and
                            EntityModel = tryGetEntityModel(ODBCConnection, Callback, DataSourceID) and
                            not(isValidAttributeReference(EntityModel, AttributeReference)) and
                            % TODO: improve
                            not(
                                pathIsFound([p("options"), a, p("attributes"), a, p("attributes"), p("pdc-widget-filter-attributes")],
                                    LocationDefinitionPath1)) and
                            not(
                                pathIsFound(
                                    [p("dataQuery"), p("options"), a, p("attributes"), a, p("attributes"), p("pdc-widget-filter-attributes")],
                                    LocationDefinitionPath1))
                        then
                            Widgets = string::concatWithDelimiter(list::reverse(NestedWidgets1), @"\"),
                            AdditionalInfo =
                                if _ = O:tryGet("colorMap") then
                                    " (attribute reference used for Color Mapping in Options for Inner Widgets)"
                                else
                                    ""
                                end if,
                            if Widgets <> "" then
                                Callback(tuple(error_InvalidAttrRef, string::concat(Widgets, @"\", AttributeRefString, AdditionalInfo)))
                            elseif WidgetName1 <> "" then
                                Callback(tuple(error_InvalidAttrRef, string::concat(WidgetName1, @"\", AttributeRefString, AdditionalInfo)))
                            else
                                Callback(tuple(error_InvalidAttrRef, string::concat(AttributeRefString, AdditionalInfo)))
                            end if
                        end if,
                        if pathIsFound([a, p("attributes"), a, p("attributes"), p("pdc-widget-filter-attributes")], Path) then
                            if s("tree") = O:tryGet("controlType") and o(AttrFilterOptions) = O:tryGet("options") then
                                if IsVariable = false and EntityModel1 = tryGetEntityModel(ODBCConnection, Callback, DataSourceID) and
                                    not(isValidTreeFilter(EntityModel1, AttributeReference, AttrFilterOptions))
                                then
                                    Callback(
                                        tuple(error_InvalidAttrRef,
                                            string::format("Invalid Tree options: attrRef: % attrFilterOptions: % %", AttributeReference,
                                                json::asString(o(AttrFilterOptions)), list::reverse([p(Name) | Path]))))
                                end if
                            end if
                        end if
                    end if
                else
                    fail
                end if
            },
        try
            processJSON(ODBCConnection, AttributeValidateCallBack, JSON, NestedWidgets, ObjectType, WidgetName)
        catch _ do
            exception::raise_errorf("Contact PDC; Failure to Validate Data: %=%", ObjectType, ObjectName)
        end try.

clauses
    isValidAttributeReference(_, []) :-
        !.

    isValidAttributeReference(EntityModel, [E]) :-
        _ = EntityModel:tryGetEntity(E),
        !.

    isValidAttributeReference(EntityModel, [E, A | Rest]) :-
        Entity = EntityModel:tryGetEntity(E),
        Attribute = Entity:attributes:tryGet(A),
        if "" = Attribute:referEntity then
            [] = Rest
        else
            isValidAttributeReference(EntityModel, [Attribute:referEntity | Rest])
        end if.

class predicates
    tryGetEntityModel : (odbcConnection, validationErrorCallBack, integer DataSourceID) -> entityModel determ.
clauses
    tryGetEntityModel(ODBCConnection, Callback, DataSourceID) = EntityModel :-
        if EntityModel = dataSources::tryGetEntityModelNoValidation(ODBCConnection, math::round(DataSourceID)) then
        else
            Callback(tuple(error_UnknownDataSource, toString(DataSourceID))),
            fail
        end if.

%=====================================================================================================
% Validation for Tree type in Attribute FIlter
%=====================================================================================================
class predicates
    isValidTreeFilter : (entityModel, string* EntityReference, jsonObject) determ.
clauses
    isValidTreeFilter(EntityModel, EntityReference, O) :-
        Entity = EntityModel:tryGetEntityFromReference(EntityReference),
        % OE: Label attribute is optional.
        %s(TitleAttribute) = O:tryGet("labelAttribute"),
        %_ = Entity:tryGetAttribute(TitleAttribute),
        if s(ParentAttribute) = O:tryGet("parentAttribute") then
            _ = Entity:tryGetAttribute(ParentAttribute)
        elseif n = O:tryGet("parentAttribute") then
            succeed
        end if.

%=====================================================================================================
% Validation for Data Edit Widget
%=====================================================================================================
class predicates
    validateAttrInJSON : (jsonValue JSONValue, entityModel, validationErrorCallBack ErrorCallBack, string WPath).
clauses
    validateAttrInJSON(JSONValue, EntityModel, Callback, WPath) :-
        if a(Array) = JSONValue then
            foreach o(Obj) in Array do
                validateAttrInTree(Obj, EntityModel, Callback, WPath)
            end foreach
        elseif o(Obj) = JSONValue then
            validateAttrInTree(Obj, EntityModel, Callback, WPath)
        end if.

class predicates
    validateAttrInTree : (jsonObject Object, entityModel, validationErrorCallBack ErrorCallBack, string WPath).
clauses
    validateAttrInTree(Object, EntityModel, Callback, WPath) :-
        foreach Key in Object:map:keyList do
            if Key in ["attribute", "oldAttribute", "newAttribute"] and s(Attr) = Object:get(Key) then
                AttrL = string::split_delimiter(Attr, "."),
                if not(isValidAttributeReference(EntityModel, AttrL)) then
                    Callback(tuple(error_InvalidAttrRef, string::concat(Attr, WPath)))
                end if
            elseif o(O) = Object:get(Key) then
                validateAttrInTree(O, EntityModel, Callback, WPath)
            elseif a(Array) = Object:get(Key) then
                foreach o(O1) in Array do
                    validateAttrInTree(O1, EntityModel, Callback, WPath)
                end foreach
            end if
        end foreach.

%=====================================================================================================
% Perform Entity and Attribute renaming, convensions:
%     NotifyUpdate_CallBack is called if Structure is updated
%     Silently Ignore errors in Structures; leave this for Validation
%=====================================================================================================
clauses
    rename(ODBCConnection, JSON, NotifyUpdate_Callback, tuple(OldEM, EntityModel), DataSourceId, OldEntityName, NewEntityName, AttributeRenameList,
            ObjectType) :-
        CallBack =
            { (ReferedDataSourceId, Name, Val, Object, Path, _, _) :-
                if Val = json::s(OldAttributeReference) and attributeref([p(Name) | LocationDefinitionPath]) and
                    pathIsFound(LocationDefinitionPath, Path)
                then
                    if pathIsFound([a, p("attributes"), a, p("attributes"), p("pdc-widget-filter-attributes")], Path) and
                        s("variable") = Object:tryGet("valueType")
                    then
                        succeed
                    else
                        if DataSourceId = ReferedDataSourceId and
                            RenamedAttributeReference =
                                tryRenameAttribute(EntityModel, OldAttributeReference, OldEntityName, NewEntityName, AttributeRenameList)
                        then
                            Object:set_String(Name, RenamedAttributeReference),
                            NotifyUpdate_Callback()
                        else
                            RenamedAttributeReference = OldAttributeReference
                        end if,
                        if pathIsFound([a, p("attributes"), a, p("attributes"), p("pdc-widget-filter-attributes")], Path) then
                            if s("tree") = Object:tryGet("controlType") and o(AttrFilterOptions) = Object:tryGet("options") then
                                if Entity = EntityModel:tryGetEntityFromReference(string::split_delimiter(RenamedAttributeReference, ".")) then
                                    if Entity:name = NewEntityName then
                                        renameTreeFilter(AttrFilterOptions, NotifyUpdate_Callback, AttributeRenameList)
                                    end if
                                end if,
                                if o(AttrFilterDataQuery) = AttrFilterOptions:tryGet("dataQuery") then
                                    if Entity1 = EntityModel:tryGetEntityFromReference(string::split_delimiter(RenamedAttributeReference, ".")) then
                                        if Entity1:name = NewEntityName then
                                            renameTreeFilter(AttrFilterDataQuery, NotifyUpdate_Callback, AttributeRenameList)
                                        end if
                                    end if
                                end if
                            end if
                        end if
                    end if
                elseif Name = "pdc-widget-data-edit" and Val = json::o(DBEditObj) and r(DataSourceObj) = DBEditObj:tryGet("dataSourceID") and
                    DataSourceObj = DataSourceId
                then
                    IsRenamed = varM_boolean::new(false),
                    renameAttrInJSON(ODBCConnection, DataSourceId, Val, OldEM, EntityModel, OldEntityName, NewEntityName, AttributeRenameList,
                        NotifyUpdate_Callback, IsRenamed),
                    renameEntitiesInDataedit(DBEditObj, EntityModel, NotifyUpdate_Callback, OldEntityName, NewEntityName, AttributeRenameList)
                elseif Name = "pdc-widget-data-edit-dialog" and Val = json::o(DBEditObj) and r(DataSourceObj) = DBEditObj:tryGet("dataSourceID") and
                    DataSourceObj = DataSourceId
                then
                    IsRenamed = varM_boolean::new(false),
                    renameAttrInJSON(ODBCConnection, DataSourceId, Val, OldEM, EntityModel, OldEntityName, NewEntityName, AttributeRenameList,
                        NotifyUpdate_Callback, IsRenamed),
                    renameEntitiesInDataeditDialog(DBEditObj, NotifyUpdate_Callback, OldEntityName, NewEntityName)
                elseif Name = "attrib" then
                    % data permission (data filter)
                    if Val = a([s(OldEntityName) | T]) and OldEntityName <> NewEntityName then
                        Object:set_array(Name, [s(NewEntityName) | T]),
                        NotifyUpdate_Callback()
                    end if,
                    if AttributeRenameList <> [] and [First | AttrList] = Object:get_array(Name) then
                        foreach tuple(Old, New) in AttributeRenameList do
                            if P = list::tryGetIndex(s(Old), AttrList) then
                                NewAttrList = list::setNth(P, AttrList, s(New)),
                                Object:set_array(Name, [First | NewAttrList]),
                                NotifyUpdate_Callback()
                            end if
                        end foreach
                    end if
                elseif pathIsFound([p("expression")], Path) then
                    renameAttrInExpression(ODBCConnection, DataSourceId, Object, OldEM, EntityModel, OldEntityName, NewEntityName,
                        AttributeRenameList, NotifyUpdate_Callback)
                elseif pathIsFound([p("globalFilterControl")], Path)
                    or pathIsFound([p("globalFilterControl1")], Path)
                    or pathIsFound([p("clickToFilterAttribute")], Path)
                    or pathIsFound([p("periodFilter")], Path)
                then
                    IsRenamed = varM_boolean::new(false),
                    renameAttrInJSON(ODBCConnection, DataSourceId, Val, OldEM, EntityModel, OldEntityName, NewEntityName, AttributeRenameList,
                        NotifyUpdate_Callback, IsRenamed)
                elseif pathIsFound([p("htmlTemplate")], Path) then
                    processHtml(
                        { (JSONValue, IsRenamed) :-
                            renameAttrInJSON(ODBCConnection, DataSourceId, JSONValue, OldEM, EntityModel, OldEntityName, NewEntityName,
                                AttributeRenameList, NotifyUpdate_Callback, IsRenamed)
                        },
                        Object)
                elseif pathIsFound([p("pdc-widget-html")], Path) then
                    if o(O) = Object:tryGet("html") then
                        processHtml(
                            { (JSONValue, IsRenamed) :-
                                renameAttrInJSON(ODBCConnection, DataSourceId, JSONValue, OldEM, EntityModel, OldEntityName, NewEntityName,
                                    AttributeRenameList, NotifyUpdate_Callback, IsRenamed)
                            },
                            O)
                    end if,
                    fail
                else
                    fail
                end if
            },
        jsonWithAQL::processJSON(ODBCConnection, CallBack, JSON, [], ObjectType).

class predicates
    renameAttrInExpression : (odbcConnection, integer DataSourceId, jsonObject Object, entityModel OldEM, entityModel EntityModel,
        string OldEntityName, string NewEntityName, entityModel::attributeRenameList, notifyUpdateCallback).
clauses
    renameAttrInExpression(ODBCConnection, DataSourceId, Object, OldEM, EntityModel, OldEntityName, NewEntityName, AttributeRenameList,
            NotifyUpdate_Callback) :-
        if s(ExprText) = Object:tryGet("text") then
            Compiler = exprcompiler::new(outputStream_string::new()),
            if o(Result) = Compiler:compileForEntityModel(ODBCConnection, OldEM, ExprText, DataSourceId) then
                if o(OSyntaxTree) = Result:tryGet("syntaxTree") then
                    renameAttrInSyntaxTree(OSyntaxTree, EntityModel, OldEntityName, NewEntityName, AttributeRenameList, NotifyUpdate_Callback),
                    S = outputStream_string::new(),
                    exprcompiler::getExpression(S, OSyntaxTree),
                    RenamedExprText = S:getString(),
                    if ExprText <> RenamedExprText then
                        Object:set_string("text", RenamedExprText)
                    end if
                end if
            end if
        end if,
        if o(O) = Object:tryGet("syntaxTree") then
            renameAttrInSyntaxTree(O, EntityModel, OldEntityName, NewEntityName, AttributeRenameList, NotifyUpdate_Callback)
        end if.

class predicates
    renameAttrInJSON : (odbcConnection, integer DataSourceId, jsonValue JSONValue, entityModel OldEM, entityModel, string OldEntityName,
        string NewEntityName, entityModel::attributeRenameList, notifyUpdateCallback, varM_boolean IsRenamed).
clauses
    renameAttrInJSON(ODBCConnection, DataSourceId, JSONValue, OldEm, EntityModel, OldEntityName, NewEntityName, AttributeRenameList,
            NotifyUpdate_Callback, IsRenamed) :-
        if a(Array) = JSONValue then
            foreach o(Obj) in Array do
                renameAttrInTree(ODBCConnection, DataSourceId, Obj, OldEm, EntityModel, OldEntityName, NewEntityName, AttributeRenameList,
                    NotifyUpdate_Callback, IsRenamed)
            end foreach
        elseif o(Obj) = JSONValue then
            renameAttrInTree(ODBCConnection, DataSourceId, Obj, OldEm, EntityModel, OldEntityName, NewEntityName, AttributeRenameList,
                NotifyUpdate_Callback, IsRenamed)
        end if.

class predicates
    renameAttrInTree : (odbcConnection, integer DataSOurceId, jsonObject Object, entityModel, entityModel, string OldEntityName,
        string NewEntityName, entityModel::attributeRenameList, notifyUpdateCallback, varM_boolean IsRenamed).
clauses
    renameAttrInTree(ODBCConnection, DataSourceId, Object, OldEM, EntityModel, OldEntityName, NewEntityName, AttributeRenameList,
            NotifyUpdate_Callback, IsRenamed) :-
        foreach Key in Object:map:keyList do
            if Key in ["attribute", "oldAttribute", "newAttribute"] and s(OldAttr) = Object:get(Key) then
                if NewAttr = tryRenameAttribute(EntityModel, OldAttr, OldEntityName, NewEntityName, AttributeRenameList) then
                    Object:set(Key, s(NewAttr)),
                    IsRenamed:value := true,
                    NotifyUpdate_Callback()
                end if
            elseif Key = "queryRootEntity" and s(OldAttr) = Object:get(Key) then
                if NewAttr = tryRenameAttribute(EntityModel, OldAttr, OldEntityName, NewEntityName, []) then
                    Object:set(Key, s(NewAttr)),
                    IsRenamed:value := true,
                    NotifyUpdate_Callback()
                end if
            elseif Key = "expression" and o(ObjExpr) = Object:tryGet("expression") then
                renameAttrInExpression(ODBCConnection, DataSourceId, ObjExpr, OldEM, EntityModel, OldEntityName, NewEntityName, AttributeRenameList,
                    NotifyUpdate_Callback)
            elseif o(O) = Object:get(Key) then
                renameAttrInTree(ODBCConnection, DataSourceId, O, OldEM, EntityModel, OldEntityName, NewEntityName, AttributeRenameList,
                    NotifyUpdate_Callback, IsRenamed)
            elseif a(Array) = Object:get(Key) then
                foreach o(O1) in Array do
                    renameAttrInTree(ODBCConnection, DataSourceId, O1, OldEM, EntityModel, OldEntityName, NewEntityName, AttributeRenameList,
                        NotifyUpdate_Callback, IsRenamed)
                end foreach
            end if
        end foreach.

%=====================================================================================================
% Rename attribute references in syntax tree
%=====================================================================================================
clauses
    renameAttrInSyntaxTree(Object, EntityModel, OldEntityName, NewEntityName, AttributeRenameList, NotifyUpdate_Callback) :-
        foreach Key in Object:map:keyList do
            if Key = "attr" and a(List) = Object:get(Key) then
                OldAttrRefList = [ X || s(X) in List ],
                if RenamedAttrRefList = tryRenameAttributeEx(EntityModel, OldAttrRefList, OldEntityName, NewEntityName, AttributeRenameList) then
                    New = [ s(Attr) || Attr in RenamedAttrRefList ],
                    Object:set(Key, a(New)),
                    NotifyUpdate_Callback()
                end if
            elseif o(O) = Object:get(Key) then
                renameAttrInSyntaxTree(O, EntityModel, OldEntityName, NewEntityName, AttributeRenameList, NotifyUpdate_Callback)
            elseif a(Array) = Object:get(Key) then
                foreach o(O1) in Array do
                    renameAttrInSyntaxTree(O1, EntityModel, OldEntityName, NewEntityName, AttributeRenameList, NotifyUpdate_Callback)
                end foreach
            end if
        end foreach.

clauses
    tryRenameAttributeEx(EntityModel, OldAttributeReferenceList, OldEntityName, EntityRenamed, AttributeRenameList) = NewAttrRefList :-
        [H | AttributeNameList] == OldAttributeReferenceList,
        if H = OldEntityName and EntityRenamed >< OldEntityName then
            FirstEntity = EntityRenamed,
            RenamingDone = true
        else
            FirstEntity = H,
            RenamingDone = false
        end if,
        NewAttributeNameList =
            tryRenameAttribute1(EntityModel, OldEntityName, FirstEntity, AttributeNameList, EntityRenamed, AttributeRenameList, RenamingDone),
        NewAttrRefList = [FirstEntity | NewAttributeNameList].

clauses
    tryRenameAttribute(EntityModel, OldAttributeReference, OldEntityName, EntityRenamed, AttributeRenameList) = NewAttributeReference :-
        OldAttributeReferenceList = string::split_delimiter(OldAttributeReference, "."),
        NewAttributeReferenceList = tryRenameAttributeEx(EntityModel, OldAttributeReferenceList, OldEntityName, EntityRenamed, AttributeRenameList),
        NewAttributeReference = string::concatWithDelimiter(NewAttributeReferenceList, ".").

class predicates
    tryRenameAttribute1 : (entityModel, string OldEntityName, string Entity, string* AttributeNameList, string EntityRenamed,
        entityModel::attributeRenameList, boolean RenamingDone) -> string* NewAttributeNameList determ.
clauses
    tryRenameAttribute1(_, _, _, [], _, _, true) = [].

    tryRenameAttribute1(EntityModel, OldEntityName, EntityName, [AttributeName | Rest], EntityRenamed, AttributeRenameList, RenamingDone) =
            [NewAttributeName | RestRenamed] :-
        if OldEntityName <> EntityRenamed and string::frontChar(AttributeName, First, AttribName) and First = '^' and AttribName = OldEntityName then
            NewRenamingDone = true,
            NewAttributeName = string::concat("^", EntityRenamed)
        elseif EntityName = EntityRenamed and tuple(AttributeName, NewAttributeName) in AttributeRenameList then
            NewRenamingDone = true
        else
            NewRenamingDone = RenamingDone,
            NewAttributeName = AttributeName
        end if,
        if NewRenamingDone = true then
            RestRenamed = tryRenameAttribute1(EntityModel, OldEntityName, EntityRenamed, Rest, EntityRenamed, AttributeRenameList, NewRenamingDone) %Rest
        else
            Entity = EntityModel:tryGetEntity(EntityName),
            Attribute =
                if '^' = string::frontChar(NewAttributeName) then
                    Entity:attributes:tryGet(AttributeName)
                else
                    Entity:attributes:tryGet(NewAttributeName)
                end if,
            RestRenamed =
                tryRenameAttribute1(EntityModel, OldEntityName, Attribute:referEntity, Rest, EntityRenamed, AttributeRenameList, NewRenamingDone)
        end if.

%=====================================================================================================
% Renaming of tree filter in Attributes filter
%=====================================================================================================
class predicates
    renameTreeFilter : (jsonObject, notifyUpdateCallback, entityModel::attributeRenameList).
clauses
    renameTreeFilter(O, NotifyUpdate_Callback, AttributeRenameList) :-
        if s(OldTitleAttribute) = O:tryGet("labelAttribute") and tuple(OldTitleAttribute, NewTitleAttribute) in AttributeRenameList then
            O:set_string("labelAttribute", NewTitleAttribute),
            NotifyUpdate_Callback()
        end if,
        if s(OldParentAttribute) = O:tryGet("parentAttribute") and tuple(OldParentAttribute, NewParentAttribute) in AttributeRenameList then
            O:set_string("parentAttribute", NewParentAttribute),
            NotifyUpdate_Callback()
        end if.

%=====================================================================================================
% Renaming entities in Data Edit Widget
%=====================================================================================================
class predicates
    renameEntitiesInDataedit : (jsonObject, entityModel, notifyUpdateCallback, string OldEntityName, string NewEntityName,
        entityModel::attributeRenameList).
clauses
    renameEntitiesInDataedit(O, EntityModel, NotifyUpdate_Callback, OldEntityName, NewEntityName, AttributeRenameList) :-
        if a([s(MasterEntityName)]) = O:tryGet("entity") then
            if o(EntitiesTree) = O:tryGet("entitiesTree") then
                if MasterEntityName = OldEntityName then
                    if OldEntityName >< NewEntityName then
                        O:set_array("entity", [s(NewEntityName)]),
                        NotifyUpdate_Callback()
                    end if
                end if,
                if RootEntityName = EntitiesTree:tryGet_string("queryRootEntity") then
                    if RootEntityName = OldEntityName then
                        if OldEntityName >< NewEntityName then
                            EntitiesTree:set_string("queryRootEntity", NewEntityName),
                            NotifyUpdate_Callback()
                        end if
                    end if
                end if,
                renameRelations(EntitiesTree, EntityModel, NotifyUpdate_Callback, OldEntityName, NewEntityName, AttributeRenameList)
            end if
        end if.

%=====================================================================================================
% Renaming entities in Data Edit Dialog Widget
%=====================================================================================================
class predicates
    renameEntitiesInDataeditDialog : (jsonObject, notifyUpdateCallback, string OldEntityName, string NewEntityName).
clauses
    renameEntitiesInDataeditDialog(O, NotifyUpdate_Callback, OldEntityName, NewEntityName) :-
        if a([s(MasterEntityName)]) = O:tryGet("entity") then
            if MasterEntityName = OldEntityName then
                if OldEntityName >< NewEntityName then
                    O:set_array("entity", [s(NewEntityName)]),
                    NotifyUpdate_Callback()
                end if
            end if
        end if,
        if Properties = O:tryGet_object("properties") and RootEntityName = Properties:tryGet_string("queryRootEntity") then
            if RootEntityName = OldEntityName then
                if OldEntityName >< NewEntityName then
                    Properties:set_string("queryRootEntity", NewEntityName),
                    NotifyUpdate_Callback()
                end if
            end if
        end if.

class predicates
    renameRelations : (jsonObject, entityModel, notifyUpdateCallback, string OldEntityName, string NewEntityName, entityModel::attributeRenameList).
clauses
    renameRelations(O, EntityModel, NotifyUpdate_Callback, OldEntityName, NewEntityName, AttributeRenameList) :-
        if a(Relations) = O:tryGet("relations") then
            foreach o(Relation) in Relations do
                if s(OldEntityName) = Relation:tryGet("entity") then
                    if OldEntityName >< NewEntityName then
                        Relation:set_string("entity", NewEntityName),
                        NotifyUpdate_Callback()
                    end if
                end if,
                if RootEntityName = Relation:tryGet_string("queryRootEntity") then
                    if RootEntityName = OldEntityName then
                        if OldEntityName >< NewEntityName then
                            Relation:set_string("queryRootEntity", NewEntityName),
                            NotifyUpdate_Callback()
                        end if
                    end if
                end if,
                renameRelations(Relation, EntityModel, NotifyUpdate_Callback, OldEntityName, NewEntityName, AttributeRenameList)
            end foreach
        end if.

%=====================================================================================================
% Rename to New Data Source
%=====================================================================================================
class facts
    renameRules : mapM{string OldEntityName, tuple{string NewEntityName, tuple{string OldAttr, string NewAttr}*}} := erroneous.

clauses
    renameToNewDataSource(ODBCConnection, JSON, NotifyUpdate_Callback, tuple(OldEM, EntityModel), DataSourceId) :-
        renameRules := renameWorkspaces::getRenameRules(),
        CallBack =
            { (ReferedDataSourceId, Name, Val, Object, Path, _, _) :-
                if Val = json::s(OldAttributeReference) and attributeref([p(Name) | LocationDefinitionPath]) and
                    pathIsFound(LocationDefinitionPath, Path)
                then
                    if pathIsFound([a, p("attributes"), a, p("attributes"), p("pdc-widget-filter-attributes")], Path) and
                        s("variable") = Object:tryGet("valueType")
                    then
                        succeed
                    else
                        if DataSourceId = ReferedDataSourceId and RenamedAttributeReference = tryRenameAttributeDS(EntityModel, OldAttributeReference)
                        then
                            Object:set_String(Name, RenamedAttributeReference),
                            NotifyUpdate_Callback()
                        else
                            RenamedAttributeReference = OldAttributeReference
                        end if,
                        if pathIsFound([a, p("attributes"), a, p("attributes"), p("pdc-widget-filter-attributes")], Path) then
                            if s("tree") = Object:tryGet("controlType") and o(AttrFilterOptions) = Object:tryGet("options") then
                                if Entity = EntityModel:tryGetEntityFromReference(string::split_delimiter(RenamedAttributeReference, ".")) then
                                    renameTreeFilterDS(AttrFilterOptions, NotifyUpdate_Callback, Entity:name)
                                end if,
                                if o(AttrFilterDataQuery) = AttrFilterOptions:tryGet("dataQuery") then
                                    if Entity1 = EntityModel:tryGetEntityFromReference(string::split_delimiter(RenamedAttributeReference, ".")) then
                                        renameTreeFilterDS(AttrFilterDataQuery, NotifyUpdate_Callback, Entity1:name)
                                    end if
                                end if
                            end if
                        end if
                    end if
                elseif Name = "pdc-widget-data-edit" and Val = json::o(DBEditObj) and r(DataSourceObj) = DBEditObj:tryGet("dataSourceID") and
                    DataSourceObj = DataSourceId
                then
                    IsRenamed = varM_boolean::new(false),
                    renameAttrInJSONDS(ODBCConnection, DataSourceId, Val, OldEM, EntityModel, NotifyUpdate_Callback, IsRenamed),
                    renameEntitiesInDataeditDS(DBEditObj, EntityModel, NotifyUpdate_Callback)
                elseif Name = "pdc-widget-data-edit-dialog" and Val = json::o(DBEditObj) and r(DataSourceObj) = DBEditObj:tryGet("dataSourceID") and
                    DataSourceObj = DataSourceId
                then
                    IsRenamed = varM_boolean::new(false),
                    renameAttrInJSONDS(ODBCConnection, DataSourceId, Val, OldEM, EntityModel, NotifyUpdate_Callback, IsRenamed),
                    renameEntitiesInDataeditDialogDS(DBEditObj, NotifyUpdate_Callback)
                elseif Name = "attrib" then
                    % data permission (data filter)
                    if Val = a([s(OldEntityName) | T]) and NewEntityName = tryGetNewEntityName(OldEntityName) then
                        Object:set_array(Name, [s(NewEntityName) | T]),
                        NotifyUpdate_Callback()
                    end if,
                    if [First | AttrList] = Object:get_array(Name) and First = s(EntityName) and
                        AttributeRenameList = tryGetAttrRenameList(EntityName)
                    then
                        foreach tuple(Old, New) in AttributeRenameList do
                            if P = list::tryGetIndex(s(Old), AttrList) then
                                NewAttrList = list::setNth(P, AttrList, s(New)),
                                Object:set_array(Name, [First | NewAttrList]),
                                NotifyUpdate_Callback()
                            end if
                        end foreach
                    end if
                elseif pathIsFound([p("expression")], Path) then
                    renameAttrInExpressionDS(ODBCConnection, DataSourceId, Object, OldEM, EntityModel, NotifyUpdate_Callback)
                elseif pathIsFound([p("globalFilterControl")], Path)
                    or pathIsFound([p("globalFilterControl1")], Path)
                    or pathIsFound([p("clickToFilterAttribute")], Path)
                    or pathIsFound([p("periodFilter")], Path)
                then
                    IsRenamed = varM_boolean::new(false),
                    renameAttrInJSONDS(ODBCConnection, DataSourceId, Val, OldEM, EntityModel, NotifyUpdate_Callback, IsRenamed)
                elseif pathIsFound([p("htmlTemplate")], Path) then
                    processHtml(
                        { (JSONValue, IsRenamed) :-
                            renameAttrInJSONDS(ODBCConnection, DataSourceId, JSONValue, OldEM, EntityModel, NotifyUpdate_Callback, IsRenamed)
                        },
                        Object)
                elseif pathIsFound([p("pdc-widget-html")], Path) then
                    if o(O) = Object:tryGet("html") then
                        processHtml(
                            { (JSONValue, IsRenamed) :-
                                renameAttrInJSONDS(ODBCConnection, DataSourceId, JSONValue, OldEM, EntityModel, NotifyUpdate_Callback, IsRenamed)
                            },
                            O)
                    end if,
                    fail
                else
                    fail
                end if
            },
        jsonWithAQL::processJSON(ODBCConnection, CallBack, JSON, [], "wokspace").

class predicates
    tryGetNewEntityName : (string OldEntityName) -> string NewEntityName determ.
clauses
    tryGetNewEntityName(OldEntityName) = NewEntityName :-
        tuple(NewEntityName, _) = renameRules:tryGet(OldEntityName).

class predicates
    tryGetAttrRenameList : (string EntityName) -> tuple{string OldAttrName, string NewAttrName}* determ.
clauses
    tryGetAttrRenameList(EntityName) = NewAttrNames :-
        tuple(_, NewAttrNames) = renameRules:tryGet(EntityName).

class predicates
    tryRenameAttributeDS : (entityModel, string OldAttributeReference) -> string NewAttributeReference determ.
clauses
    tryRenameAttributeDS(EntityModel, OldAttributeReference) = NewAttributeReference :-
        OldAttributeReferenceList = string::split_delimiter(OldAttributeReference, "."),
        NewAttributeReferenceList = tryRenameAttributeExDS(EntityModel, OldAttributeReferenceList),
        NewAttributeReference = string::concatWithDelimiter(NewAttributeReferenceList, ".").

class predicates
    renameAttrInExpressionDS : (odbcConnection, integer DataSourceId, jsonObject Object, entityModel OldEM, entityModel EntityModel,
        notifyUpdateCallback).
clauses
    renameAttrInExpressionDS(ODBCConnection, DataSourceId, Object, OldEM, EntityModel, NotifyUpdate_Callback) :-
        if s(ExprText) = Object:tryGet("text") then
            Compiler = exprcompiler::new(outputStream_string::new()),
            if o(Result) = Compiler:compileForEntityModel(ODBCConnection, OldEM, ExprText, DataSourceId) then
                if o(OSyntaxTree) = Result:tryGet("syntaxTree") then
                    renameAttrInSyntaxTreeDS(OSyntaxTree, EntityModel, NotifyUpdate_Callback),
                    S = outputStream_string::new(),
                    exprcompiler::getExpression(S, OSyntaxTree),
                    RenamedExprText = S:getString(),
                    if ExprText <> RenamedExprText then
                        Object:set_string("text", RenamedExprText)
                    end if
                end if
            end if
        end if,
        if o(O) = Object:tryGet("syntaxTree") then
            renameAttrInSyntaxTreeDS(O, EntityModel, NotifyUpdate_Callback)
        end if.

class predicates
    renameAttrInJSONDS : (odbcConnection, integer DataSourceId, jsonValue JSONValue, entityModel OldEM, entityModel, notifyUpdateCallback,
        varM_boolean IsRenamed).
clauses
    renameAttrInJSONDS(ODBCConnection, DataSourceId, JSONValue, OldEm, EntityModel, NotifyUpdate_Callback, IsRenamed) :-
        if a(Array) = JSONValue then
            foreach o(Obj) in Array do
                renameAttrInTreeDS(ODBCConnection, DataSourceId, Obj, OldEm, EntityModel, NotifyUpdate_Callback, IsRenamed)
            end foreach
        elseif o(Obj) = JSONValue then
            renameAttrInTreeDS(ODBCConnection, DataSourceId, Obj, OldEm, EntityModel, NotifyUpdate_Callback, IsRenamed)
        end if.

class predicates
    renameAttrInTreeDS : (odbcConnection, integer DataSourceId, jsonObject Object, entityModel, entityModel, notifyUpdateCallback,
        varM_boolean IsRenamed).
clauses
    renameAttrInTreeDS(ODBCConnection, DataSourceId, Object, OldEM, EntityModel, NotifyUpdate_Callback, IsRenamed) :-
        foreach Key in Object:map:keyList do
            if Key in ["attribute", "oldAttribute", "newAttribute"] and s(OldAttr) = Object:get(Key) then
                if NewAttr = tryRenameAttributeDS(EntityModel, OldAttr) then
                    Object:set(Key, s(NewAttr)),
                    IsRenamed:value := true,
                    NotifyUpdate_Callback()
                end if
            elseif Key = "expression" and o(ObjExpr) = Object:tryGet("expression") then
                renameAttrInExpressionDS(ODBCConnection, DataSourceId, ObjExpr, OldEM, EntityModel, NotifyUpdate_Callback)
            elseif o(O) = Object:get(Key) then
                renameAttrInTreeDS(ODBCConnection, DataSourceId, O, OldEM, EntityModel, NotifyUpdate_Callback, IsRenamed)
            elseif a(Array) = Object:get(Key) then
                foreach o(O1) in Array do
                    renameAttrInTreeDS(ODBCConnection, DataSourceId, O1, OldEM, EntityModel, NotifyUpdate_Callback, IsRenamed)
                end foreach
            end if
        end foreach.

%=====================================================================================================
% Rename attribute references in syntax tree
%=====================================================================================================
class predicates
    renameAttrInSyntaxTreeDS : (jsonObject Object, entityModel, notifyUpdateCallback).
clauses
    renameAttrInSyntaxTreeDS(Object, EntityModel, NotifyUpdate_Callback) :-
        foreach Key in Object:map:keyList do
            if Key = "attr" and a(List) = Object:get(Key) then
                OldAttrRefList = [ X || s(X) in List ],
                if RenamedAttrRefList = tryRenameAttributeExDS(EntityModel, OldAttrRefList) then
                    New = [ s(Attr) || Attr in RenamedAttrRefList ],
                    Object:set(Key, a(New)),
                    NotifyUpdate_Callback()
                end if
            elseif o(O) = Object:get(Key) then
                renameAttrInSyntaxTreeDS(O, EntityModel, NotifyUpdate_Callback)
            elseif a(Array) = Object:get(Key) then
                foreach o(O1) in Array do
                    renameAttrInSyntaxTreeDS(O1, EntityModel, NotifyUpdate_Callback)
                end foreach
            end if
        end foreach.

class predicates
    tryRenameAttributeExDS : (entityModel, string* OldAttributeReferenceList) -> string* NewAttributeReference determ.
clauses
    tryRenameAttributeExDS(EntityModel, OldAttributeReferenceList) = NewAttrRefList :-
        [OldEntityName | AttributeNameList] == OldAttributeReferenceList,
        FirstEntity = if NewEntityName = tryGetNewEntityName(OldEntityName) then NewEntityName else OldEntityName end if,
        NewAttributeNameList =
            if AttributeRenameList = tryGetAttrRenameList(OldEntityName) then
                tryRenameAttribute1DS(EntityModel, OldEntityName, AttributeNameList, AttributeRenameList)
            else
                tryRenameAttribute1DS(EntityModel, OldEntityName, AttributeNameList, [])
            end if,
        NewAttrRefList = [FirstEntity | NewAttributeNameList].

class predicates
    tryRenameAttribute1DS : (entityModel, string CurrentEntityName, string* AttributeNameList, entityModel::attributeRenameList)
        -> string* NewAttributeNameList determ.
clauses
    tryRenameAttribute1DS(_, _, [], _) = [].

    tryRenameAttribute1DS(EntityModel, CurrentEntityName, [AttributeName | Rest], AttributeRenameList) = [NewAttributeName | RestRenamed] :-
        if string::frontChar(AttributeName, First, AttribName) and First = '^' and NewAttributeName1 = tryGetNewEntityName(AttribName) then
            NewCurrentEntityName = AttribName,
            NewAttributeName = string::concat("^", NewAttributeName1),
            RestRenamed =
                if NewAttrRenameList = tryGetAttrRenameList(AttribName) then
                    tryRenameAttribute1DS(EntityModel, NewCurrentEntityName, Rest, NewAttrRenameList)
                else
                    []
                end if
        elseif NewAttributeName = tryGetNewEntityName(AttributeName) then
            NewCurrentEntityName = AttributeName,
            RestRenamed =
                if NewAttrRenameList = tryGetAttrRenameList(AttributeName) then
                    tryRenameAttribute1DS(EntityModel, NewCurrentEntityName, Rest, NewAttrRenameList)
                else
                    []
                end if
        elseif tuple(AttributeName, NewAttributeName1) in AttributeRenameList then
            NewAttributeName = NewAttributeName1,
            RestRenamed = tryRenameAttribute1DS(EntityModel, CurrentEntityName, Rest, AttributeRenameList)
        else
            NewAttributeName = AttributeName,
            RestRenamed = tryRenameAttribute1DS(EntityModel, CurrentEntityName, Rest, AttributeRenameList)
        end if.

%=====================================================================================================
% Renaming of tree filter in Attributes filter
%=====================================================================================================
class predicates
    renameTreeFilterDS : (jsonObject, notifyUpdateCallback, string EntityName).
clauses
    renameTreeFilterDS(O, NotifyUpdate_Callback, EntityName) :-
        if AttributeRenameList = tryGetAttrRenameList(EntityName) then
            if s(OldTitleAttribute) = O:tryGet("labelAttribute") and tuple(OldTitleAttribute, NewTitleAttribute) in AttributeRenameList then
                O:set_string("labelAttribute", NewTitleAttribute),
                NotifyUpdate_Callback()
            end if,
            if s(OldParentAttribute) = O:tryGet("parentAttribute") and tuple(OldParentAttribute, NewParentAttribute) in AttributeRenameList then
                O:set_string("parentAttribute", NewParentAttribute),
                NotifyUpdate_Callback()
            end if
        end if.

%=====================================================================================================
% Renaming entities in Data Edit Widget
%=====================================================================================================
class predicates
    renameEntitiesInDataeditDS : (jsonObject, entityModel, notifyUpdateCallback).
clauses
    renameEntitiesInDataeditDS(O, EntityModel, NotifyUpdate_Callback) :-
        if a([s(MasterEntityName)]) = O:tryGet("entity") then
            if o(EntitiesTree) = O:tryGet("entitiesTree") then
                if NewEntityName = tryGetNewEntityName(MasterEntityName) then
                    O:set_array("entity", [s(NewEntityName)]),
                    NotifyUpdate_Callback()
                end if,
                renameRelationsDS(EntitiesTree, EntityModel, NotifyUpdate_Callback)
            end if
        end if.

%=====================================================================================================
% Renaming entities in Data Edit Dialog Widget
%=====================================================================================================
class predicates
    renameEntitiesInDataeditDialogDS : (jsonObject, notifyUpdateCallback).
clauses
    renameEntitiesInDataeditDialogDS(O, NotifyUpdate_Callback) :-
        if a([s(MasterEntityName)]) = O:tryGet("entity") then
            if NewEntityName = tryGetNewEntityName(MasterEntityName) then
                O:set_array("entity", [s(NewEntityName)]),
                NotifyUpdate_Callback()
            end if
        end if.

class predicates
    renameRelationsDS : (jsonObject, entityModel, notifyUpdateCallback).
clauses
    renameRelationsDS(O, EntityModel, NotifyUpdate_Callback) :-
        if a(Relations) = O:tryGet("relations") then
            foreach o(Relation) in Relations do
                if s(OldEntityName) = Relation:tryGet("entity") then
                    if NewEntityName = tryGetNewEntityName(OldEntityName) then
                        Relation:set_string("entity", NewEntityName),
                        NotifyUpdate_Callback()
                    end if
                end if,
                renameRelationsDS(Relation, EntityModel, NotifyUpdate_Callback)
            end foreach
        end if.

clauses
    replaceDataSourceID(ODBCConnection, JSON, _SrcDS, DestDS) :-
        CallBack =
            { (_, Name, Val, Object, Path, _, _) :-
                if Val = json::r(_DataSourceID) and datasourceref([p(Name) | LocationDefinitionPath]) and pathIsFound(LocationDefinitionPath, Path)
                then
                    Object:set_integer(Name, DestDS)
                else
                    fail
                end if
            },
        jsonWithAQL::processJSON(ODBCConnection, CallBack, JSON, [], "workspace").

%=====================================================================================================
% JSON Convert for Export
%=====================================================================================================
clauses
    convertForExport(ODBCConnection, JSON, ObjectType, Dir) :-
        CallBack =
            { (_, Name, Val, Object, Path, _, _) :-
                if Val = json::r(DataSourceID) and datasourceref([p(Name) | LocationDefinitionPath]) and pathIsFound(LocationDefinitionPath, Path)
                then
                    DataSourceName = dataSources::tryGetNameByID(ODBCConnection, math::round(DataSourceID)) otherwise "UNKNOWN",
                    Object:set_String(Name, DataSourceName)
                elseif Val = json::a(ThemesList) and themeref([p(Name) | LocationDefinitionPath]) and pathIsFound(LocationDefinitionPath, Path) then
                    ThemesNameList =
                        [ s(ThemeName) ||
                            r(ThemeID) in ThemesList,
                            ThemeName = themeManager::tryGetNameByID(ODBCConnection, math::round(ThemeID)) otherwise "UNKNOWN"
                        ],
                    Object:set_Array(Name, ThemesNameList)
                elseif Val = json::r(WorkspaceID) and workspaceref([p(Name) | LocationDefinitionPath]) and pathIsFound(LocationDefinitionPath, Path)
                then
                    WSID = math::round(WorkspaceID),
                    if WorkSpaceName = wsManager::tryGetNameByID(ODBCConnection, WSID) then
                        ToDir = wsManager::getDir(ODBCConnection, WSID),
                        RelativePath =
                            if Name = "drill-through-workspace-id" then
                                dirManager::getPathDownFrom(ODBCConnection, 1, ToDir)
                            else
                                dirManager::getPathFromTo(ODBCConnection, Dir, ToDir)
                            end if,
                        NewO = jsonObject::new(),
                        NewO:set_String("workspace", WorkSpaceName),
                        NewO:set_Array("path", [ s(X) || X in RelativePath ]),
                        Object:set_Object(Name, NewO)
                    else
                        Object:set_String(Name, "UNKNOWN")
                    end if
                elseif Val = json::r(FolderID) and folderref([p(Name) | LocationDefinitionPath]) and pathIsFound(LocationDefinitionPath, Path) then
                    FID = math::round(FolderID),
                    AbsolutePath = dirManager::getPathFromTo(ODBCConnection, 1, FID),
                    Object:set_Array("folder", [ s(X) || X in AbsolutePath ])
                elseif Val = json::o(ObjText) and htmlref([p(Name) | LocationDefinitionPath]) and pathIsFound(LocationDefinitionPath, Path) then
                    Html = ObjText:get_string("text"),
                    HtmlNew = replaceWSIDsWithNames(ODBCConnection, Html),
                    ObjText:set_string("text", HtmlNew),
                    fail % it is important to search HTML container deeper because other widgets can be inside (KPI is stored as a Data Query)
                else
                    fail
                end if
            },
        jsonWithAQL::processJSON(ODBCConnection, CallBack, JSON, [], ObjectType).

%=====================================================================================================
% Get Child Objects for WS Container. Export them first
%=====================================================================================================
clauses
    getChildWorkspaces(ODBCConnection, JSON) = Accum:asList :-
        Accum = setM_redBlack::new(),
        Callback =
            { (_, Name, Val, _Object, Path, _, _) :-
                if Val = json::r(WorkspaceID) and workspaceref([p(Name) | LocationDefinitionPath]) and pathIsFound(LocationDefinitionPath, Path) then
                    Accum:insert(math::round(WorkspaceID))
                else
                    fail
                end if
            },
        jsonWithAQL::processJSON(ODBCConnection, Callback, JSON, [], "workspace").

%=====================================================================================================
% Get Themes used in WS
%=====================================================================================================
clauses
    getThemes(ODBCConnection, JSON) = Accum:asList :-
        Accum = setM_redBlack::new(),
        CallBack =
            { (_, Name, Val, _Object, Path, _, _) :-
                if Val = json::a(ThemesList) and themeref([p(Name) | LocationDefinitionPath]) and pathIsFound(LocationDefinitionPath, Path) then
                    ThemesNameList =
                        [ ThemeName ||
                            r(ThemeID) in ThemesList,
                            ThemeName = themeManager::tryGetNameByID(ODBCConnection, math::round(ThemeID)) otherwise "UNKNOWN"
                        ],
                    foreach Theme in ThemesNameList do
                        Accum:insert(Theme)
                    end foreach
                else
                    fail
                end if
            },
        jsonWithAQL::processJSON(ODBCConnection, Callback, JSON, [], "workspace").

%=====================================================================================================
% Normalize dir path: ["d1", "d2", "..", "d3"] -> ["d1", "d3"]
% Skip ..\..\..\ in the beginning of the path
%=====================================================================================================
class predicates
    normalizeDirPath : (string* Path) -> string* NormalizedPath.
clauses
    normalizeDirPath(Path) = PathNew:value :-
        PathNew = varM{string*}::new([]),
        IsFirstName = varM_boolean::new(false),
        foreach D in Path do
            if D = ".." then
                if IsFirstName:isTrue() then
                    if list::length(PathNew:value) > 0 then
                        list::split(list::length(PathNew:value) - 1, PathNew:value, Left, _),
                        PathNew:value := Left
                    end if
                else
                    PathNew:value := list::append(PathNew:value, [D])
                end if
            else
                PathNew:value := list::append(PathNew:value, [D]),
                IsFirstName:setTrue()
            end if
        end foreach.

%=====================================================================================================
% Get Child Objects for WS Container.
%=====================================================================================================
clauses
    getChildWorkspacesAsNames(ODBCConnection, JSON, ParentWSPath) = Accum:asList :-
        Accum = setM_redBlack::new(),
        Callback =
            { (_, Name, Val, Object, Path, _, _) :-
                if Val = json::s(WorkspaceName) and workspacerefinimport([p(Name) | LocationDefinitionPath]) and
                    pathIsFound(LocationDefinitionPath, Path) and WSArray = Object:get_array("path")
                then
                    WSPath = [ X || s(X) in WSArray ],
                    DirPath = normalizeDirPath(list::append(ParentWSPath, WSPath)),
                    Accum:insert(tuple(WorkspaceName, DirPath))
                elseif Val = json::o(ObjText) and htmlref([p(Name) | LocationDefinitionPath]) and pathIsFound(LocationDefinitionPath, Path) then
                    Html = ObjText:get_string("text"),
                    Len = string::length("#workspaces/"),
                    if P1 = string::search(Html, "#workspaces/") and string::tryFront(Html, P1 + Len, _F, L) and P2 = string::search(L, "/") and
                        string::tryFront(Html, P1 + Len + P2 + 1, _Front, Last) and _P3 = string::search(Last, "]")
                    then
                        string::front(Html, P1 + Len + P2, Front1, _),
                        WSName = string::rear(Front1, P2),
                        Accum:insert(tuple(WSName, normalizeDirPath(ParentWSPath)))
                    else
                        fail
                    end if
                else
                    fail
                end if
            },
        jsonWithAQL::processJSON(ODBCConnection, Callback, JSON, [], "workspace").

%=====================================================================================================
% Get DataSource IDs for WS Container.
%=====================================================================================================
clauses
    getDataSources(ODBCConnection, JSON) = Accum:asList :-
        Accum = setM_redBlack::new(),
        Callback =
            { (_, Name, Val, _Object, Path, _, _) :-
                if Val = json::r(DataSourceID) and datasourceref([p(Name) | LocationDefinitionPath]) and pathIsFound(LocationDefinitionPath, Path)
                then
                    Accum:insert(math::round(DataSourceID))
                else
                    fail
                end if
            },
        jsonWithAQL::processJSON(ODBCConnection, Callback, JSON, [], "workspace").

%=====================================================================================================
% JSON Convert for Import
%=====================================================================================================
clauses
    convertForImport(ODBCConnection, JSON, ObjectType, ImportDir, ImportObjName, Messages, ReturnError, IsError) :-
        CallBack =
            { (_, Name, Val, Object, Path, _, _) :-
                if Val = json::s(DataSourceName) and datasourceref([p(Name) | LocationDefinitionPath]) and pathIsFound(LocationDefinitionPath, Path)
                then
                    DataSourceID = dataSources::tryGetIDByName(ODBCConnection, DataSourceName) otherwise 1,
                    Object:set_integer(Name, DataSourceID)
                elseif Val = json::a(ThemesList) and themeref([p(Name) | LocationDefinitionPath]) and pathIsFound(LocationDefinitionPath, Path) then
                    ThemesIDList =
                        [ r(ThemeID) ||
                            s(ThemeName) in ThemesList,
                            if ThemeID = themeManager::tryGetIDByName(ODBCConnection, ThemeName) then
                            else
                                Messages:insert(
                                    tuple(false,
                                        string::format("Warning: Object '%' refers to the unidentified theme ('%') during import", ImportObjName,
                                            ThemeName))),
                                fail
                            end if
                        ],
                    Object:set_Array(Name, ThemesIDList)
                elseif workspaceref([p(Name) | LocationDefinitionPath]) and pathIsFound(LocationDefinitionPath, Path) then
                    if Val = json::s(WorkspaceName) then
                        Object:set_integer(Name, 0)
                    elseif Val = json::o(ExportObject) and WorkspaceName = ExportObject:tryGet_String("workspace") and
                        RelativePath = ExportObject:tryGet_Array("path")
                    then
                        Dir = if Name = "drill-through-workspace-id" then 1 else ImportDir end if,
                        Call = if ObjectType = "widgettemplate" then dirManager::tryGetDirByPathForImport else dirManager::tryGetDirByPath end if,
                        if WSDir = Call(ODBCConnection, Dir, [ X || s(X) in RelativePath ]) and
                            WSID = wsManager::tryGetWSID(ODBCConnection, WorkspaceName, WSDir)
                        then
                            Object:set_integer(Name, WSID),
                            if Name <> "drill-through-workspace-id" then
                                Object:set_integer("dir", WSDir)
                            end if
                        else
                            RelativePathNorm = [ X || s(X) in RelativePath ],
                            PathAsString = string::concatWithDelimiter(RelativePathNorm, @"\"),
                            RelativeWSName = string::concat(PathAsString, @"\", WorkspaceName),
                            Warning = string::format("   Referenced Workspace with name '%' is not found ", RelativeWSName),
                            Messages:insert(
                                tuple(false,
                                    % REVISIT: true,
                                    Warning)),
                            fail
                        end if
                    else
                        Object:set_integer(Name, 0)
                    end if
                elseif folderref([p(Name) | LocationDefinitionPath]) and pathIsFound(LocationDefinitionPath, Path) then
                    if Val = json::a(FolderAbsolutePath) then
                        if RefDir = dirManager::tryGetDirByPath(ODBCConnection, 1, [ X || s(X) in FolderAbsolutePath ]) then
                            Object:set_integer("folder", RefDir)
                        end if
                    end if
                elseif Val = json::o(ObjText) and htmlref([p(Name) | LocationDefinitionPath]) and pathIsFound(LocationDefinitionPath, Path) then
                    Html = ObjText:get_string("text"),
                    HtmlNew = replaceWSNamesWithIDs(ODBCConnection, ImportObjName, Html, ImportDir, Messages, ReturnError, IsError),
                    if IsError:value = false then
                        ObjText:set_string("text", HtmlNew)
                    end if,
                    fail % it is important to search HTML container deeper because other widgets can be inside (KPI is stored as a Data Query)
                else
                    fail
                end if
            },
        jsonWithAQL::processJSON(ODBCConnection, CallBack, JSON, [], ObjectType).

%=====================================================================================================
% Replace WS ID with WS Name/WS DirId
%=====================================================================================================
class predicates
    replaceWSIDsWithNames : (odbcConnection ODBCConnection, string Old) -> string New.
clauses
    replaceWSIDsWithNames(ODBCConnection, Old) = New :-
        Len = string::length("#workspaces/"),
        if P1 = string::search(Old, "#workspaces/") and string::tryFront(Old, P1 + Len, _F, L) and P2 = string::search(L, "\"") then
            string::front(Old, P1 + Len + P2, Front, Last),
            WSID = string::rear(Front, P2),
            if tuple(WSName, DirId, _, _, _, _, _) = wsManager::tryGetInfo(ODBCConnection, toTerm(WSID)) then
                DirPath = dirManager::getPathDownFrom(ODBCConnection, 1, DirId)
            else
                WSName = "UNKNOWN",
                DirPath = []
            end if,
            Temp = string::replacePart(Front, P1 + Len, P2, string::concat(WSName, "/", toString(DirPath))),
            New = string::concat(Temp, replaceWSIDsWithNames(ODBCConnection, Last))
        else
            New = Old
        end if.

%=====================================================================================================
% Replace WS Name/WS DirId with WS ID
%=====================================================================================================
class predicates
    replaceWSNamesWithIDs : (odbcConnection ODBCConnection, string ImportObjName, string Old, integer ImportDir,
        setM{tuple{boolean IsError, string Message}} Messages, boolean ReturnError = true, varM_boolean IsError) -> string New.
clauses
    replaceWSNamesWithIDs(ODBCConnection, ImportObjName, Old, ImportDir, Messages, ReturnError, IsError) = New :-
        Len = string::length("#workspaces/"),
        if P1 = string::search(Old, "#workspaces/") and string::tryFront(Old, P1 + Len, _F, L) and P2 = string::search(L, "/") and
            string::tryFront(Old, P1 + Len + P2 + 1, Front, Last) and P3 = string::search(Last, "]")
        then
            string::front(Last, P3 + 1, _DirPath, Last1),
            string::front(Old, P1 + Len + P2, Front1, _),
            WSName = string::rear(Front1, P2),
            if WSID = wsManager::tryGetWSID(ODBCConnection, WSName, ImportDir) then
            elseif ReturnError = true then
                DirPath = dirManager::getPath(ODBCConnection, ImportDir),
                Messages:insert(
                    tuple(
                        %false, % REVISIT:
                        true,
                        string::format(
                            "Workspace '%\\%' is not found while importing '%'. Include it to the workspaces import list or import it first.",
                            string::concatWithDelimiter(DirPath, @"\"), WSName, ImportObjName))),
                WSID = 0
            else
                IsError:value := true,
                WSID = 0
            end if,
            Temp = string::replacePart(Front, P1 + Len, P2 + 1, toString(WSID)),
            New = string::concat(Temp, replaceWSNamesWithIDs(ODBCConnection, ImportObjName, Last1, ImportDir, Messages, ReturnError, IsError))
        else
            New = Old
        end if.

%
%=====================================================================================================
%=====================================================================================================
% JSON Data Migration Utility
%=====================================================================================================
%=====================================================================================================
%=====================================================================================================
% This is called from Workspaces, Widgets, Themes, StateStorage, Datapermissions - ALL Storeg JSON stuctures
%=====================================================================================================
clauses
    dataMigrate(ODBCConnection, NewVersion, JSON, NotifyUpdate_Callback, ObjectType, ObjectName) :-
        CallBack =
            { (_, Name, _, Object, Path, _, _) :-
                try
                    tryMigrate(ODBCConnection, NewVersion, Path, Name, Object, ObjectType, ObjectName),
                    NotifyUpdate_Callback()
                catch _ do
                    exception::raise_errorf("Contact PDC; Failure to Upgrade Data: %=% Object=%", ObjectType, ObjectName, Path)
                end try
            },
        jsonWithAQL::processJSON(ODBCConnection, CallBack, JSON, [], ObjectType).

%=====================================================================================================
% This predicate handles updates to a new version of the data structures
% If the predicate succeds, then the datastructure is saved to the DB!
%=====================================================================================================
class predicates
    tryMigrate : (odbcConnection, integer ToVersion, path, string Name, jsonObject, string ObjectType, string ObjectName) determ.
clauses
    tryMigrate(_, 2, Path, Name, Object, _ObjectType, _ObjectName) :-
        pathIsFound([p("locked")], [p(Name) | Path]),
        !,
        Object:removeKey("locked").

    tryMigrate(_, 2, Path, Name, Object, ObjectType, ObjectName) :-
        % Update KPI widget from attrQuery(AtributeDef*,FilterDef*,Parameters*) to values( {AttributeDef,FilterDef,Parameters}* }
        pathIsFound([p("attrQuery"), p("pdc-widget-kpi")], [p(Name) | Path]),
        !,
        o(AttrQuery) = Object:tryGet("attrQuery"),
        mustSucceed([p(Name) | Path], ObjectType, ObjectName,
            { () :-
                Attributes = AttrQuery:tryGet_array("attributes"),
                Filters = AttrQuery:tryGet_array("filters"),
                ValluesList =
                    [ o(O) ||
                        tuple(o(A), a(F)) = list::zip_nd(Attributes, Filters),
                        O = jsonObject::new(),
                        O:set_Integer("dataSourceID", 1),
                        O:set_Object("attribute", A),
                        O:set_Array("filter", F)
                    ],
                Object:set_Array("values", ValluesList),
                Object:removeKey("attrQuery")
            }).

    tryMigrate(_, 2, Path, Name, Object, ObjectType, ObjectName) :-
        % Update Gauge widget from values(AtributeDef*,FilterDef*,Parameters*) to values( {AttributeDef,FilterDef,Parameters}* }
        pathIsFound([p("values"), p("pdc-widget-gauge")], [p(Name) | Path]),
        !,
        o(Query) = Object:tryGet("values"),
        mustSucceed([p(Name) | Path], ObjectType, ObjectName,
            { () :-
                Attributes = Query:tryGet_array("attributes"),
                Filters = Query:tryGet_array("filters"),
                ValuesList =
                    [ o(O) ||
                        tuple(o(A), a(F)) = list::zip_nd(Attributes, Filters),
                        O = jsonObject::new(),
                        O:set_Integer("dataSourceID", 1),
                        O:set_Object("attribute", A),
                        O:set_Array("filter", F)
                    ],
                Object:removeKey("values"),
                Object:set_Array("values", ValuesList)
            }).

    tryMigrate(_, 2, Path, Name, Object, ObjectType, ObjectName) :-
        % Update Chart widget from values(AtributeDef*,FilterDef*,Parameters*,Valids*) to values( {AttributeDef,FilterDef,Parameters,Valid}* }
        pathIsFound([p("attrQueryMulti"), p("pdc-widget-chart")], [p(Name) | Path]),
        !,
        o(Query) = Object:tryGet("attrQueryMulti"),
        mustSucceed([p(Name) | Path], ObjectType, ObjectName,
            { () :-
                DataDescriptors = Query:tryGet_array("dataDescriptors"),
                Valids = Query:tryGet_array("valids"),
                Filters = Query:tryGet_array("filters"),
                Parameters = Query:tryGet_array("parameters"),
                ValuesList =
                    [ o(O) ||
                        tuple(a(D), a(F), o(V), o(P)) = list::zip_nd(DataDescriptors, Filters, Valids, Parameters),
                        O = jsonObject::new(),
                        O:set_Array("dataDescriptor", D),
                        O:set_Array("filter", F),
                        O:set_Object("valid", V),
                        DS = P:get_Integer_default("dataSourceID", 1),
                        P:removeKey("dataSourceID"),
                        O:set_Object("parameters", P),
                        O:set_integer("dataSourceID", DS)
                    ],
                Object:removeKey("attrQueryMulti"),
                AQM = jsonObject::new(),
                AQM:set_Array("attrQueries", ValuesList),
                AQM:set_boolean("enabled", true),
                Object:set_object("attrQueryMulti", AQM)
            }).

    tryMigrate(_, 2, Path, Name, Object, ObjectType, ObjectName) :-
        % Update Grid widget
        pathIsFound([p("pdc-widget-grid")], [p(Name) | Path]),
        not(pathIsFound([p("dataProperties"), p("pdc-widget-grid")], [p(Name) | Path])),
        not(pathIsFound([p("locked"), p("pdc-widget-grid")], [p(Name) | Path])),
        !,
        o(Query) = Object:tryGet("pdc-widget-grid"),
        mustSucceed([p(Name) | Path], ObjectType, ObjectName,
            { () :-
                Limit = Query:get_integer_default("limit", 100),
                Distinct = Query:get_boolean_default("distinct", false),
                NullHandling = Query:get_boolean_default("ignoreNulls", false),
                EndlessScrolling = Query:get_boolean_default("endlessScrolling", false),
                AttrQuery = Query:tryGet_array("attrQuery"),
                AttrQueryFilter = Query:tryGet_array("attrQueryFilter"),
                Query:removeKey("limit"),
                Query:removeKey("distinct"),
                Query:removeKey("ignoreNulls"),
                Query:removeKey("endlessScrolling"),
                Query:removeKey("attrQuery"),
                Query:removeKey("attrQueryFilter"),
                O = jsonObject::new(),
                O:set_integer("limit", Limit),
                O:set_boolean("distinct", Distinct),
                O:set_boolean("ignoreNulls", NullHandling),
                O:set_boolean("endlessScrolling", EndlessScrolling),
                O:set_array("attrQuery", AttrQuery),
                O:set_array("attrQueryFilter", AttrQueryFilter),
                O:set_integer("dataSourceID", 1),
                Query:set_object("dataProperties", O),
                Object:removeKey("pdc-widget-grid"),
                Object:set_object("pdc-widget-grid", Query)
            }).

    tryMigrate(_, 2, Path, Name, Object, ObjectType, ObjectName) :-
        % Update Grid widget (intermediate variant)
        pathIsFound([p("attributes"), p("pdc-widget-grid")], [p(Name) | Path]),
        !,
        o(Query) = Object:tryGet("attributes"),
        mustSucceed([p(Name) | Path], ObjectType, ObjectName,
            { () :-
                Object:removeKey("attributes"),
                Object:set_object("dataProperties", Query)
            }).

    tryMigrate(_, 2, Path, Name, Object, ObjectType, ObjectName) :-
        % Update GIS widget (intermediate variant)
        pathIsFound([p("attrQuery"), p("pdc-widget-gis")], [p(Name) | Path]),
        !,
        o(Query) = Object:tryGet("attrQuery"),
        mustSucceed([p(Name) | Path], ObjectType, ObjectName,
            { () :-
                Attributes = Query:tryGet_array("attributes"),
                Layers = Query:tryGet_array("layers"),
                Filters = Query:tryGet_array("filters"),
                NewLayerList =
                    [ o(O) ||
                        tuple(o(A), a(L), a(F)) = list::zip_nd(Attributes, Layers, Filters),
                        O = jsonObject::new(),
                        O:set_integer("dataSourceID", 1),
                        O:set_object("parameters", A),
                        L = [o(LActual) | _],
                        convertStringToAttribute(LActual, "autoSize"),
                        convertStringToAttribute(LActual, "autoColor"),
                        convertStringToAttribute(LActual, "size"),
                        convertStringToAttribute(LActual, "color"),
                        convertStringToAttribute(LActual, "text"),
                        convertStringToAttribute(LActual, "areaAutoColor"),
                        convertStringToAttribute(LActual, "polygonidentifier"),
                        convertStringToAttribute(LActual, "orderpointsby"),
                        convertStringToAttribute(LActual, "latitude"),
                        convertStringToAttribute(LActual, "longitude"),
                        convertStringToAttribute(LActual, "sourceLatitude"),
                        convertStringToAttribute(LActual, "sourceLongitude"),
                        convertStringToAttribute(LActual, "destinationLatitude"),
                        convertStringToAttribute(LActual, "destinationLongitude"),
                        convertStringToAttribute(LActual, "pointGrouping"),
                        convertStringToAttribute(LActual, "pointSGrouping"),
                        convertStringToAttribute(LActual, "pointDGrouping"),
                        convertStringToAttribute(LActual, "pieValue"),
                        convertStringToAttribute(LActual, "pieArgument"),
                        convertStringToAttribute(LActual, "kmlAttr"),
                        convertStringToAttribute(LActual, "iconAttr"),
                        O:set_object("attrQuery", LActual),
                        O:set_array("filter", F)
                    ],
                Object:removeKey("attrQuery"),
                Object:set_array("layers", NewLayerList)
            }).

    tryMigrate(_, 2, Path, Name, Object, ObjectType, ObjectName) :-
        % Update Color Mapping for workspaces
        % TODO -- app color mapping
        pathIsFound([p("entities-model-color-mapping"), p("_custom"), p("theme")], [p(Name) | Path]),
        !,
        o(Query) = Object:tryGet("entities-model-color-mapping"),
        mustSucceed([p(Name) | Path], ObjectType, ObjectName,
            { () :-
                NewColorMap =
                    [ o(O) ||
                        AttrName = Query:getKey_nd(),
                        o(ColorMap) = Query:get(AttrName),
                        O = jsonObject::new(),
                        O:set_integer("dataSourceID", 1),
                        O:set_string("attribute", AttrName),
                        O:set_object("colorMap", ColorMap)
                    ],
                Object:removeKey("entities-model-color-mapping"),
                Object:set_array("entities-model-color-mapping", NewColorMap)
            }).

    tryMigrate(_, 2, Path, Name, Object, ObjectType, ObjectName) :-
        % Update Attribite Filter
        pathIsFound([p("attributes"), p("pdc-widget-filter-attributes")], [p(Name) | Path]),
        !,
        a(Query) = Object:tryGet("attributes"),
        mustSucceed([p(Name) | Path], ObjectType, ObjectName,
            { () :-
                NewFilterList =
                    [ o(Filter) ||
                        o(Filter) = list::getMember_nd(Query),
                        if not(_ = Filter:tryGet_integer("dataSourceID")) then
                            Filter:set_integer("dataSourceID", 1)
                        end if
                    ],
                Object:removeKey("attributes"),
                Object:set_array("attributes", NewFilterList)
            }).

    % =========  Migrations to version 3  - 6 sep 2016 Leo =============================
    % Update Attribute FIlter to have ONLY one data representation
    tryMigrate(_, 3, Path, Name, Object, ObjectType, ObjectName) :-
        pathIsFound([p("attributes"), p("pdc-widget-filter-attributes")], [p(Name) | Path]),
        % See if this is an array of Objects containing dataSourceID and attribute
        a(AttrFilterList) = Object:tryGet("attributes"),
        [o(First) | _] = AttrFilterList,
        % Take DataSourceID from the first Object
        DataSourceID = First:tryGet("dataSourceID"),
        _ = First:tryGet("attribute"),
        !,
        mustSucceed([p(Name) | Path], ObjectType, ObjectName,
            { () :-
                % Remove dataSourceID from each individual object
                foreach o(O) in AttrFilterList do
                    O:removeKey("dataSourceID")
                end foreach,
                NewO = jsonObject::new(),
                NewO:set_array("attributes", AttrFilterList),
                NewO:set("dataSourceID", DataSourceID),
                Object:set_array("attributes", [o(NewO)])
            }).

    % =========  Migrations to version 4  - 10 sep 2016 Leo =============================
    % Drop old unused dataSourceID's - they cause false validation and spoils attribute ranamings
    tryMigrate(_, 4, Path, Name, Object, ObjectType, ObjectName) :-
        pathIsFound([p("attributes"), a, p("attributes"), p("pdc-widget-filter-attributes")], [p(Name) | Path]),
        a(Attributes) = Object:tryGet("attributes"),
        !,
        mustSucceed([p(Name) | Path], ObjectType, ObjectName,
            { () :-
                foreach o(O) in Attributes do
                    O:removeKey("dataSourceID")
                end foreach
            }).

    % =========  Migrations to version 5  - 22 nov 2018 AG =============================
    % 'emptyValuesAsZero' in charts default is changed from false to true in v1.7
    tryMigrate(_, 5, Path, Name, Object, ObjectType, ObjectName) :-
        pathIsFound([p("pdc-widget-chart"), p("values")], [p(Name) | Path]),
        o(ChartObj) = Object:tryGet("pdc-widget-chart"),
        !,
        mustSucceed([p(Name) | Path], ObjectType, ObjectName,
            { () :-
                EmptyValAsZero = "emptyValuesAsZero",
                if _ = ChartObj:tryGet_boolean(EmptyValAsZero) then
                else
                    ChartObj:set_boolean(EmptyValAsZero, false)
                end if
            }).

    % =========  Migrations to version 6  - 2 dec 2018 AG =============================
    % GANTT widget migration has been moved to version 7. No version 6 conversion.
    % =========  Migrations to version 7  - 6 dec 2018 AG =============================
    % move some properties from the Gantt object to the underlying Theme object in v1.7
    tryMigrate(_, 7, Path, Name, Object, ObjectType, ObjectName) :-
        pathIsFound([p("pdc-widget-gantt"), p("values")], [p(Name) | Path]),
        o(GantObj) = Object:tryGet("pdc-widget-gantt"),
        if o(Theme) = GantObj:tryGet("theme") then
            o(ThemeCustomObj) = Theme:tryGet("_custom")
        else
            Theme = jsonObject::new(),
            ThemeCustomObj = jsonObject::new(),
            Theme:set_object("_custom", ThemeCustomObj),
            GantObj:set_object("theme", Theme)
        end if,
        !,
        mustSucceed([p(Name) | Path], ObjectType, ObjectName,
            { () :-
                moveProperty(GantObj, "showHorizLines", ThemeCustomObj, ["widget-gantt-showHorizLines"]),
                moveProperty(GantObj, "barCursor", ThemeCustomObj, ["widget-gantt-barCursor"]),
                moveProperty(GantObj, "appointmentLayout", ThemeCustomObj, ["widget-gantt-appointmentLayout"]),
                moveProperty(GantObj, "showSeparatoryLinesInMargins", ThemeCustomObj, ["widget-gantt-showSeparatoryLinesInMargins"]),
                moveProperty(GantObj, "textAlignInMargins", ThemeCustomObj, ["widget-gantt-textAlignInMargins"]),
                moveProperty(GantObj, "sas_barBackColor", ThemeCustomObj, ["widget-gantt-sas-barBackColor"]),
                moveProperty(GantObj, "sas_barForeColor", ThemeCustomObj, ["widget-gantt-sas-barForeColor"]),
                moveProperty(GantObj, "sas_barPattern", ThemeCustomObj, ["widget-gantt-sas-barPattern"]),
                moveProperty(GantObj, "sas_textColor", ThemeCustomObj, ["widget-gantt-sas-textColor"]),
                moveProperty(GantObj, "sas_textOutsideColor", ThemeCustomObj, ["widget-gantt-sas-textOutsideColor"]),
                moveProperty(GantObj, "sas_bufferColor", ThemeCustomObj, ["widget-gantt-sas-bufferColor"]),
                moveProperty(GantObj, "sas_bufferTimeBefore", ThemeCustomObj, ["widget-gantt-sas-bufferTimeBefore"]),
                moveProperty(GantObj, "sas_bufferTimeAfter", ThemeCustomObj, ["widget-gantt-sas-bufferTimeAfter"]),
                moveProperty(GantObj, "sas_hideBuffers", ThemeCustomObj, ["widget-gantt-sas-hideBuffers"]),
                moveProperty(GantObj, "sas_towSpan", ThemeCustomObj, ["widget-gantt-sas-towSpan"]),
                moveProperty(GantObj, "sas_hasTowBefore", ThemeCustomObj, ["widget-gantt-sas-hasTowBefore"]),
                moveProperty(GantObj, "sas_hasTowAfter", ThemeCustomObj, ["widget-gantt-sas-hasTowAfter"]),
                deleteEmptyThemeIfNeeded(GantObj)
            }).

    % =========  Migrations to version 7  - 6 dec 2018 AG =============================
    % move some properties from the Gauge object to the underlying Theme object in v1.7
    tryMigrate(_, 7, Path, Name, Object, ObjectType, ObjectName) :-
        pathIsFound([p("pdc-widget-gauge"), p("values")], [p(Name) | Path]),
        o(Gauge) = Object:tryGet("pdc-widget-gauge"),
        if o(Theme) = Gauge:tryGet("theme") then
            o(ThemeCustom) = Theme:tryGet("_custom")
        else
            Theme = jsonObject::new(),
            ThemeCustom = jsonObject::new(),
            Theme:set_object("_custom", ThemeCustom),
            Gauge:set_object("theme", Theme)
        end if,
        !,
        mustSucceed([p(Name) | Path], ObjectType, ObjectName,
            { () :-
                moveProperty(Gauge, "bar_baseValue", ThemeCustom, ["widget-gauge-bar_baseValue"]),
                moveProperty(Gauge, "bar_formatChooserField", ThemeCustom, ["widget-gauge-bar_valuesFormat"]),
                moveProperty(Gauge, "bar_marginBottom", ThemeCustom, ["widget-gauge-bar_marginBottom"]),
                moveProperty(Gauge, "bar_marginLeft", ThemeCustom, ["widget-gauge-bar_marginLeft"]),
                moveProperty(Gauge, "bar_marginRight", ThemeCustom, ["widget-gauge-bar_marginRight"]),
                moveProperty(Gauge, "bar_marginTop", ThemeCustom, ["widget-gauge-bar_marginTop"]),
                moveProperty(Gauge, "circular_RangeContainerWidth", ThemeCustom, ["widget-gauge-bar_labelConnectorWidth"]),
                moveProperty(Gauge, "circular_subValueIndicatorOffset", ThemeCustom,
                    ["gauge-circle-sub-indicator-offset", "gauge-line-sub-indicator-offset"]),
                moveProperty(Gauge, "circular_subValueIndicatorType", ThemeCustom,
                    ["gauge-circle-sub-indicator-type", "gauge-line-sub-indicator-type"]),
                moveProperty(Gauge, "circular_valueIndicatorOffset", ThemeCustom,
                    ["gauge-line-main-indicator-offset", "gauge-circle-main-indicator-offset"]),
                moveProperty(Gauge, "circular_valueIndicatorType", ThemeCustom,
                    ["gauge-line-main-indicator-type", "gauge-circle-main-indicator-type"]),
                moveProperty(Gauge, "labelFontColor", ThemeCustom, ["widget-gauge-bar_labelFontColor"]),
                moveProperty(Gauge, "labelFontSize", ThemeCustom, ["widget-gauge-bar_labelFontSize"]),
                moveProperty(Gauge, "labelVisible", ThemeCustom, ["widget-gauge-bar_labelVisible", "gauge-scale_label-visible"]),
                moveProperty(Gauge, "linear_GeometryOrientation", ThemeCustom, ["gauge-line-geometry-orientation"]),
                moveProperty(Gauge, "linear_RangeContainerBackgroundColor", ThemeCustom, ["gauge-line-scale-color", "gauge-circle-scale-color"]),
                moveProperty(Gauge, "linear_RangeContainerWidth", ThemeCustom, ["gauge-line-scale-width", "gauge-circle-scale-width"]),
                moveProperty(Gauge, "majorTickColor", ThemeCustom, ["gauge-line-tick-color"]),
                moveProperty(Gauge, "majorTickIntervalValue", ThemeCustom, ["gauge-line-tick-intervals"]),
                moveProperty(Gauge, "majorTickLength", ThemeCustom, ["gauge-line-tick-length"]),
                moveProperty(Gauge, "majorTickVisible", ThemeCustom, ["gauge-line-tick-visible"]),
                moveProperty(Gauge, "majorTickWidth", ThemeCustom, ["gauge-line-tick-width"]),
                moveProperty(Gauge, "minorTickColor", ThemeCustom, ["minorTickColor"]),
                moveProperty(Gauge, "minorTickLength", ThemeCustom, ["gauge-line-tick-minor-length"]),
                moveProperty(Gauge, "minorTickVisible", ThemeCustom, ["gauge-line-tick-minor-visible"]),
                moveProperty(Gauge, "minorTickWidth", ThemeCustom, ["gauge-line-tick-minor-width"]),
                moveProperty(Gauge, "tooltipVisible", ThemeCustom, ["widget-gauge-tooltipVisible"]),
                moveProperty(Gauge, "rangeColorAsPercentage", ThemeCustom, ["range-color-as-percentage"]),
                moveProperty(Gauge, "rangeContainerColor", ThemeCustom, ["gauge-ranges"]),
                moveProperty(Gauge, "scaleLabel_UseRangeColors", ThemeCustom, ["widget-gauge-bar-scaleLabel_UseRangeColors"]),
                moveProperty(Gauge, "subValueIndicatorColor", ThemeCustom, ["gauge-line-sub-indicator-color", "gauge-circle-sub-indicator-color"]),
                moveProperty(Gauge, "tooltipBackColor", ThemeCustom, ["widget-gauge-tooltipBackColor"]),
                moveProperty(Gauge, "tooltipFontColor", ThemeCustom, ["widget-gauge-tooltipFontColor"]),
                moveProperty(Gauge, "tooltipFontSize", ThemeCustom, ["widget-gauge-tooltipFontSize"]),
                moveProperty(Gauge, "tooltip_formatChooserField", ThemeCustom, ["widget-gauge-tooltipFormat"]),
                moveProperty(Gauge, "valueIndicatorBackgroundColor", ThemeCustom, ["gauge-line-main-indicator-backcolor"]),
                moveProperty(Gauge, "valueIndicatorColor", ThemeCustom, ["gauge-line-main-indicator-color", "gauge-circle-main-indicator-color"]),
                moveProperty(Gauge, "valueIndicatorNeedleWidth", ThemeCustom, ["gauge-circle-main-indicator-width"]),
                moveProperty(Gauge, "valueIndicatorRangeBarSize", ThemeCustom, ["gauge-line-main-indicator-size"]),
                moveProperty(Gauge, "value_FontColor", ThemeCustom, ["gauge-scale-label-font-color"]),
                moveProperty(Gauge, "value_FontSize", ThemeCustom, ["gauge-scale-label-font-size"]),
                moveProperty(Gauge, "value_UseRangeColors", ThemeCustom, ["gauge-scale-label-use-range-color"]),
                moveProperty(Gauge, "value_formatChooserField", ThemeCustom, ["gauge-scale_label-format"]),
                moveProperty(Gauge, "subValueIndicatorLength", ThemeCustom, ["gauge-line-sub-indicator-length"]),
                moveProperty(Gauge, "circular_subValueIndicatorWidth", ThemeCustom, ["gauge-circle-sub-indicator-width"]),
                moveProperty(Gauge, "titleVisible", ThemeCustom, ["gauge-title-visible"]),
                moveProperty(Gauge, "bar_labelIndent", ThemeCustom, ["widget-gauge-bar_labelIndent"]),
                deleteEmptyThemeIfNeeded(Gauge)
            }).

    % move some properties from the KPI object to the underlying Theme object in v1.7
    tryMigrate(_, 7, Path, Name, Object, ObjectType, ObjectName) :-
        pathIsFound([p("pdc-widget-kpi"), p("values")], [p(Name) | Path]),
        o(KPI) = Object:tryGet("pdc-widget-kpi"),
        if o(Theme) = KPI:tryGet("theme") then
            o(ThemeCustom) = Theme:tryGet("_custom")
        else
            Theme = jsonObject::new(),
            ThemeCustom = jsonObject::new(),
            Theme:set_object("_custom", ThemeCustom),
            KPI:set_object("theme", Theme)
        end if,
        !,
        mustSucceed([p(Name) | Path], ObjectType, ObjectName,
            { () :-
                moveProperty(KPI, "templateUsage", ThemeCustom, ["widget-kpi-alignment"]),
                deleteEmptyThemeIfNeeded(KPI)
            }).

    % Apply some changes for Charts in v1.7
    tryMigrate(_, 8, Path, Name, Object, _ObjectType, _ObjectName) :-
        pathIsFound([p("pdc-widget-chart"), p("values")], [p(Name) | Path]),
        o(Chart) = Object:tryGet("pdc-widget-chart"),
        if o(X) = Chart:tryGet("chartAxisField_X") then
            removeMinMax(X)
        end if,
        if o(Y) = Chart:tryGet("chartAxisField_Y") then
            removeMinMax(Y)
        end if,
        if o(ChartAxisArray) = Chart:tryGet("ChartAxisArrayField") then
            foreach Index = std::iterate(10) do
                AUXName = string::format("AUX_%", Index),
                if o(AUX) = ChartAxisArray:tryGet(AUXName) then
                    removeMinMax(AUX)
                end if
            end foreach
        end if.

    % move some properties from the GRID object to the underlying Theme object in v1.7
    tryMigrate(_, 9, Path, Name, Object, ObjectType, ObjectName) :-
        pathIsFound([p("pdc-widget-grid"), p("values")], [p(Name) | Path]),
        o(GRID) = Object:tryGet("pdc-widget-grid"),
        if o(Theme) = GRID:tryGet("theme") then
            o(ThemeCustom) = Theme:tryGet("_custom")
        else
            Theme = jsonObject::new(),
            ThemeCustom = jsonObject::new(),
            Theme:set_object("_custom", ThemeCustom),
            GRID:set_object("theme", Theme)
        end if,
        !,
        mustSucceed([p(Name) | Path], ObjectType, ObjectName,
            { () :-
                moveProperty(GRID, "allowColumnResizing", ThemeCustom, ["widget-grid-column-resize"]),
                moveProperty(GRID, "hoverEnabled", ThemeCustom, ["widget-grid-hover-enabled"]),
                moveProperty(GRID, "searchPanelShow", ThemeCustom, ["widget-grid-show-search"]),
                moveProperty(GRID, "searchPanelWidth", ThemeCustom, ["widget-grid-search-panel-width"]),
                moveProperty(GRID, "showRowLines", ThemeCustom, ["widget-grid-show-row-lines"]),
                moveProperty(GRID, "showColumnLines", ThemeCustom, ["widget-grid-show-column-lines"]),
                moveProperty(GRID, "showColumnHeaders", ThemeCustom, ["widget-grid-show-column-headers"]),
                moveProperty(GRID, "rowAlternation", ThemeCustom, ["widget-grid-row-alternation"]),
                moveProperty(GRID, "wordWrapEnabled", ThemeCustom, ["widget-grid-wrap-enabled"]),
                deleteEmptyThemeIfNeeded(GRID)
            }).

    % Apply some changes for Charts
    tryMigrate(_, 10, Path, Name, Object, ObjectType, ObjectName) :-
        pathIsFound([p("pdc-widget-chart"), p("values")], [p(Name) | Path]),
        o(CHART) = Object:tryGet("pdc-widget-chart"),
        if o(Theme) = CHART:tryGet("theme") then
            o(ThemeCustom) = Theme:tryGet("_custom")
        else
            Theme = jsonObject::new(),
            ThemeCustom = jsonObject::new(),
            Theme:set_object("_custom", ThemeCustom),
            CHART:set_object("theme", Theme)
        end if,
        !,
        mustSucceed([p(Name) | Path], ObjectType, ObjectName,
            { () :-
                moveProperty(CHART, "colorAssignment", ThemeCustom, ["widget-chart-var-coloring-colorAssignment"]),
                moveProperty(CHART, "palette", ThemeCustom, ["widget-chart-var-coloring-palette"]),
                moveProperty(CHART, "paletteExtensionMode", ThemeCustom, ["widget-chart-var-coloring-paletteExtensionMode"]),
                moveProperty(CHART, "singleSeriesColor", ThemeCustom, ["widget-chart-var-coloring-singleSeriesColor"]),
                moveProperty(CHART, "colorMapPriority", ThemeCustom, ["widget-chart-var-coloring-colorMapPriority"]),
                moveProperty(CHART, "chartCustomStyles", ThemeCustom, ["widget-chart-var-styling-chartCustomStyles"]),
                moveProperty(CHART, "showPointsInArea", ThemeCustom, ["widget-chart-var-geometryMisc-showPointsInArea"]),
                moveProperty(CHART, "showPointsInLines", ThemeCustom, ["widget-chart-var-geometryMisc-showPointsInLines"]),
                moveProperty(CHART, "setStacked", ThemeCustom, ["widget-chart-var-geometryMisc-setStacked"]),
                moveProperty(CHART, "showEmptyBars", ThemeCustom, ["widget-chart-var-geometryMisc-showEmptyBars"]),
                moveProperty(CHART, "emptyValuesAsZero", ThemeCustom, ["widget-chart-var-geometryMisc-emptyValuesAsZero"]),
                moveProperty(CHART, "mergeSeriesByStack", ThemeCustom, ["widget-chart-var-geometryMisc-mergeSeriesByStack"]),
                moveProperty(CHART, "minBarSize", ThemeCustom, ["widget-chart-var-barOptions-minBarSize"]),
                moveProperty(CHART, "barPadding", ThemeCustom, ["widget-chart-var-barOptions-barPadding"]),
                moveProperty(CHART, "barGroupPadding", ThemeCustom, ["widget-chart-var-barOptions-barGroupPadding"]),
                moveProperty(CHART, "diameterPie", ThemeCustom, ["widget-chart-var-pieOptions-diameter"]),
                moveProperty(CHART, "legendVisible", ThemeCustom, ["widget-chart-var-legend-legendVisible"]),
                moveProperty(CHART, "legendPositionInsideOutside", ThemeCustom, ["widget-chart-var-legend-legendPositionInsideOutside"]),
                moveProperty(CHART, "legendColumnCountHoriz", ThemeCustom, ["widget-chart-var-legend-legendColumnCountHoriz"]),
                moveProperty(CHART, "legendColumnCountVert", ThemeCustom, ["widget-chart-var-legend-legendColumnCountVert"]),
                moveProperty(CHART, "scrollOrZoom_show", ThemeCustom, ["widget-chart-var-scrollBarOld-scrollOrZoom-show"]),
                moveProperty(CHART, "scrollOrZoom_adjustScale", ThemeCustom, ["widget-chart-var-scrollBarOld-scrollOrZoom-adjustScale"]),
                moveProperty(CHART, "scrollOrZoom_rangeSelector_position", ThemeCustom,
                    ["widget-chart-var-scrollBarOld-scrollOrZoom-rangeSelector-position"]),
                moveProperty(CHART, "scrollOrZoom_rangeSelector_chartType", ThemeCustom,
                    ["widget-chart-var-scrollBarOld-scrollOrZoom-rangeSelector-chartType"]),
                moveProperty(CHART, "zoom_Arguments", ThemeCustom, ["widget-chart-var-zoomingAndScrollingNew-zoom-Arguments"]),
                moveProperty(CHART, "scroll_Arguments", ThemeCustom, ["widget-chart-var-zoomingAndScrollingNew-scroll-Arguments"]),
                moveProperty(CHART, "zoom_Values", ThemeCustom, ["widget-chart-var-zoomingAndScrollingNew-zoom-Values"]),
                moveProperty(CHART, "scroll_Values", ThemeCustom, ["widget-chart-var-zoomingAndScrollingNew-scroll-Values"]),
                moveProperty(CHART, "scrollBar_show", ThemeCustom, ["widget-chart-var-zoomingAndScrollingNew-scrollBar-show"]),
                moveProperty(CHART, "scrollBar_position", ThemeCustom, ["widget-chart-var-zoomingAndScrollingNew-scrollBar-position"]),
                moveProperty(CHART, "tooltips_backcolor", ThemeCustom, ["widget-chart-var-tooltips-backcolor"]),
                moveProperty(CHART, "tooltips_fontColor", ThemeCustom, ["widget-chart-var-tooltips-fontColor"]),
                moveProperty(CHART, "tooltips_shared", ThemeCustom, ["widget-chart-var-tooltips-shared"]),
                moveProperty(CHART, "labelXY_backgroundColor", ThemeCustom, ["widget-chart-var-pointLabels-color-backgroundColor"]),
                moveProperty(CHART, "labelXY_backgroundColor_for_onlyOneLabelPerStack", ThemeCustom,
                    ["widget-chart-var-pointLabels-onlyOneLabelPerStack-backColor"]),
                moveProperty(CHART, "labelXY_fontColor", ThemeCustom, ["widget-chart-var-pointLabels-color-fontColor"]),
                moveProperty(CHART, "labelXY_fontColor_for_onlyOneLabelPerStack", ThemeCustom,
                    ["widget-chart-var-pointLabels-onlyOneLabelPerStack-fontColor"]),
                moveProperty(CHART, "labelXY_borderColor", ThemeCustom, ["widget-chart-var-pointLabels-color-borderColor"]),
                moveProperty(CHART, "d3_labelColor", ThemeCustom, ["widget-chart-var-pointLabels-D3-labelColor"]),
                moveProperty(CHART, "d3_labelShow", ThemeCustom, ["widget-chart-var-pointLabels-D3-show"]),
                moveProperty(CHART, "d3_label_ShowInLabel", ThemeCustom, ["widget-chart-var-pointLabels-showInLabel-d3"]),
                moveProperty(CHART, "d3_labelInOneLine", ThemeCustom, ["widget-chart-var-pointLabels-D3-labelInOneLine"]),
                moveProperty(CHART, "d3_labelHideRadius", ThemeCustom, ["widget-chart-var-pointLabels-D3-labelHideRadius"]),
                moveProperty(CHART, "d3_legendPosition", ThemeCustom, ["widget-chart-var-legend-legendPosition-D3"]),
                moveProperty(CHART, "d3_labelPositionHoriz", ThemeCustom, ["widget-chart-var-pointLabels-D3-labelPositionHoriz"]),
                moveProperty(CHART, "d3_labelPositionVert", ThemeCustom, ["widget-chart-var-pointLabels-D3-labelPositionVert"]),
                moveProperty(CHART, "labelXY_onlyOneLabelPerStack", ThemeCustom, ["widget-chart-var-pointLabels-onlyOneLabelPerStack-enable"]),
                moveProperty(CHART, "labelXY_show", ThemeCustom, ["widget-chart-var-pointLabels-XY-show"]),
                moveProperty(CHART, "labelXY_position", ThemeCustom, ["widget-chart-var-pointLabels-XY-position"]),
                moveProperty(CHART, "labelXY_verticalOffset", ThemeCustom, ["widget-chart-var-pointLabels-XY-verticalOffset"]),
                moveProperty(CHART, "labelXY_horizontalOffset", ThemeCustom, ["widget-chart-var-pointLabels-XY-horizontalOffset"]),
                moveProperty(CHART, "labelXY_connectorVisible", ThemeCustom, ["widget-chart-var-pointLabels-XY-connectorVisible"]),
                moveProperty(CHART, "labelXY_textFormat_standard_multi", ThemeCustom, ["widget-chart-var-pointLabels-showInLabel-standard"]),
                moveProperty(CHART, "labelXY_textFormat_bubble_multi", ThemeCustom, ["widget-chart-var-pointLabels-showInLabel-bubble"]),
                moveProperty(CHART, "labelXY_textFormat_range", ThemeCustom, ["widget-chart-var-pointLabels-showInLabel-range"]),
                moveProperty(CHART, "labelXY_textFormat_fiscal", ThemeCustom, ["widget-chart-var-pointLabels-showInLabel-fiscal"]),
                moveProperty(CHART, "labelXY_rotationAngle", ThemeCustom, ["widget-chart-var-pointLabels-XY-rotationAngle"]),
                moveProperty(CHART, "labelXY_alignment", ThemeCustom, ["widget-chart-var-pointLabels-XY-alignment"]),
                moveProperty(CHART, "labelXY_useDefaultColor", ThemeCustom, ["widget-chart-var-pointLabels-color-useDefaultColor"]),
                moveProperty(CHART, "labelXY_useDefaultColor_for_onlyOneLabelPerStack", ThemeCustom,
                    ["widget-chart-var-pointLabels-onlyOneLabelPerStack-useDefaultColor"]),
                moveProperty(CHART, "labelXY_borderVisible", ThemeCustom, ["widget-chart-var-pointLabels-color-borderVisible"]),
                moveProperty(CHART, "labelXY_resolveLabelOverlapping", ThemeCustom, ["widget-chart-var-pointLabels-XY-resolveLabelOverlapping"]),
                moveProperty(CHART, "showPieLabelsBool", ThemeCustom, ["widget-chart-var-pointLabels-Pie-show"]),
                moveProperty(CHART, "showPieLabelsThreshold", ThemeCustom, ["widget-chart-var-pointLabels-Pie-showPieLabelsThreshold"]),
                moveProperty(CHART, "labelPie_textFormat_multi", ThemeCustom, ["widget-chart-var-pointLabels-showInLabel-pie"]),
                moveProperty(CHART, "labelPie_addSeriesName", ThemeCustom, ["widget-chart-var-pointLabels-Pie-addSeriesName"]),
                moveProperty(CHART, "labelPie_connectorVisible", ThemeCustom, ["widget-chart-var-pointLabels-Pie-connectorVisible"]),
                moveProperty(CHART, "labelPie_rotationAngle", ThemeCustom, ["widget-chart-var-pointLabels-Pie-rotationAngle"]),
                moveProperty(CHART, "labelPie_radialOffset", ThemeCustom, ["widget-chart-var-pointLabels-Pie-radialOffset"]),
                moveProperty(CHART, "labelPie_useDefaultFontColor", ThemeCustom, ["widget-chart-var-pointLabels-Pie-useDefaultFontColor"]),
                moveProperty(CHART, "labelPie_position", ThemeCustom, ["widget-chart-var-pointLabels-Pie-position"]),
                moveProperty(CHART, "labelPie_resolveLabelOverlapping", ThemeCustom, ["widget-chart-var-pointLabels-Pie-resolveLabelOverlapping"]),
                moveProperty(CHART, "labelPie_fontColor", ThemeCustom, ["widget-chart-var-pointLabels-Pie-fontColor"]),
                moveProperty(CHART, "argumentAngle", ThemeCustom, ["widget-chart-var-axis-horizontalAxis-argumentAngle"]),
                moveProperty(CHART, "horizontalAxis_overlappingBehavior", ThemeCustom, ["widget-chart-var-axis-horizontalAxis-overlappingBehavior"]),
                moveProperty(CHART, "synchronizeMultiAxes", ThemeCustom, ["widget-chart-var-axis-synchronizeMultiAxes"]),
                if LegendPosition = CHART:tryGet_string("legendPosition") and LegendPosition2 = CHART:tryGet_string("legendPosition2") then
                    if LegendPosition = "horiz" then
                        ThemeCustom:set_string("widget-chart-var-legend-legendAlignmentHoriz", LegendPosition2),
                        if LegendPosition2 = "bottom" then
                            ThemeCustom:set_string("widget-chart-var-legend-legendAlignmentVert", "right")
                        end if,
                        if LegendPosition2 = "top" then
                            ThemeCustom:set_string("widget-chart-var-legend-legendAlignmentVert", "left")
                        end if
                    else
                        ThemeCustom:set_string("widget-chart-var-legend-legendAlignmentVert", LegendPosition2),
                        if LegendPosition2 = "right" then
                            ThemeCustom:set_string("widget-chart-var-legend-legendAlignmentHoriz", "bottom")
                        end if,
                        if LegendPosition2 = "left" then
                            ThemeCustom:set_string("widget-chart-var-legend-legendAlignmentHoriz", "top")
                        end if
                    end if,
                    CHART:removeKey("legendPosition2")
                end if,
                moveProperty(CHART, "legendPosition", ThemeCustom, ["widget-chart-var-legend-legendPosition"]),
                if _ = CHART:tryGet("d3_labelHideWidth") or _ = CHART:tryGet("d3_labelHideHeight") then
                    HideSizeObj = ThemeCustom:set_newObject("widget-chart-var-pointLabels-D3-labelHideSize"),
                    if Width = CHART:tryGet("d3_labelHideWidth") then
                        HideSizeObj:set("width", Width),
                        CHART:removeKey("d3_labelHideWidth")
                    end if,
                    if Height = CHART:tryGet("d3_labelHideHeight") then
                        HideSizeObj:set("height", Height),
                        CHART:removeKey("d3_labelHideHeight")
                    end if
                end if,
                deleteEmptyThemeIfNeeded(CHART)
            }).

    % move some properties from the GANTT object to the underlying Theme object in v1.7
    tryMigrate(_, 11, Path, Name, Object, ObjectType, ObjectName) :-
        pathIsFound([p("pdc-widget-gantt"), p("values")], [p(Name) | Path]),
        o(GANTT) = Object:tryGet("pdc-widget-gantt"),
        if o(Theme) = GANTT:tryGet("theme") then
            o(ThemeCustom) = Theme:tryGet("_custom")
        else
            Theme = jsonObject::new(),
            ThemeCustom = jsonObject::new(),
            Theme:set_object("_custom", ThemeCustom),
            GANTT:set_object("theme", Theme)
        end if,
        !,
        mustSucceed([p(Name) | Path], ObjectType, ObjectName,
            { () :-
                moveProperty(GANTT, "showGanttHeader", ThemeCustom, ["	widget-gantt-header-showGanttHeader"]),
                moveProperty(GANTT, "llHeaderHeight", ThemeCustom, ["widget-gantt-header-llHeaderHeight"]),
                moveProperty(GANTT, "hideEmptyResources", ThemeCustom, ["widget-gantt-dataRetrieving-hideEmptyResources"]),
                moveProperty(GANTT, "filterBarsByGroups", ThemeCustom, ["widget-gantt-dataRetrieving-filterBarsByGroups"]),
                moveProperty(GANTT, "retrieveGroupsWhenDateIsChanged", ThemeCustom, ["widget-gantt-dataRetrieving-retrieveGroupsWhenDateIsChanged"]),
                moveProperty(GANTT, "retrieveDataFromBackendMode", ThemeCustom, ["widget-gantt-periodSelecton-retrieveDataFromBackendMode"]),
                moveProperty(GANTT, "initialDateToday", ThemeCustom, ["widget-gantt-periodSelecton-initialDateToday"]),
                moveProperty(GANTT, "initialDate", ThemeCustom, ["widget-gantt-periodSelecton-initialDate"]),
                moveProperty(GANTT, "minDate", ThemeCustom, ["widget-gantt-timeLine-minDate"]),
                moveProperty(GANTT, "maxDate", ThemeCustom, ["widget-gantt-timeLine-maxDate"]),
                moveProperty(GANTT, "cellDuration", ThemeCustom, ["widget-gantt-timeLine-cellDuration"]),
                moveProperty(GANTT, "showZoomBox", ThemeCustom, ["widget-gantt-zoomBox-showZoomBox"]),
                moveProperty(GANTT, "zoomValues", ThemeCustom, ["widget-gantt-zoomBox-zoomValues"]),
                moveProperty(GANTT, "showStretch", ThemeCustom, ["widget-gantt-scaling-showStretch"]),
                moveProperty(GANTT, "scaling", ThemeCustom, ["widget-gantt-scaling-scaling"]),
                moveProperty(GANTT, "timeCellWidth", ThemeCustom, ["widget-gantt-scaling-timeCellWidth"]),
                moveProperty(GANTT, "minTimeCellWidthForFit", ThemeCustom, ["widget-gantt-scaling-minTimeCellWidthForFit"]),
                deleteEmptyThemeIfNeeded(GANTT)
            }).

    % Convert pdc-widget-cards2 to new format
    tryMigrate(_, 12, Path, Name, Object, _ObjectType, _ObjectName) :-
        pathIsFound([p("pdc-widget-cards2"), p("values")], [p(Name) | Path]),
        if InnerObj = Object:tryGet_object("pdc-widget-cards2") and DataCardJSONObj = InnerObj:tryGet_object("dataCard") and
            HTMLTemplateJSONObj = InnerObj:tryGet_object("htmlTemplate")
        then
            InnerObj:removeKey("dataCard"),
            InnerObj:removeKey("htmlTemplate"),
            MultiCardJSONObj = jsonObject::new(),
            MultiCardJSONObj:set_object("dataCard", DataCardJSONObj),
            MultiCardJSONObj:set_object("htmlTemplate", HTMLTemplateJSONObj),
            InnerObj:set_array("multiCard", [o(MultiCardJSONObj)])
        end if.

    % Apply some changes for Charts
    tryMigrate(_, 13, Path, Name, Object, ObjectType, ObjectName) :-
        pathIsFound([p("pdc-widget-chart"), p("values")], [p(Name) | Path]),
        o(CHART) = Object:tryGet("pdc-widget-chart"),
        if o(Theme) = CHART:tryGet("theme") then
            o(ThemeCustom) = Theme:tryGet("_custom"),
            if Val = ThemeCustom:tryGet_boolean("widget-chart-var-geometryMisc-mergeSeriesByStack") then
                NewVal = if Val = true then false else true end if
            else
                NewVal = true
            end if,
            ThemeCustom:set_boolean("widget-chart-var-coloring-separateColorsToSideBySideStacks", NewVal)
        else
            Theme = jsonObject::new(),
            ThemeCustom = jsonObject::new(),
            ThemeCustom:set_boolean("widget-chart-var-coloring-separateColorsToSideBySideStacks", true),
            Theme:set_object("_custom", ThemeCustom),
            CHART:set_object("theme", Theme)
        end if,
        !,
        mustSucceed([p(Name) | Path], ObjectType, ObjectName,
            { () :-
                moveProperty(CHART, "rotateXY", ThemeCustom, ["widget-chart-var-axis-rotateXY"]),
                moveProperty(CHART, "fullStacked", ThemeCustom, ["widget-chart-var-geometryMisc-fullStacked"]),
                moveProperty(CHART, "asPolarChart", ThemeCustom, ["widget-chart-var-geometryMisc-asPolarChart"]),
                deleteEmptyThemeIfNeeded(CHART)
            }).

    % Workspace theme 'use-apply-button' property migration
    tryMigrate(_, 14, Path, Name, Object, _ObjectType, _ObjectName) :-
        pathIsFound([p("_custom"), p("theme")], [p(Name) | Path]),
        if o(WSTheme) = Object:tryGet("_custom") then
            if ValOld = WSTheme:tryGet_boolean("use-apply-button") then
                if _ = WSTheme:tryGet("workspace-apply-mode") then
                elseif ValOld = true then
                    WSTheme:set_string("workspace-apply-mode", "semiauto")
                else
                    WSTheme:set_string("workspace-apply-mode", "auto")
                end if,
                WSTheme:removeKey("use-apply-button")
            end if
        end if.

    % Move some changes for Charts: v. 1.7 AG: Apr 27, 2020
    tryMigrate(_, 15, Path, Name, Object, ObjectType, ObjectName) :-
        pathIsFound([p("pdc-widget-chart"), p("values")], [p(Name) | Path]),
        o(CHART) = Object:tryGet("pdc-widget-chart"),
        if o(Theme) = CHART:tryGet("theme") then
            o(ThemeCustom) = Theme:tryGet("_custom")
        else
            Theme = jsonObject::new(),
            ThemeCustom = jsonObject::new(),
            Theme:set_object("_custom", ThemeCustom),
            CHART:set_object("theme", Theme)
        end if,
        !,
        mustSucceed([p(Name) | Path], ObjectType, ObjectName,
            { () :-
                moveProperty(CHART, "chartAxisField_X", ThemeCustom, ["widget-chart-var-axis-Actual-ChartAxisField_X"]),
                moveProperty(CHART, "chartAxisField_Y", ThemeCustom, ["widget-chart-var-Actual-ChartAxisField_Y"]),
                moveProperty(CHART, "ChartAxisArrayField", ThemeCustom, ["widget-chart-var-Actual-ChartAxisField_Arr"]),
                moveProperty(CHART, "chartStrips", ThemeCustom, ["widget-chart-var-AxisStrips-ActualStrips"]),
                moveProperty(CHART, "chartConstantLines", ThemeCustom, ["widget-chart-var-AxisConstantLines-ActualConstantLines"]),
                moveProperty(CHART, "chartBreaks", ThemeCustom, ["widget-chart-var-AxisBreaks-ActualBreaks"]),
                deleteEmptyThemeIfNeeded(CHART)
            }).

class predicates
    removeMinMax : (jsonObject JSON).
clauses
    removeMinMax(Obj) :-
        if false = Obj:get_boolean_default("useMinValue", false) then
            Obj:removeKey("minValue")
        end if,
        if false = Obj:get_boolean_default("useMaxValue", false) then
            Obj:removeKey("maxValue")
        end if.

class predicates
    deleteEmptyThemeIfNeeded : (jsonObject Widget).
clauses
    deleteEmptyThemeIfNeeded(Widget) :-
        if o(Theme) = Widget:tryGet("theme") and o(Custom) = Theme:tryGet("_custom") and list::length(Custom:keyList) = 0 and
            list::length(Theme:keyList) = 1
        then
            Widget:removeKey("theme")
        end if.

class predicates
    moveProperty : (jsonObject FromObj, string PropName, jsonObject ToObj, string* NewPropNames).
clauses
    moveProperty(FromObj, PropName, ToObj, NewPropNames) :-
        if Value = FromObj:tryGet(PropName) then
            foreach NewPropName in NewPropNames do
                if not(_ = ToObj:tryGet(NewPropName)) then
                    ToObj:set(NewPropName, Value)
                end if
            end foreach,
            FromObj:removeKey(PropName)
        end if.

class predicates
    convertStringToAttribute : (jsonObject O, string Key).
clauses
    convertStringToAttribute(O, Key) :-
        if V = O:tryGet_string(Key) then
            O:removeKey(Key),
            Attr = jsonObject::new(),
            Attr:set_string("attribute", V),
            O:set_object(Key, Attr)
        end if.

%=====================================================================================================
% Little helper to ensure no unnoticed fails
%=====================================================================================================
class predicates
    mustSucceed : (path, ObjectType, ObjectName, predicate_dt).
clauses
    mustSucceed(Path, ObjectType, ObjectName, Predicate) :-
        if Predicate() then
            log::writef(log::debug, "Data Upgrade done for: %=% Object=%", ObjectType, ObjectName, Path)
        else
            exception::raise_errorf("Contact PDC; Failure to Upgrade Data: %=% Object=%", ObjectType, ObjectName, Path)
        end if.

%=====================================================================================================
% Called during Program initialization to check if JSON datastructures needs to be updated
%=====================================================================================================
constants
    sql_GetVersion = "SELECT dataVersion FROM wwVersion".
    sql_UpdateVersion = "UPDATE wwVersion SET dataVersion=?".

class predicates
    migrate : (odbcConnection ODBCConnection, integer Version).
clauses
    migrate(ODBCConnection, Version) :-
        foreach dataMigrateListner_db(P) do
            foreach ConvertVersion = std::fromTo(Version, currentDataVersion) do
                P(ODBCConnection, userStore::systemUser, ConvertVersion)
            end foreach
        end foreach.

clauses
    checkDataMigration(ODBCConnection, UpgradeFlagIsSet) :-
        Stmt = ODBCConnection:execDirect(sql_GetVersion),
        try
            if not(Stmt:fetch()) then
                exception::raise_definiteUser("Data Version do not exist in DB")
            end if,
            DBVersion = Stmt:getColumnValue_integer(1)
        finally
            Stmt:free()
        end try,
        if 0 = DBVersion then
            ODBCConnection:execCommand(sql_UpdateVersion, [integer(currentDataVersion)])
        elseif DBVersion > currentDataVersion then
            exception::raise_definiteUser("Program version is older than DB version. You need a new version of the Program")
        elseif DBVersion < currentDataVersion then
            if UpgradeFlagIsSet = false then
                exception::raise_definiteUser("DB version is older than Program version. Please upgrade the database by -UpgradeDB option.")
            else
                migrate(ODBCConnection, DBVersion + 1),
                ODBCConnection:execCommand(sql_UpdateVersion, [integer(currentDataVersion)])
            end if
        end if.

%=====================================================================================================
% Called after Import to check if JSON datastructures needs to be updated
%=====================================================================================================
clauses
    checkDataMigrationAfterImport(ODBCConnection, Version) :-
        if currentDataVersion < Version then
            exception::raise_definiteUser("Imported version is newer than program version. You need a new version of the Program")
        else
            migrate(ODBCConnection, Version + 1)
        end if.

%=====================================================================================================
% Listeners handling
%=====================================================================================================
class facts
    dataMigrateListner_db : (dataMigrateListner).

clauses
    addDataMigrateListner(P) :-
        assert(dataMigrateListner_db(P)).

%=====================================================================================================
% Used by Leo for experiments
%=====================================================================================================
constants
    collect_attribute_references : boolean = false [compiletimesetting].
    collect_datasourceid_references : boolean = false [compiletimesetting].
    use_factsfile : boolean = false [compiletimesetting].

class facts - collectinfo
    collected_attributeref : (path, string ObjectType, string ObjectName) [used].

clauses
    init() :-
        if true = use_factsfile then
            file::consult("c:\\temp\\dd.txt", collectinfo)
        end if.

clauses
    terminate() :-
        if collect_attribute_references = true or collect_datasourceid_references = true then
            ListOfReversedPaths =
                [ tuple(ObjectType, ObjectName, PathReversed) ||
                    collected_attributeref(Path, ObjectType, ObjectName),
                    PathReversed = list::reverse(Path)
                ],
            SortedListOfReversedPaths = list::sort(ListOfReversedPaths),
            if use_factsfile = true then
                List =
                    [ tuple(ObjectType, ObjectName, PathReversed) ||
                        tuple(ObjectType, ObjectName, Path) in SortedListOfReversedPaths,
                        PathReversed = list::reverse(Path)
                    ],
                retractAll(collected_attributeref(_, _, _)),
                foreach tuple(ObjectType, ObjectName, Path) in List do
                    assert(collected_attributeref(Path, ObjectType, ObjectName))
                end foreach,
                file::save("c:\\temp\\dd.txt", collectinfo)
            else
                % Write to a nice readable file
                S = outputStream_file::create("c:\\temp\\dd.txt"),
                foreach tuple(ObjectType, ObjectName, Path) in SortedListOfReversedPaths do
                    S:writef("%: % ==> %\n", ObjectType, ObjectName, Path)
                end foreach,
                S:close
            end if
        end if.

class predicates
    addNodePath : (path, string ObjectType, string ObjectName) [used].
    addNodePath1 : (path, string ObjectType, string ObjectName) [used].
    skipafterValues : (path) -> path [used].

clauses
    addNodePath(Path, ObjectType, ObjectName) :-
        Path1 = skipafterValues(Path),
        addNodePath1(Path1, ObjectType, ObjectName).

    addNodePath1(Path, _, _) :-
        attributeref(Path),
        !.

    addNodePath1(Path, ObjectType, ObjectName) :-
        collected_attributeref(Path, ObjectType, ObjectName),
        !.

    addNodePath1(Path, ObjectType, ObjectName) :-
        assert(collected_attributeref(Path, ObjectType, ObjectName)).

    skipafterValues([]) = [] :-
        !.

    skipafterValues([p("attribute"), a, p("filter") | _]) = [p("attribute"), a, p("filter")] :-
        !.

    skipafterValues([p("attribute"), a, p("left") | _]) = [p("attribute"), a, p("left")] :-
        !.

    skipafterValues([p("attribute"), a, p("right") | _]) = [p("attribute"), a, p("right")] :-
        !.

    skipafterValues([p("entities-model-color-mapping"), p("_custom") | _]) = [p("entities-model-color-mapping"), p("_custom")] :-
        !.

    skipafterValues([p(WidgetName), p("values") | _]) = [p(WidgetName)] :-
        string::hasPrefix(WidgetName, "pdc-widget", _),
        !.

    skipafterValues([H | T]) = [H | Rest] :-
        Rest = skipafterValues(T).

end implement jsonWithAQL
