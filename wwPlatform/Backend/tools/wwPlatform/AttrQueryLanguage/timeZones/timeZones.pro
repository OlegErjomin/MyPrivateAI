% Copyright PDC

namespace wwPlatform

implement timeZones
    open core, pfc\log

class facts - tzInfo
    tz : (integer ZoneID, string ZoneName).
    tzRef : (integer ZoneID, integer CanonicalZoneID).
    map_IannaTZ_MSTZ : (string IANATZName, string MSTZ, integer GoldenArea).
    tzFileName : string := "timeZones.db".

% Trick to ensure module initialization
class facts
    timeZoneNames : string* := time_api::getTimeZoneNames() [immediate].

class facts
    timeZoneNameCache : mapM{string ZoneName, integer ZoneID} := mapM_redBlack::new() [constant].
    timeZoneGoldenAreaMap : mapM{string WindowsTZName, string IANATZName} := mapM_redBlack::new() [constant].
    timeZoneDBIANAMap : mapM{string WindowsTZName, string* IANATZName} := mapM_redBlack::new() [constant].

%=====================================================================================================
% Get Time zone names
%=====================================================================================================
clauses
    names() = timeZoneNames.

clauses
    gmtTZid() = getTimeZoneIdFromIANNAName("Etc/UTC").

%=====================================================================================================
% Initialize IANA time zones from the external Prolog DB
%=====================================================================================================
clauses
    init() :-
        try
            % Calculate full path name
            FullTZFileName =
                if filename::isAbsolutePath(tzFileName) then
                    tzFileName
                else
                    filename::createPath(filename::getPath(mainExe::getFilename()), tzFileName)
                end if,
            file::consult(FullTZFileName, tzInfo),
            foreach tz(ID, Name) do
                NormalizedID = getIDFromRef(ID),
                timeZoneNameCache:set(Name, NormalizedID)
            end foreach,
            %
            foreach map_IannaTZ_MSTZ(IANATZName, WindowsTZName, 1) do
                timeZoneGoldenAreaMap:set(WindowsTZName, IANATZName)
            end foreach,
            %
            foreach map_IannaTZ_MSTZ(IANATZName, WindowsTZName, _) do
                if L = timeZoneDBIANAMap:tryGet(WindowsTZName) then
                    timeZoneDBIANAMap:set(WindowsTZName, [IANATZName | L])
                else
                    timeZoneDBIANAMap:set(WindowsTZName, [IANATZName])
                end if
            end foreach
            %,unitTest()
        catch _ do
            serviceException::userError("IANA time zone database does not exist")
        end try.

%=====================================================================================================
% Unit test: convert from any TZ to any TZ (it runs for ~6 hours)
%=====================================================================================================
/*
constants
    fileName : string = "tzConvertNewDB.txt".

class predicates
    unitTest : ().
clauses
    unitTest() :-
        TimeZoneNames = [ tuple(TZID, TZName) || tz(TZID, TZName) ],
        foreach tuple(TZID, TZName) in TimeZoneNames do
            foreach tuple(TZID1, TZName1) in TimeZoneNames do
                try
                    DT = convertStrStampFromTZToTZ(TZID, TZID1, "2023-01-01 10:00:00"),
                    DTNorm = string::replaceAll(DT, ".000", ""),
                    DT1 = convertStrStampFromTZToTZ(TZID1, TZID, DTNorm),
                    DTNorm1 = string::replaceAll(DT1, ".000", ""),
                    Success = if DTNorm1 = "2023-01-01 10:00:00" then "+++" else "---" end if,
                    file::appendString(fileName, string::concat(TZName, ",", TZName1, ",", Success, "\n"))
                catch _ do
                    file::appendString(fileName, string::concat(TZName, ",", TZName1, ",", "###Not converted#", "\n"))
                end try
            end foreach
        end foreach.
*/
%=====================================================================================================
% Get IANA TZ names from DB MS Windows TZ Name
%=====================================================================================================
clauses
    getIANATZNamesFromWindowsTZName(WindowsTZName) = timeZoneDBIANAMap:tryGet(WindowsTZName) otherwise [].

