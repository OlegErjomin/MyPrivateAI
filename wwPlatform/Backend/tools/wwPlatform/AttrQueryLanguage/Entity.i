% Copyright PDC

namespace wwPlatform

interface entity

%domains
%    attributeMap = mapM{string AttributeName, attribute Atrtibute}.
properties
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
    %
    isFunc : boolean.
    isScalarFunc : boolean.
    isView : boolean.
    isVirtual : boolean.
    isEditableVirtualEntity : boolean.
    %
    allowToAnalyzeView : boolean.
    %
    % Identity cols; as it is called in MSSQL; Retrieved from Datasource
    keyIsAutoGen : boolean.
    %
    isAnalyzed : boolean.
    %
    isSystemVersioned : boolean.
    %
    isSysUserExists : boolean.
    %
    isSysDeletedExists : boolean.
    %
    historyEntity : string.

predicates
    getAttribute : (string AttributeName) -> attribute Attribute.
    tryGetAttribute : (string AttributeName) -> attribute Attribute determ.

end interface entity
