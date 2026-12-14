% Copyright PDC

namespace wwPlatform

class attribute : attribute

constructors
    newPredef : (string Name, attributetype Type, string Description, string Label, string ReferEntity = "", join* MultiColJoinList = []).
    new : (string Name, attributetype Type, string SQLCol, string Expression, string ReferEntity, join* MultiColJoinList, string Description,
        string Label, periodAttributeType PeriodType, boolean IsNullable, integer Length, boolean IsInput, integer Order,
        boolean IsAutoAddedReverseLink, boolean IsLinkToPrimaryKey, boolean HasForeignKey, boolean TargetRowDoesAlwaysExists,
        integer EstimatedNoOfRowsForLink, boolean IsAnalysed).

end class attribute