%=====================================================================================================
% Get IANA TZ golden name from DB TZ Name
%=====================================================================================================
clauses
    getGoldTimeZone(DataSourceName, WindowsTZName) = IANATZName :-
        if IANATZName = timeZoneGoldenAreaMap:tryGet(WindowsTZName) then
        else
            IANATZName = "Etc/GMT",
            log::writef(log::error, "Timezone '%s' does not exist for data source '%s'. Select correct one.", WindowsTZName, DataSourceName)
        end if.

%=====================================================================================================
% Get Time zone Id by Iana name
%=====================================================================================================
clauses
    getTimeZoneIdFromIANNAName(Name) = timeZoneNameCache:tryGet(Name) otherwise serviceException::userError("Timezone does not exist: ", Name).

%=====================================================================================================
% Get DB TZ Name from IANA TZ
%=====================================================================================================
clauses
    tryGetWindowsTZNameFromIANATZName(IANATZName) = WindowsTZName :-
        map_IannaTZ_MSTZ(IANATZName, WindowsTZName, _).

%=====================================================================================================
% Get normalized zone ID
%=====================================================================================================
class predicates
    getIDFromRef : (integer ID) -> integer NormalizedID.
clauses
    getIDFromRef(ID) = NormalizedID :-
        tzRef(ID, CanonicalID),
        !,
        NormalizedID = getIDFromRef(CanonicalID).
    getIDFromRef(ID) = ID.

%=====================================================================================================
% Format a DateTimeValue into a string for a given TZ
%=====================================================================================================
clauses
    formatDateTimeForSQL(ZoneId, GMTDateTimeValue) = DateTimeStringForSQLInSpecifiedTZ :-
        GMTTime = time::newFromGMT(GMTDateTimeValue),
        TimeFormatter = getTimeFormatter(ZoneId),
        TimeFormatter:getDateAndTimeDetailed(GMTTime, Year, Month, Day, Hour, Minute, Second),
        DateTimeStringForSQLInSpecifiedTZ = string::format("%04-%02-%02 %02:%02:%06.3", Year, Month, Day, Hour, Minute, Second).

%=====================================================================================================
% Get VIP Timeformatter for given TZ
%=====================================================================================================
%class predicates
%    getTimeFormatter : (integer ZoneId) -> timeFormatter.
clauses
    getTImeFormatter(ZoneID) = TimeFOrmatter :-
        if tz(ZoneId, IANATZName) then
        else
            serviceException::userErrorf("Timezone % does not exist ", ZoneId)
        end if,
        WindowsTZName =
            if WinTZName = tryGetWindowsTZNameFromIANATZName(IANATZName) then
                WinTZName
            elseif tzRef(X, ZoneID) and tz(X, IANATZNameOther) and WinTZNameOther = tryGetWindowsTZNameFromIANATZName(IANATZNameOther) then
                WinTZNameOther
            else
                serviceException::userErrorf("Error! can not handle Time Zone: %", IANATZName)
            end if,
        TimeZoneInfo = timeformatter::getTimeZoneInformation(WindowsTZName),
        TimeFormatter = timeFormatter::new(TimeZoneInfo).

%=====================================================================================================
% MAP: IANA TZ Name -> MS TZ Name: see IANAWindowsTzMap.db
% Generated from:
% https://stackoverflow.com/questions/17348807/how-to-translate-between-windows-and-iana-time-zones
% https://unicode.org/repos/cldr/trunk/common/supplemental/windowsZones.xml
% map_IannaTZ_MSTZ(IANA TZ Name, MS DB TZ Name, 1 - if IANA TZ Name is "golden")
%=====================================================================================================
clauses
%    map_IannaTZ_MSTZ("Etc/GMT+12", "Dateline Standard Time", 1).

end implement timeZones
