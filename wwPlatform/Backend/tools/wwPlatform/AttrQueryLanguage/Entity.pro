% Copyright PDC

namespace wwPlatform

implement entity

facts
    name : string.
    sqlTable : string.
    keyAttributeName : string.
    isUniqueKey : boolean.
    defaultAttributeName : string.
    label : string.
    attributes : mapM{string AttributeName, attribute Atrtibute}.
    description : string.
    sortAttributeName : string.
    predefinedEntityCallBack : entityModel::predefinedEntityCallBack.
    keyIsAutoGen : boolean.
    isSystemVersioned : boolean.
    isSysUserExists : boolean.
    isSysDeletedExists : boolean.
    isFunc : boolean.
    isScalarFunc : boolean.
    isView : boolean.
    isVirtual : boolean.
    isEditableVirtualEntity : boolean.
    allowToAnalyzeView : boolean.
    isAnalyzed : boolean.
    historyEntity : string.

clauses
    new(EntityName, SQLTable, KeyAttribute, IsUniqueKey, DefaultAttribute, Label, AttributeList, Description, SortAttribute, CallBack, KeyIsAutoGen,
            IsFunction, IsScalarFunction, IsView, IsVirtual, AllowToAnalyzeView, IsSystemVersioned, IsSysUserExists, IsSysDeletedExists, IsAnalyzed,
            IsEditableVirtualEntity, HistoryEntity) :-
        name := EntityName,
        sqlTable := SQLTable,
        keyAttributeName := KeyAttribute,
        isUniqueKey := IsUniqueKey,
        defaultAttributeName := DefaultAttribute,
        label := Label,
        attributes := AttributeList,
        description := Description,
        sortAttributeName := SortAttribute,
        predefinedEntityCallBack := CallBack,
        keyIsAutoGen := KeyIsAutoGen,
        isFunc := IsFunction,
        isScalarFunc := IsScalarFunction,
        isView := IsView,
        isVirtual := IsVirtual,
        isEditableVirtualEntity := IsEditableVirtualEntity,
        allowToAnalyzeView := AllowToAnalyzeView,
        isSystemVersioned := IsSystemVersioned,
        isSysUserExists := IsSysUserExists,
        isSysDeletedExists := IsSysDeletedExists,
        isAnalyzed := IsAnalyzed,
        historyEntity := HistoryEntity.

clauses
    getAttribute(AttributeName) = Attribute :-
        if Attribute = attributes:tryGet(AttributeName) then
        else
            serviceException::userError("Unknown Atribute: ", AttributeName)
        end if.

    tryGetAttribute(AttributeName) = attributes:tryGet(AttributeName).

end implement entity
