% Copyright PDC

namespace wwPlatform

class timeZones
    open core

properties
    names : string* (o).

properties
    gmtTZid : integer (o).

predicates
    init : ().

predicates
    getTimeZoneIdFromIANNAName : (string IANZTZName) -> integer Id.

predicates
    getIANATZNamesFromWindowsTZName : (string WindowsTZName) -> string* IANATZName.

predicates
    tryGetWindowsTZNameFromIANATZName : (string IANZTZName) -> string WindowsTZName nondeterm.

predicates
    getGoldTimeZone : (string DataSourceName, string WindowsTZName) -> string IANZTZName.

predicates
    getTimeFormatter : (integer ZoneId) -> timeFormatter.

predicates
    formatDateTimeForSQL : (integer ZoneId, gmtTimeValue DateTime) -> string DateTimeStringForSQLInSpecifiedTZ.

end class timeZones
