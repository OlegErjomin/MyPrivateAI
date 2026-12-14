% Copyright PDC

namespace wwPlatform

implement attribute

facts
    name : string.
    type : attributetype.
    sqlCol : string.
    expression : string.
    referEntity : string.
    multiColJoin : join*.
    description : string.
    label : string.
    periodAttributeType : periodAttributeType.
    isNullable : boolean := true.
    length : integer.
    isInput : boolean.
    order : integer.
    isAutoAddedReverseLink : boolean.
    %
    isLinkToPrimaryKey : boolean.
    hasForeignKey : boolean.
    %
    targetRowDoesAlwaysExists : boolean.
    estimatedNoOfRowsForLink : integer.
    %
    isAnalyzed : boolean.

clauses
    newPredef(Name, Type, Description, Label, ReferEntity, MultiColJoinList) :-
        new(Name, Type, Name, "", ReferEntity, MultiColJoinList, Description, Label, none, false, 0, false, 0, false, false, false, false, -1, false).

clauses
    new(Name, Type, SQLCol, Expression, ReferEntity, MultiColJoinList, Description, Label, PeriodType, IsNullable, Length, IsInput, Order,
            IsAutoAddedReverseLink, IsLinkToPrimaryKey, HasForeignKey, TargetRowDoesAlwaysExists, EstimatedNoOfRowsForLink, IsAnalysed) :-
        name := Name,
        type := Type,
        sqlCol := SQLCol,
        expression := Expression,
        referEntity := ReferEntity,
        multiColJoin := MultiColJoinList,
        description := Description,
        label := Label,
        periodAttributeType := PeriodType,
        isNullable := IsNullable,
        length := Length,
        isInput := IsInput,
        order := Order,
        isAutoAddedReverseLink := IsAutoAddedReverseLink,
        isLinkToPrimaryKey := IsLinkToPrimaryKey,
        hasForeignKey := HasForeignKey,
        targetRowDoesAlwaysExists := TargetRowDoesAlwaysExists,
        estimatedNoOfRowsForLink := EstimatedNoOfRowsForLink,
        isAnalyzed := IsAnalysed.

clauses
    getPeriodType(from_) = "Start".
    getPeriodType(to) = "End".
    getPeriodType(event) = "Event".
    getPeriodType(none) = "None".

end implement attribute
