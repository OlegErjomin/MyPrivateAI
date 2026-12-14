% Copyright PDC

namespace wwPlatform

interface attribute

domains
    periodAttributeType = from_; to; event; none.
    attributetype = b; s; i; r; date; time; datetime; bigint.
    join = join(string SourceSQLColInLowerCase, string DestSQLColInLowerCase).

properties
    name : string.
    type : attributetype.
    sqlCol : string.
    referEntity : string.
    multiColJoin : join*.
    description : string.
    label : string.
    periodAttributeType : periodAttributeType.
    expression : string.
    %
    % Properties used for functions
    isInput : boolean.
    order : integer. % Order in input - Registered for All attributes; sequence in SQL Server
    %
    isAutoAddedReverseLink : boolean.
    %
    % Retrieved from the Datasource
    length : integer.
    isNullable : boolean.
    %
    isLinkToPrimaryKey : boolean.
    hasForeignKey : boolean.
    %
    % Prepared Information used to calculate Default paths
    targetRowDoesAlwaysExists : boolean.
    estimatedNoOfRowsForLink : integer.
    %
    isAnalyzed : boolean.

predicates
    getPeriodType : (periodAttributeType) -> string PeriodType.

end interface attribute
