% Copyright PDC

namespace wwPlatform

class entity : entity

constructors
    new : (string EntityName, string SQLTable, string KeyAttributeName, boolean IsUniqueKey, string DefaultAttributeName, string EntityLabel,
        mapM{string AttributeName, attribute Atrtibute} AttributeList, string Description, string SortAttributeName,
        entityModel::predefinedEntityCallBack CallBack, boolean KeyIsAutoGen, boolean IsFunction, boolean IsScalarFunc, boolean IsViev,
        boolean IsVirtual, boolean AllowToAnalyzeView, boolean IsSystemVersioned, boolean IsSysUserExists, boolean IsSysDeletedExists,
        boolean IsAnalyzed, boolean IsEditableVirtualEntity = false, string HistoryEntity = "").

end class entity
