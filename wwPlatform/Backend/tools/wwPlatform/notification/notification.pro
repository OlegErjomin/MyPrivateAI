% Copyright (c) PDC A/S

namespace wwPlatform

implement notification
    open core, json, dbManagement, attrQueryService, dataSources, pfc\log, appSettings

domains
    date = tuple{integer Y, integer M, integer D}.
    notificationCacheDomain =
        tuple{integer Type, string Title, string Recurrence, string EmailTitle, string MailTempate, string DataQuery, integer WSID,
            boolean IsEnabled, tuple{string* ToEmails, string* CCEmails}, boolean NoEventToHandle, boolean IsDeleted}.

domains
    % Recurrence spec: https://learn.microsoft.com/en-us/graph/outlook-schedule-recurring-events#recurrence-patterns
    % when to check
    timeOfDay = duration.
    % Recurrence pattern
    interval = integer.
    dayOfWeek = positive [0..6].
    dayOfMonth = positive [1..31].
    month = positive [1..12].
    weekNumber = first; second; third; fourth; last.
    recurrencePattern =
        noRecurrence;
        daily(interval);
        weekly(interval, dayOfWeek*);
        absoluteMonthly(interval, dayOfMonth);
        relativeMonthly(interval, dayOfWeek*, weekNumber);
        absoluteYearly(interval, month, dayOfMonth);
        relativeYearly(interval, dayOfWeek*, weekNumber, month).
    % Recurrence range
    recurrenceRange =
        numbered(integer NumberOfOccurences, time StartDate);
        endDate(time StartDate, time EndDate);
        noEnd(time StartDate).
    % Recurrence
    recurrence = recurrence(timeOfDay, recurrencePattern, recurrenceRange).

constants
    notificationJobTableName = "notificationjob".
    notificationToTableName = "notificationtorecipients".
    notificationCCTableName = "notificationccrecipients".
    dummyPerson = -1.

class facts
    isDebugBuild : boolean := false.
    connectionString : string :=
        "Driver={ODBC Driver 18 for SQL Server}; Server=wwPF-SQL01.pdc.xx; Database=DfkNotification; Trusted_Connection=yes;app=Dfk_Dashboard;TrustServerCertificate=yes;MARS_Connection=yes;".
    notificationCache : mapM{integer Id, notificationCacheDomain} := mapM_redBlack_cas::new().
    cs : criticalSection := criticalSection::new() [immediate].
    userstore : userstore := erroneous.

%=====================================================================================================
% Init
%=====================================================================================================
clauses
    init(ODBCConnection, UserStore, IncludeNotificationComponent) :-
        if IncludeNotificationComponent = true then
            if DefaultDataSourceID = tryGetIDByName(ODBCConnection, "Default") then
                tuple(_, ConnectionString, _, _, _, _, _, _) = getDataSource(ODBCConnection, DefaultDataSourceID),
                connectionString := ConnectionString
            else
                serviceException::userError("Default data source is unknown")
            end if,
            userStore := UserStore,
            log::write(log::debug, "Init Notification component"),
            addDataInsertListener(notificationJobTableName, { (_, DefaultCode, _, _) = callDefaultCodeAndClearCache(DefaultCode) }),
            addDataUpdateListener(notificationJobTableName, { (_, DefaultCode, _, _, _) = callDefaultCodeAndClearCache(DefaultCode) }),
            addDataDeleteListener(notificationJobTableName, { (_, DefaultCode, _, _) = callDefaultCodeAndClearCache(DefaultCode) }),
            addDataInsertListener(notificationToTableName, onInsertEmails),
            addDataUpdateListener(notificationToTableName, { (_, DefaultCode, _, _, _) = callDefaultCodeAndClearCache(DefaultCode) }),
            addDataDeleteListener(notificationToTableName, { (_, DefaultCode, _, _) = callDefaultCodeAndClearCache(DefaultCode) }),
            addDataInsertListener(notificationCCTableName, onInsertEmails),
            addDataUpdateListener(notificationCCTableName, { (_, DefaultCode, _, _, _) = callDefaultCodeAndClearCache(DefaultCode) }),
            addDataDeleteListener(notificationCCTableName, { (_, DefaultCode, _, _) = callDefaultCodeAndClearCache(DefaultCode) }),
            addActionButtonListener("ProcessNow", processNotificationJobNow),
            addActionButtonListener("ClearLog", clearLog),
            addActionButtonListener("GetRecurrence", getRecurrence),
            addActionButtonListener("CloneNotificationJob", cloneNotificationJob),
            addActionButtonListener("ClearLogs", clearLogs),
            collectNotificationJobs(),
            _ = thread::start(checkNotificationLoop)
        end if.

%=====================================================================================================
% onInsert To/CC Emails
%=====================================================================================================
class predicates
    onInsertEmails : (odbcConnection ODBCConnection, function{jsonValue} DefaultCode, field*, integer CurrentUser) -> jsonValue Result.
clauses
    onInsertEmails(ODBCConnection, DefaultCode, FieldList, _) = Result :-
        if NotificationJobId = tryGetIntegerFromFieldList("notificationjobid", FieldList) and
            RecipientId = tryGetIntegerFromFieldList("recipientid", FieldList)
        then
            checkIfManagerHRAreAllowedAsRecipients(ODBCConnection, NotificationJobId, RecipientId),
            Result = DefaultCode(),
            clearNotificationJobCache()
        else
            serviceException::userError("Recipient Id should be specified")
        end if.

class predicates
    callDefaultCodeAndClearCache : (function{jsonValue} DefaultCode) -> jsonValue Result.
clauses
    callDefaultCodeAndClearCache(DefaultCode) = R :-
        try
            R = DefaultCode()
        catch _ do
            R = n
        end try,
        clearNotificationJobCache().

%=====================================================================================================
% Listeners: clear notification job cache
%=====================================================================================================
class predicates
    clearNotificationJobCache : ().
clauses
    clearNotificationJobCache() :-
        cs:enter(),
        notificationCache:clear(),
        cs:leave().

%=====================================================================================================
% Reactions to Buttons
%=====================================================================================================
class predicates
    processNotificationJobNow : actionButtonListener.
clauses
    processNotificationJobNow(_, _UserID, _, Parameters) = n :-
        ODBCConnection = getDfkODBCConnection(),
        try
            if NotificationJobId = Parameters:tryGet_integer("NotificationJobId") then
                processNotificationJob(ODBCConnection, NotificationJobId, tuple(0, 0, 0), true)
            else
                serviceException::userError("Select only one notification job")
            end if
        finally
            ODBCConnection:disconnect()
        end try.

%=====================================================================================================
% Clear Log
%=====================================================================================================
constants
    sqlClearLog = @"DELETE FROM NotificationLog WHERE NotificationJobId=?".

class predicates
    clearLog : actionButtonListener.
clauses
    clearLog(_, _UserID, _, Parameters) = n :-
        ODBCConnection = getDfkODBCConnection(),
        try
            if NotificationJobId = Parameters:tryGet_integer("NotificationJobId") then
                ODBCConnection:execCommand(sqlClearLog, [integer(NotificationJobId)])
            else
                serviceException::userError("Select only one notification job")
            end if
        catch _ do
            log::write(log::debug, "Choose only one Notification job.")
        finally
            ODBCConnection:disconnect()
        end try.

%=====================================================================================================
% Clear Logs
%=====================================================================================================
constants
    sqlClearNotificationPersonLog = @"DELETE FROM NotificationPersonLog WHERE TimeStamp < ?".
    sqlClearNotificationListEmailLog =
        @"DELETE FROM NotificationListEmailLog WHERE ListLogId in (SELECT Id FROM NotificationListLog WHERE TimeStamp < ?)".
    sqlClearNotificationListLog = @"DELETE FROM NotificationListLog WHERE TimeStamp < ?".

class predicates
    clearLogs : actionButtonListener.
clauses
    clearLogs(_, _UserID, _, Parameters) = n :-
        ODBCConnection = getDfkODBCConnection(),
        try
            if MonthsToKeep = Parameters:tryGet_integer("MonthsToKeep") then
                ODBCConnection:timeFormatter := timeFormatter::new_UTC(),
                Now = time::getCurrentGmtTimeValue(),
                TimeStamp = time::newFromGMT(Now),
                TimeStamp:subtractCalendarDuration(calendarDuration::new(0, MonthsToKeep, 0, 0, 0, 0)),
                dbUtils::transaction(ODBCConnection,
                    {  :-
                        ODBCConnection:execCommand(sqlClearNotificationPersonLog, [gmtTimeValue(TimeStamp:gmtTimeValue)]),
                        ODBCConnection:execCommand(sqlClearNotificationListEmailLog, [gmtTimeValue(TimeStamp:gmtTimeValue)]),
                        ODBCConnection:execCommand(sqlClearNotificationListLog, [gmtTimeValue(TimeStamp:gmtTimeValue)])
                    })
            end if
        catch _ do
            log::write(log::debug, "ClearLogs failed")
        finally
            ODBCConnection:disconnect()
        end try.

%=====================================================================================================
% Get Recurrence
%=====================================================================================================
class predicates
    getRecurrence : actionButtonListener.
clauses
    getRecurrence(_ODBCConnection, _UserID, _, Parameters) = n :-
        if NotificationJobId = Parameters:tryGet_integer("NotificationJobId") then
            tuple(_Type, _Title, RecurrenceJSONStr, _EmailTitle, _MailTempate, _DataQuery, _WSID, _, _Emails, _, _) =
                getNotificationJob(NotificationJobId),
            _Recurrence = getRecurrence(RecurrenceJSONStr)
        else
            serviceException::userError("Select only one notification job")
        end if.

%=====================================================================================================
% Clone Notification Job
%=====================================================================================================
constants
    sql_InsertNotificationJob =
        "INSERT INTO NotificationJob (NotificationType,Title,Recurrence, MailTemplate, DataQuery, Enabled, EmailTitle, WSID, SysUser, SysDeleted) VALUES (?,?,?,?,?,?,?,?,?,?)".

class predicates
    cloneNotificationJob : actionButtonListener.
clauses
    cloneNotificationJob(_ODBCConnection, UserID, _, Parameters) = n :-
        if NotificationJobId = Parameters:tryGet_integer("NotificationJobId") then
            tuple(Type, Title, RecurrenceJSONStr, EmailTitle, MailTempate, DataQuery, WSID, IsEnabled, _Emails, _, _) =
                getNotificationJob(NotificationJobId),
            ODBCConnection = getDfkODBCConnection(),
            try
                ODBCConnection:execCommand(sql_InsertNotificationJob,
                    [
                        integer(Type),
                        string(Title),
                        string(RecurrenceJSONStr),
                        string(MailTempate),
                        string(DataQuery),
                        boolean(IsEnabled),
                        string(EmailTitle),
                        integer(WSID),
                        integer(UserID),
                        integer(0)
                    ])
            catch _ do
                serviceException::userError("Cannot clone notification job")
            finally
                ODBCConnection:disconnect()
            end try
        else
            serviceException::userError("Select only one notification job")
        end if.

%=====================================================================================================
% Separate thread every 5 minutes: 60000 * 5
%=====================================================================================================
constants
    fiveMinutes = 300000. /* REVISIT: set correct value*/

class predicates
    checkNotificationLoop : runnable.
clauses
    checkNotificationLoop() :-
        processNotificationJobsInLoop(),
        multiThread_native::sleep(fiveMinutes),
        checkNotificationLoop().

%=====================================================================================================
% Process notification jobs
%=====================================================================================================
class predicates
    processNotificationJobsInLoop : ().
clauses
    processNotificationJobsInLoop() :-
        ODBCConnection = getDfkODBCConnection(),
        try
            if [] = notificationCache:asList then
                collectNotificationJobs()
            end if,
            processNotificationJobs(ODBCConnection, notificationCache)
        catch Tr do
            exception::continue_unknown(Tr)
        finally
            OdbcConnection:disconnect()
        end try.


%=====================================================================================================
% Collect notification jobs
%=====================================================================================================
class predicates
    collectNotificationJobs : ().
clauses
    collectNotificationJobs() :-
        ODBCConnection = getDfkODBCConnection(),
        try
            SQL = @"SELECT Id, NotificationType, WSID, Enabled, SysDeleted, Title, Recurrence, MailTemplate, DataQuery, EmailTitle
                FROM [dbo].[NotificationJob]",
            Stmt = ODBCConnection:execDirect(SQL),
            try
                if oracle = getServerType(ODBCConnection) then
                    Stmt:bindCol_boolean(4),
                    Stmt:bindCol_boolean(5),
                    Stmt:bindCol_string(6, 2048),
                    Stmt:bindCol_string(7, 102400),
                    Stmt:bindCol_string(8, 204800),
                    Stmt:bindCol_string(9, 102400),
                    Stmt:bindCol_string(10, 2048)
                end if,
                foreach Stmt:fetch_nd() do
                    Id = Stmt:getColumnValue_integer(1),
                    Type = Stmt:getColumnValue_integer(2),
                    WSID = Stmt:getColumnValue_integer(3),
                    IsEnabled = Stmt:getColumnValue_boolean(4),
                    IsDeleted = Stmt:getColumnValue_boolean(5),
                    Title = Stmt:getColumnValue_string(6),
                    Recurrence = Stmt:getColumnValue_string(7),
                    MailTemplate = Stmt:getColumnValue_string(8),
                    DataQuery = Stmt:getColumnValue_string(9),
                    EMailTitle = Stmt:getColumnValue_string(10),
                    ToEmails = getToEmails(ODBCConnection, Id),
                    CCEmails = getCCEmails(ODBCConnection, Id),
                    NoEventToHandle = false,
                    notificationCache:set(Id,
                        tuple(Type, Title, Recurrence, EMailTitle, MailTemplate, DataQuery, WSID, IsEnabled, tuple(ToEmails, CCEmails),
                            NoEventToHandle, IsDeleted))
                end foreach
            catch TraceId do
                if D = exception::tryGetDescriptor(TraceId, odbc_exception::native) and
                    string(_NativeMessage) = exception::tryGetExtraInfo(D, odbc_exception::nativeErrorMessage_parameter)
                then
                    succeed
                end if,
                log::write(log::error, "Notifications not fetched")
            finally
                Stmt:free()
            end try
        catch Tr do
            exception::continue_unknown(Tr)
        finally
            ODBCConnection:disconnect()
        end try.

%=====================================================================================================
% Get ODBC Connection to DfkNotifications
%=====================================================================================================
class predicates
    getDfkODBCConnection : () -> odbcConnection.
clauses
    getDfkODBCConnection() = OdbcConnection :-
        OdbcConnection = odbcConnection::new(),
        if not(_ = OdbcConnection:driverConnect(nullHandle, connectionString, odbc_native::sql_driver_noprompt)) then
            serviceException::infrastructureError("Could not connect to Database")
        end if,
        ODBCConnection:timeFormatter := timeFormatter::new_UTC().

%=====================================================================================================
% Process Notification Jobs
%=====================================================================================================
class predicates
    processNotificationJobs : (odbcConnection, mapM{integer Id, notificationCacheDomain}).
clauses
    processNotificationJobs(ODBCConnection, Notifications) :-
        TodayDate = getToday(),
        foreach NotificationJobId in Notifications:keyList do
            LastDateProcessed = getLastDateProcessed(ODBCConnection, NotificationJobId),
            if mustBeProcessedNow(NotificationJobId, TodayDate, LastDateProcessed, NewLastDateProcessed) then
                processNotificationJob(ODBCConnection, NotificationJobId, NewLastDateProcessed, false)
            end if
        end foreach.

%=====================================================================================================
% Check if needed to be processed (based on recurrence, Current Date/Time, and LastDateProcessed from NotificationLog)
%=====================================================================================================
class predicates
    mustBeProcessedNow : (integer NotificationJobId, date NowDate, date LastDateProcessed, date NewLastTimeProcessed [out]) determ.
clauses
    mustBeProcessedNow(NotificationJobId, TodayDate, LastDateProcessed, NewLastTimeProcessed) :-
        tuple(_Type, _Title, RecurrenceJSONStr, _EmailTitle, _MailTemplate, _DataQuery, _WSID, IsEnabled, _Emails, NoEventToHandle, IsDeleted) =
            getNotificationJob(NotificationJobId),
        IsEnabled = true,
        IsDeleted = false,
        NoEventToHandle = false,
        !,
        try
            Recurrence = getRecurrence(RecurrenceJSONStr),
            Recurrence = recurrence(TimeOfDay, _RecurrencePattern, _),
            checkIfToProcessNow(TimeOfDay, TodayDate, LastDateProcessed),
            DateList = collectEventDates(NotificationJobId, Recurrence),
            checkIfMissingNotificationJobMustBeProcessed(TodayDate, LastDateProcessed, DateList, NewLastTimeProcessed)
        catch _ do
            log::writef(log::error, "Recurrence is invalid for Notification job: %d", NotificationJobId),
            fail
        end try.

class predicates
    checkIfToProcessNow : (duration TimeOfDay, date TodayDate, date LastDateProcessed) determ.
clauses
    checkIfToProcessNow(TimeOfDay, TodayDate, LastDateProcessed) :-
        checkTimeOfDay(TimeOfDay, time::now()),
        TodayDate <> LastDateProcessed.

class predicates
    checkTimeOfDay : (timeOfDay TimeOfDay, time) determ.
clauses
    checkTimeOfDay(TimeOfDay, Now) :-
        TimeOfDay:getInterval(_, H, _M, _),
        Now:getGmtDateAndTime(_, _, _, H1, _M1, _),
        H <= H1,
        !.

class predicates
    checkIfMissingNotificationJobMustBeProcessed : (date TodayDate, date LastDateProcessed, date* DateList, date NewLastTimeProcessed [out]) determ.
clauses
    checkIfMissingNotificationJobMustBeProcessed(_, _, [], _) :-
        !,
        fail.
    checkIfMissingNotificationJobMustBeProcessed(TodayDate, _, DateList, TodayDate) :-
        TodayDate in DateList,
        !.
    checkIfMissingNotificationJobMustBeProcessed(_, LastDateProcessed, DateList, LastDateToBeProcessed) :-
        DateList = [LastDateToBeProcessed | _],
        !,
        LastDateProcessed <> LastDateToBeProcessed.

%=====================================================================================================
% Process Notification Job
%=====================================================================================================
class predicates
    processNotificationJob : (odbcConnection ODBCNotificationConnection, integer NotificationJobId, date LastDateProcessed, boolean IsTest).
clauses
    processNotificationJob(DfkNotificationODBC, NotificationJobId, LastDateProcessed, IsTest) :-
        NotificationJob = getNotificationJob(NotificationJobId),
        NotificationJob = tuple(_Type, _Title, _Recurrence, _EmailTitle, _MailTemplate, DataQuery, _WSID, _, _Emails, _, _),
        DataQueryObject = jsonObject::fromString(DataQuery),
        DataQueryConfigObject = DataQueryObject:get_object("config"),
        log::write(log::debug, DataQueryConfigObject:asString()),
        DataQueryAQLObject = DataQueryObject:get_object("aqlParameters"),
        DataQueryAQLObject:set_integer("maxNumberOfRecords", 150000), % REVISIT: must be configured in UI
        DataSourceID = DataQueryAQLObject:get_integer("dataSourceID"),
        ODBCConnection = getODBCConnection(),
        try
            if o(Result) = attrQueryService::attrQuery_GetValueSetCommonEx(ODBCConnection, -1, DataQueryAQLObject, true, core::none, core::none) then
                IDList =
                    [ ID ||
                        o(Attribute) in DataQueryConfigObject:tryGet_array("attributes"),
                        ID = Attribute:tryGet_string("customID")
                    ],
                if Results = Result:tryGet_array("result") then
                    if Results = [] and IsTest = false then
                        updateLastProcessedTime(DfkNotificationODBC, NotificationJobId, LastDateProcessed)
                    else
                        foreach a(ResultRecordValueList) in Results do
                            ValueStrList =
                                [ ValueStr ||
                                    Value in ResultRecordValueList,
                                    if Value = s(Str) then
                                        ValueStr = Str
                                    elseif Value = r(_Num) then
                                        ValueStr = json::asString(Value)
                                    else
                                        ValueStr = ""
                                    end if
                                ],
                            log::write(log::debug, IDList),
                            log::write(log::debug, ValueStrList),
                            MacroKeyValueList = [tuple("DataSourceID", toString(DataSourceID)) | list::zip(IDList, ValueStrList)],
                            tuple(PersonID, AbsensePeriodStart, ManagerId, ManagerEmail, HRUnit, HREmail) =
                                getLogParameters(DfkNotificationODBC, MacroKeyValueList),
                            % Do not check and do not log on Test Sending
                            if IsTest = true then
                                _ = createAndSendEmail(NotificationJob, MacroKeyValueList, ManagerEmail, HREmail)
                            else
                                if isEmailNeedsToBeSent(DfkNotificationODBC, PersonID, NotificationJobId, AbsensePeriodStart) then
                                    tuple(ToEmails, CCEmails) = createAndSendEmail(NotificationJob, MacroKeyValueList, ManagerEmail, HREmail),
                                    updateNotificationListLog(DfkNotificationODBC, NotificationJobId, ToEmails, CCEmails),
                                    updateNotificationPersonLog(DfkNotificationODBC, PersonID, NotificationJobId, AbsensePeriodStart, ManagerId,
                                        ManagerEmail, HRUnit, HREmail)
                                end if,
                                updateLastProcessedTime(DfkNotificationODBC, NotificationJobId, LastDateProcessed)
                            end if
                        end foreach
                    end if
                end if
            end if
        finally
            ODBCConnection:disconnect()
        end try.

%=====================================================================================================
% Collect dates, when Notification Job is to be processed
%=====================================================================================================
class predicates
    collectEventDates : (integer NotificationJobId, recurrence Recurrence) -> date* DateList.
clauses
    % NoRecurrence
    collectEventDates(_NotificationJobId, recurrence(_, noRecurrence, RecurrenceRange)) = [Date] :-
        !,
        Time =
            if RecurrenceRange = numbered(_, StartDate) then
                StartDate
            elseif RecurrenceRange = endDate(StartDate, _) then
                StartDate
            elseif RecurrenceRange = noEnd(StartDate) then
                StartDate
            else
                serviceException::userError("noRecurrence has no start date")
            end if,
        Time:getDate(Y, M, D),
        Date = tuple(Y, M, D).

    % Daily
    collectEventDates(_NotificationJobId, recurrence(_, daily(Interval), numbered(NumberOfOccurences, StartDate))) = getDayList(DateList) :-
        !,
        getDate(StartDate, time::newZero(), daily(Interval), numbered(NumberOfOccurences, StartDate), 0, [], DateList).
    collectEventDates(_NotificationJobId, recurrence(_, daily(Interval), endDate(StartDate, EndDate))) = getDayList(DateList) :-
        !,
        getDate(StartDate, EndDate, daily(Interval), endDate(StartDate, EndDate), 0, [], DateList).
    collectEventDates(_NotificationJobId, recurrence(_, daily(_Interval), noEnd(_StartDate))) = [getToday()].

    % Weekly
    collectEventDates(_NotificationJobId, recurrence(_, weekly(Interval, DaysOfWeek), numbered(NumberOfOccurences, StartDate))) = getDayList(DateList) :-
        !,
        getDate(StartDate, time::newZero(), weekly(Interval, DaysOfWeek), numbered(NumberOfOccurences, StartDate), 0, [], DateList).
    collectEventDates(_NotificationJobId, recurrence(_, weekly(Interval, DaysOfWeek), endDate(StartDate, EndDate))) = getDayList(DateList) :-
        !,
        getDate(StartDate, EndDate, weekly(Interval, DaysOfWeek), endDate(StartDate, EndDate), 0, [], DateList).
    collectEventDates(_NotificationJobId, recurrence(_, weekly(Interval, DaysOfWeek), noEnd(StartDate))) = getDayList(DateList) :-
        !,
        getDate(StartDate, getEndDate(), weekly(Interval, DaysOfWeek), endDate(StartDate, StartDate), 0, [], DateList).

    % Absolute monthly
    collectEventDates(_NotificationJobId, recurrence(_, absoluteMonthly(Interval, DayOfMonth), numbered(NumberOfOccurences, StartDate))) =
            getDayList(DateList) :-
        !,
        getDate(StartDate, time::newZero(), absoluteMonthly(Interval, DayOfMonth), numbered(NumberOfOccurences, StartDate), 0, [], DateList).
    collectEventDates(_NotificationJobId, recurrence(_, absoluteMonthly(Interval, DayOfMonth), endDate(StartDate, EndDate))) = getDayList(DateList) :-
        !,
        getDate(StartDate, EndDate, absoluteMonthly(Interval, DayOfMonth), endDate(StartDate, EndDate), 0, [], DateList).
    collectEventDates(_NotificationJobId, recurrence(_, absoluteMonthly(Interval, DayOfMonth), noEnd(StartDate))) = getDayList(DateList) :-
        !,
        getDate(StartDate, getEndDate(), absoluteMonthly(Interval, DayOfMonth), endDate(StartDate, StartDate), 0, [], DateList).

    % Relative monthly
    collectEventDates(_NotificationJobId, recurrence(_, relativeMonthly(Interval, DaysOfWeek, WeekNumber), numbered(NumberOfOccurences, StartDate))) =
            getDayList(DateList) :-
        !,
        getDate(StartDate, time::newZero(), relativeMonthly(Interval, DaysOfWeek, WeekNumber), numbered(NumberOfOccurences, StartDate), 0, [],
            DateList).
    collectEventDates(_NotificationJobId, recurrence(_, relativeMonthly(Interval, DaysOfWeek, WeekNumber), endDate(StartDate, EndDate))) =
            getDayList(DateList) :-
        !,
        getDate(StartDate, EndDate, relativeMonthly(Interval, DaysOfWeek, WeekNumber), endDate(StartDate, EndDate), 0, [], DateList).
    collectEventDates(_NotificationJobId, recurrence(_, relativeMonthly(Interval, DaysOfWeek, WeekNumber), noEnd(StartDate))) = getDayList(DateList) :-
        !,
        getDate(StartDate, getEndDate(), relativeMonthly(Interval, DaysOfWeek, WeekNumber), endDate(StartDate, StartDate), 0, [], DateList).

    % Absolute yearly
    collectEventDates(_NotificationJobId, recurrence(_, absoluteYearly(Interval, Month, DayOfMonth), numbered(NumberOfOccurences, StartDate))) =
            getDayList(DateList) :-
        !,
        getDate(StartDate, time::newZero(), absoluteYearly(Interval, Month, DayOfMonth), numbered(NumberOfOccurences, StartDate), 0, [], DateList).
    collectEventDates(_NotificationJobId, recurrence(_, absoluteYearly(Interval, Month, DayOfMonth), endDate(StartDate, EndDate))) =
            getDayList(DateList) :-
        !,
        getDate(StartDate, EndDate, absoluteYearly(Interval, Month, DayOfMonth), endDate(StartDate, EndDate), 0, [], DateList).
    collectEventDates(_NotificationJobId, recurrence(_, absoluteYearly(Interval, Month, DayOfMonth), noEnd(StartDate))) = getDayList(DateList) :-
        !,
        getDate(StartDate, getEndDate(), absoluteYearly(Interval, Month, DayOfMonth), endDate(StartDate, StartDate), 0, [], DateList).

    % Relative yearly
    collectEventDates(_NotificationJobId,
            recurrence(_, relativeYearly(Interval, DaysOfWeek, WeekNumber, Month), numbered(NumberOfOccurences, StartDate))) = getDayList(DateList) :-
        !,
        getDate(StartDate, time::newZero(), relativeYearly(Interval, DaysOfWeek, WeekNumber, Month), numbered(NumberOfOccurences, StartDate), 0, [],
            DateList).
    collectEventDates(_NotificationJobId, recurrence(_, relativeYearly(Interval, DaysOfWeek, WeekNumber, Month), endDate(StartDate, EndDate))) =
            getDayList(DateList) :-
        !,
        getDate(StartDate, EndDate, relativeYearly(Interval, DaysOfWeek, WeekNumber, Month), endDate(StartDate, EndDate), 0, [], DateList).
    collectEventDates(_NotificationJobId, recurrence(_, relativeYearly(Interval, DaysOfWeek, WeekNumber, Month), noEnd(StartDate))) =
            getDayList(DateList) :-
        !,
        getDate(StartDate, getEndDate(), relativeYearly(Interval, DaysOfWeek, WeekNumber, Month), endDate(StartDate, StartDate), 0, [], DateList).

class predicates
    getDate : (time Start, time End, recurrencePattern RecurrencePattern, recurrenceRange Range, integer Idx, time* DateList, time* DateListOut [out]).
clauses
    % Daily
    getDate(_Start, _, daily(_Interval), numbered(X, _), X, DateList, DateList) :-
        !.
    getDate(Start, End, daily(Interval), numbered(NO, SD), Y, DateList, DL) :-
        !,
        S = time::new(Start),
        Start:addCalendarDuration(calendarDuration::new(0, 0, Interval, 0, 0, 0)),
        getDate(Start, End, daily(Interval), numbered(NO, SD), Y + 1, [S | DateList], DL).
    getDate(Start, End, daily(Interval), endDate(SD, ED), Y, DateList, DL) :-
        !,
        S = time::new(Start),
        Start:addCalendarDuration(calendarDuration::new(0, 0, Interval, 0, 0, 0)),
        if Start:beforeOrSameTime(End) then
            getDate(Start, End, daily(Interval), endDate(SD, ED), Y, [S | DateList], DL)
        else
            DL = [S | DateList]
        end if.

    % Weekly
    getDate(_Start, _, weekly(_Interval, _DaysOfWeek), numbered(X, _), Y, DateList, DateListOut) :-
        Y >= X,
        !,
        list::split(Y - X, DateList, _, DateListOut).
    getDate(Start, End, weekly(Interval, DaysOfWeek), numbered(NO, SD), Occurences, DateList, DL) :-
        !,
        S = time::new(Start),
        L = varM{time*}::new([]),
        foreach _Idx = std::fromTo(1, 7) do
            S:getDate(Y, M, D),
            DayOfWeek = time::getDayOfWeek(Y, M, D),
            if DayOfWeek in DaysOfWeek then
                L:value := [time::new(Y, M, D) | L:value]
            end if,
            S:addCalendarDuration(calendarDuration::new(0, 0, 1, 0, 0, 0))
        end foreach,
        Start:addCalendarDuration(calendarDuration::new(0, 0, Interval * 7, 0, 0, 0)),
        getDate(Start, End, weekly(Interval, DaysOfWeek), numbered(NO, SD), Occurences + list::length(L:value), list::append(L:value, DateList), DL).
    getDate(Start, End, weekly(Interval, DaysOfWeek), endDate(SD, ED), Occurences, DateList, DL) :-
        !,
        S = time::new(Start),
        L = varM{time*}::new([]),
        foreach _Idx = std::fromTo(1, 7) do
            S:getDate(Y, M, D),
            DayOfWeek = time::getDayOfWeek(Y, M, D),
            if DayOfWeek in DaysOfWeek and S:beforeOrSameTime(End) then
                L:value := [time::new(Y, M, D) | L:value]
            end if,
            S:addCalendarDuration(calendarDuration::new(0, 0, 1, 0, 0, 0))
        end foreach,
        Start:addCalendarDuration(calendarDuration::new(0, 0, Interval * 7, 0, 0, 0)),
        NewDateList = list::append(L:value, DateList),
        if Start:beforeOrSameTime(End) then
            getDate(Start, End, weekly(Interval, DaysOfWeek), endDate(SD, ED), Occurences, NewDateList, DL)
        else
            DL = NewDateList
        end if.

    % Absolute Monthly
    getDate(_Start, _, absoluteMonthly(_Interval, _DayOfMonth), numbered(X, _), X, DateList, DateList) :-
        !.
    getDate(Start, End, absoluteMonthly(Interval, DayOfMonth), numbered(NO, SD), Occurences, DateList, DL) :-
        !,
        S = time::new(Start),
        S:getDate(Y, M, D),
        MNorm = if DayOfMonth >= D then M else M + 1 end if,
        S:setDate(Y, MNorm, math::min(time::getDaysInMonth(Y, MNorm), DayOfMonth)),
        NewDateList = [S | DateList],
        OccurencesNew = Occurences + 1,
        Start:addCalendarDuration(calendarDuration::new(0, Interval, 0, 0, 0, 0)),
        getDate(Start, End, absoluteMonthly(Interval, DayOfMonth), numbered(NO, SD), OccurencesNew, NewDateList, DL).
    getDate(Start, End, absoluteMonthly(Interval, DayOfMonth), endDate(SD, ED), Occurences, DateList, DL) :-
        !,
        S = time::new(Start),
        S:getDate(Y, M, D),
        MNorm = if DayOfMonth >= D then M else M + 1 end if,
        S:setDate(Y, MNorm, math::min(time::getDaysInMonth(Y, MNorm), DayOfMonth)),
        NewDateList = if S:beforeOrSameTime(End) then [S | DateList] else DateList end if,
        Start:addCalendarDuration(calendarDuration::new(0, Interval, 0, 0, 0, 0)),
        if Start:beforeOrSameTime(End) then
            getDate(Start, End, absoluteMonthly(Interval, DayOfMonth), endDate(SD, ED), Occurences, NewDateList, DL)
        else
            DL = NewDateList
        end if.

    % Relative Monthly
    getDate(_Start, _, relativeMonthly(_Interval, _DaysOfWeek, _WeekNumber), numbered(X, _), Y, DateList, DateListOut) :-
        Y >= X,
        !,
        list::split(Y - X, DateList, _, DateListOut).
    getDate(Start, End, relativeMonthly(Interval, DaysOfWeek, WeekNumber), numbered(NO, SD), Occurences, DateList, DL) :-
        !,
        S = time::new(Start),
        S:getDate(Year, Month, _Day),
        SS = time::new(SD),
        L = varM{time*}::new([]),
        tuple(BeginDay, EndDay) = getBeginEndDaysForWeekNumber(Year, Month, WeekNumber),
        EventOccured = varM_boolean::new(false),
        foreach Idx = std::fromTo(BeginDay, EndDay) and EventOccured:value = false do
            S:getDate(Y, M, _D),
            DayOfWeek = time::getDayOfWeek(Y, M, Idx),
            Temp = time::newZero(),
            Temp:setDate(Y, M, Idx),
            if DayOfWeek in DaysOfWeek and SS:beforeOrSameTime(Temp) then
                L:value := [time::new(Y, M, Idx) | L:value],
                EventOccured:value := true
            end if
        end foreach,
        Start:addCalendarDuration(calendarDuration::new(0, Interval, 0, 0, 0, 0)),
        getDate(Start, End, relativeMonthly(Interval, DaysOfWeek, WeekNumber), numbered(NO, SD), Occurences + list::length(L:value),
            list::append(L:value, DateList), DL).
    getDate(Start, End, relativeMonthly(Interval, DaysOfWeek, WeekNumber), endDate(SD, ED), Occurences, DateList, DL) :-
        !,
        S = time::new(Start),
        S:getDate(Year, Month, _Day),
        SS = time::new(SD),
        L = varM{time*}::new([]),
        tuple(BeginDay, EndDay) = getBeginEndDaysForWeekNumber(Year, Month, WeekNumber),
        EventOccured = varM_boolean::new(false),
        foreach Idx = std::fromTo(BeginDay, EndDay) and EventOccured:value = false do
            S:getDate(Y, M, _D),
            DayOfWeek = time::getDayOfWeek(Y, M, Idx),
            Temp = time::newZero(),
            Temp:setDate(Y, M, Idx),
            if DayOfWeek in DaysOfWeek and SS:beforeOrSameTime(Temp) and Temp:beforeOrSameTime(End) then
                L:value := [time::new(Y, M, Idx) | L:value],
                EventOccured:value := true
            end if,
            S:addCalendarDuration(calendarDuration::new(0, 0, 1, 0, 0, 0))
        end foreach,
        Start:addCalendarDuration(calendarDuration::new(0, Interval, 0, 0, 0, 0)),
        NewDateList = list::append(L:value, DateList),
        if Start:beforeOrSameTime(End) then
            getDate(Start, End, relativeMonthly(Interval, DaysOfWeek, WeekNumber), endDate(SD, ED), Occurences, NewDateList, DL)
        else
            DL = NewDateList
        end if.

    % Absolute yearly
    getDate(_Start, _, absoluteYearly(_Interval, _Month, _DayOfMonth), numbered(X, _), X, DateList, DateList) :-
        !.
    getDate(Start, End, absoluteYearly(Interval, Month, DayOfMonth), numbered(NO, SD), Occurences, DateList, DL) :-
        !,
        S = time::new(Start),
        S:getDate(Y, M, D),
        YNorm = if Month >= M and DayOfMonth >= D then Y else Y + 1 end if,
        S:setDate(YNorm, Month, math::min(time::getDaysInMonth(YNorm, Month), DayOfMonth)),
        NewDateList = [S | DateList],
        OccurencesNew = Occurences + 1,
        Start:addCalendarDuration(calendarDuration::new(Interval, 0, 0, 0, 0, 0)),
        getDate(Start, End, absoluteYearly(Interval, Month, DayOfMonth), numbered(NO, SD), OccurencesNew, NewDateList, DL).
    getDate(Start, End, absoluteYearly(Interval, Month, DayOfMonth), endDate(SD, ED), Occurences, DateList, DL) :-
        !,
        S = time::new(Start),
        S:getDate(Y, M, D),
        YNorm = if Month >= M and DayOfMonth >= D then Y else Y + 1 end if,
        S:setDate(YNorm, Month, math::min(time::getDaysInMonth(YNorm, Month), DayOfMonth)),
        NewDateList = if S:beforeOrSameTime(End) then [S | DateList] else DateList end if,
        Start:addCalendarDuration(calendarDuration::new(Interval, 0, 0, 0, 0, 0)),
        if Start:beforeOrSameTime(End) then
            getDate(Start, End, absoluteYearly(Interval, Month, DayOfMonth), endDate(SD, ED), Occurences, NewDateList, DL)
        else
            DL = NewDateList
        end if.

    % Relative Yearly
    getDate(_Start, _, relativeYearly(_Interval, _DaysOfWeek, _WeekNumber, _Month), numbered(X, _), Y, DateList, DateListOut) :-
        Y >= X,
        !,
        list::split(Y - X, DateList, _, DateListOut).
    getDate(Start, End, relativeYearly(Interval, DaysOfWeek, WeekNumber, MonthNum), numbered(NO, SD), Occurences, DateList, DL) :-
        !,
        S = time::new(Start),
        S:getDate(Year, _Month, _Day),
        SS = time::new(SD),
        L = varM{time*}::new([]),
        tuple(BeginDay, EndDay) = getBeginEndDaysForWeekNumber(Year, MonthNum, WeekNumber),
        EventOccured = varM_boolean::new(false),
        foreach Idx = std::fromTo(BeginDay, EndDay) and EventOccured:value = false do
            DayOfWeek = time::getDayOfWeek(Year, MonthNum, Idx),
            Temp = time::newZero(),
            Temp:setDate(Year, MonthNum, Idx),
            if DayOfWeek in DaysOfWeek and SS:beforeOrSameTime(Temp) then
                L:value := [time::new(Year, MonthNum, Idx) | L:value],
                EventOccured:value := true
            end if
        end foreach,
        Start:addCalendarDuration(calendarDuration::new(Interval, 0, 0, 0, 0, 0)),
        getDate(Start, End, relativeYearly(Interval, DaysOfWeek, WeekNumber, MonthNum), numbered(NO, SD), Occurences + list::length(L:value),
            list::append(L:value, DateList), DL).
    getDate(Start, End, relativeYearly(Interval, DaysOfWeek, WeekNumber, MonthNum), endDate(SD, ED), Occurences, DateList, DL) :-
        !,
        S = time::new(Start),
        S:getDate(Year, _Month, _Day),
        SS = time::new(SD),
        L = varM{time*}::new([]),
        tuple(BeginDay, EndDay) = getBeginEndDaysForWeekNumber(Year, MonthNum, WeekNumber),
        EventOccured = varM_boolean::new(false),
        foreach Idx = std::fromTo(BeginDay, EndDay) and EventOccured:value = false do
            DayOfWeek = time::getDayOfWeek(Year, MonthNum, Idx),
            Temp = time::newZero(),
            Temp:setDate(Year, MonthNum, Idx),
            if DayOfWeek in DaysOfWeek and SS:beforeOrSameTime(Temp) and Temp:beforeOrSameTime(End) then
                L:value := [time::new(Year, MonthNum, Idx) | L:value],
                EventOccured:value := true
            end if
        end foreach,
        Start:addCalendarDuration(calendarDuration::new(Interval, 0, 0, 0, 0, 0)),
        NewDateList = list::append(L:value, DateList),
        if Start:beforeOrSameTime(End) then
            getDate(Start, End, relativeYearly(Interval, DaysOfWeek, WeekNumber, MonthNum), endDate(SD, ED), Occurences, NewDateList, DL)
        else
            DL = NewDateList
        end if.

    getDate(_, _, _, _, _, _, []).

class predicates
    getDateFromStr : (string DateStr) -> time Date.
clauses
    getDateFromStr(DateStr) = Date :-
        iso8601::getFromISO8601Date(DateStr, Y1, M1, D1),
        Date = time::newDate(Y1, M1, D1).

class predicates
    getEndDate : () -> time EndDate.
clauses
    getEndDate() = EndDate :-
        Now = time::now(),
        Now:getDate(Y2, M2, D2),
        % make End 2 days from now
        EndDate = time::newDate(Y2, M2, D2 + 2).

%=====================================================================================================
% Get Recurrence
%=====================================================================================================
class predicates
    getRecurrence : (string JsonStr) -> recurrence Recurrence.
clauses
    getRecurrence(RecurrenceJsonStr) = Recurrence :-
        RecurrenceObjFromStr = jsonObject::fromString(RecurrenceJsonStr),
        if RecurrenceTimeofDayStr = RecurrenceObjFromStr:tryGet_string("timeOfDay") and
            RecurrencePatternObj = RecurrenceObjFromStr:tryGet_object("pattern") and
            RecurrenceRangeObj = RecurrenceObjFromStr:tryGet_object("range") and iso8601::tryGetFromISO8601Time(RecurrenceTimeofDayStr, H, M, _)
        then
            RecurrencePattern = getRecurrencePattern(RecurrencePatternObj),
            RecurrenceRange = getRecurrenceRange(RecurrenceRangeObj),
            RecurrenceTimeofDay = duration::new(0, H, M, 0.0),
            Recurrence = recurrence(RecurrenceTimeofDay, RecurrencePattern, RecurrenceRange)
        else
            serviceException::userError("Recurrence object is not defined correctly")
        end if.

class predicates
    getRecurrencePattern : (jsonObject RecurrencePatternObj) -> recurrencePattern RecurrencePattern.
clauses
    getRecurrencePattern(RecurrencePatternObj) = RecurrencePattern :-
        Type = RecurrencePatternObj:get_string("type"),
        RecurrencePattern = getRecurrencePatternByType(RecurrencePatternObj, Type).

class predicates
    getRecurrencePatternByType : (jsonObject RecurrencePatternObj, string Type) -> recurrencePattern RecurrencePattern.
clauses
    getRecurrencePatternByType(_RecurrencePatternObj, "noRecurrence") = noRecurrence :-
        !.
    getRecurrencePatternByType(RecurrencePatternObj, "daily") = RecurrencePattern :-
        !,
        if Interval = RecurrencePatternObj:tryGet_integer("interval") then
            RecurrencePattern = daily(Interval)
        else
            serviceException::userError("Recurrence pattern 'daily' is invalid")
        end if.
    getRecurrencePatternByType(RecurrencePatternObj, "weekly") = RecurrencePattern :-
        !,
        if Interval = RecurrencePatternObj:tryGet_integer("interval") and DaysOfWeek = RecurrencePatternObj:tryGet_array("daysOfWeek") then
            WeekdayList =
                [ WeekDay ||
                    s(Day) in DaysOfWeek,
                    WeekDay = convertStrToWeekDay(Day)
                ],
            RecurrencePattern = weekly(Interval, WeekdayList)
        else
            serviceException::userError("Recurrence pattern 'weekly' is invalid")
        end if.
    getRecurrencePatternByType(RecurrencePatternObj, "absoluteMonthly") = RecurrencePattern :-
        !,
        if Interval = RecurrencePatternObj:tryGet_integer("interval") and DayOfMonth = RecurrencePatternObj:tryGet_integer("dayOfMonth") then
            RecurrencePattern = absoluteMonthly(Interval, DayOfMonth)
        else
            serviceException::userError("Recurrence pattern 'absoluteMonthly' is invalid")
        end if.
    getRecurrencePatternByType(RecurrencePatternObj, "relativeMonthly") = RecurrencePattern :-
        !,
        Interval = RecurrencePatternObj:get_integer_default("interval", 1),
        IndexStr = RecurrencePatternObj:get_string_default("index", "first"),
        WeekNumber = convertStrToWeekNumber(IndexStr),
        if DaysOfWeek = RecurrencePatternObj:tryGet_array("daysOfWeek") and DaysOfWeek <> [] then
            WeekdayList =
                [ WeekDay ||
                    s(Day) in DaysOfWeek,
                    WeekDay = convertStrToWeekDay(Day)
                ],
            RecurrencePattern = relativeMonthly(Interval, WeekdayList, WeekNumber)
        else
            serviceException::userError("'Days of week' is empty in 'relativeMonthly'")
        end if.
    getRecurrencePatternByType(RecurrencePatternObj, "absoluteYearly") = RecurrencePattern :-
        !,
        if Interval = RecurrencePatternObj:tryGet_integer("interval") and DayOfMonth = RecurrencePatternObj:tryGet_integer("dayOfMonth") and
            Month = RecurrencePatternObj:tryGet_integer("month")
        then
            RecurrencePattern = absoluteYearly(Interval, Month, DayOfMonth)
        else
            serviceException::userError("Recurrence pattern 'absoluteYearly' is invalid")
        end if.
    getRecurrencePatternByType(RecurrencePatternObj, "relativeYearly") = RecurrencePattern :-
        !,
        Interval = RecurrencePatternObj:get_integer_default("interval", 1),
        Month = RecurrencePatternObj:get_integer_default("month", 1),
        IndexStr = RecurrencePatternObj:get_string_default("index", "first"),
        WeekNumber = convertStrToWeekNumber(IndexStr),
        if DaysOfWeek = RecurrencePatternObj:tryGet_array("daysOfWeek") and DaysOfWeek <> [] then
            WeekdayList =
                [ WeekDay ||
                    s(Day) in DaysOfWeek,
                    WeekDay = convertStrToWeekDay(Day)
                ],
            RecurrencePattern = relativeYearly(Interval, WeekdayList, WeekNumber, Month)
        else
            serviceException::userError("'Days of week' is empty in 'relativeYearly'")
        end if.

    getRecurrencePatternByType(_RecurrencePatternObj, _) = _RecurrencePattern :-
        serviceException::userError("Recurrence pattern type is invalid").

class predicates
    getRecurrenceRange : (jsonObject RecurrenceRangeObj) -> recurrenceRange RecurrenceRange.
clauses
    getRecurrenceRange(RecurrenceRangeObj) = RecurrenceRange :-
        Type = RecurrenceRangeObj:get_string("type"),
        RecurrenceRange = getRecurrenceRangeByType(RecurrenceRangeObj, Type).

class predicates
    getRecurrenceRangeByType : (jsonObject RecurrenceRangeObj, string Type) -> recurrenceRange RecurrenceRange.
clauses
    getRecurrenceRangeByType(RecurrenceRangeObj, "numbered") = RecurrenceRange :-
        !,
        if NumberOfOccurences = RecurrenceRangeObj:tryGet_integer("numberOfOccurrences") and StartDate = RecurrenceRangeObj:tryGet_string("startDate")
        then
            RecurrenceRange = numbered(NumberOfOccurences, time::new(getDateFromStr(StartDate)))
        else
            serviceException::userError("Recurrence range 'numbered' is invalid")
        end if.
    getRecurrenceRangeByType(RecurrenceRangeObj, "endDate") = RecurrenceRange :-
        !,
        if StartDate = RecurrenceRangeObj:tryGet_string("startDate") and EndDate = RecurrenceRangeObj:tryGet_string("endDate") then
            RecurrenceRange = endDate(time::new(getDateFromStr(StartDate)), time::new(getDateFromStr(EndDate)))
        else
            serviceException::userError("Recurrence range 'endDate' is invalid")
        end if.
    getRecurrenceRangeByType(RecurrenceRangeObj, "noEnd") = RecurrenceRange :-
        !,
        if StartDate = RecurrenceRangeObj:tryGet_string("startDate") then
            RecurrenceRange = noEnd(time::new(getDateFromStr(StartDate)))
        else
            serviceException::userError("Recurrence range 'noEnd' is invalid")
        end if.
    getRecurrenceRangeByType(_RecurrenceRangeObj, _) = _RecurrenceRange :-
        serviceException::userError("Recurrence range type is invalid").

%=====================================================================================================
% Try to get Notification Job
%=====================================================================================================
class predicates
    getNotificationJob : (integer NotificationJobId) -> notificationCacheDomain NotificatinJob.
clauses
    getNotificationJob(NotificationJobId) = NotificationJob :-
        cs:enter(),
        try
            if NotificationJob = notificationCache:tryGet(NotificationJobId) then
            else
                collectNotificationJobs(),
                NotificationJob = notificationCache:get(NotificationJobId)
            end if
        finally
            cs:leave()
        end try.

%=====================================================================================================
% Create and send Email
%=====================================================================================================
class predicates
    createAndSendEmail : (notificationCacheDomain, tuple{string Key, string Substitution}* Params, string ManagerEmail, string HREmail)
        -> tuple{string* ToEmails, string* CCEmails}.
clauses
    createAndSendEmail(NotificationJob, Params, ManagerEmail, HREmail) = tuple(NormToEmails, NormCCEmails) :-
        NotificationJob = tuple(_Type, Title, _Recurrence, EmailTitle, MailTemplate, _DataQuery, WSID, _, tuple(ToEmails, CCEmails), _, _),
        Signature = appSettings::getKeyValue("Mail Templates/01Signature"),
        ServiceURL = userstore:getServiceURL(),
        ParamsNew = [tuple("WSID", toString(WSID)), tuple("ServiceURL", ServiceURL), tuple("Signature", Signature) | Params],
        TemplateBody = getBodyFromHtml(MailTemplate),
        Content = mustache::instantiate(TemplateBody, ParamsNew, Title),
        Stream = outputStream_string::new(),
        Stream:write("<html>\r\n"),
        Stream:write("<head>\r\n"),
        Stream:write("<meta http-equiv=\"Content-Type\" Content=\"text/html; charset=utf-8\">\r\n"),
        Stream:write("</head>\r\n"),
        Stream:write("<body>\r\n"),
        Stream:write(Content),
        Stream:write("</body>\r\n"),
        Stream:write("</html>\r\n"),
        NormToEmails = normalizeEmails(ToEmails, ManagerEmail, HREmail),
        NormCCEmails = normalizeEmails(CCEmails, ManagerEmail, HREmail),
        EmailFrom = getKeyValue("Authentication/ReplyEmail"),
        sendMailMessage(Title, NormToEmails, NormCCEmails, EmailFrom, EmailTitle, Stream:getString()).

class predicates
    normalizeEmails : (string* Emails, string ManagerEmail, string HREmail) -> string* NormEmails.
clauses
    normalizeEmails(Emails, ManagerEmail, HREmail) = list::removeDuplicates(NormEmails) :-
        NormEmails =
            [ E ||
                Email in Emails,
                if _ = string::search(Email, "HR", string::caseInsensitive) then
                    HREmail <> "",
                    E = HREmail
                elseif _ = string::search(Email, "Manager", string::caseInsensitive) then
                    ManagerEmail <> "",
                    E = ManagerEmail
                else
                    E = Email
                end if
            ].

class predicates
    tryGetManagerOrHREmailForPersonID : (odbcConnection ODBCConnection, string Email, integer PersonID) -> tuple{integer ManagerOrHRId, string Email}
        determ.
clauses
    tryGetManagerOrHREmailForPersonID(ODBCConnection, Email, PersonID) = tuple(ManagerOrHRId, ResultEmail) :-
        if _ = string::search(Email, "HR", string::caseInsensitive) then
            SQL =
                @"SELECT HR.Email, HR.Id FROM HRUnit as HR LEFT JOIN GovernanceHierarchy on GovernanceHierarchy.HRUnit=HR.Id WHERE GovernanceHierarchy.PersonID = ?"
        elseif _ = string::search(Email, "Manager", string::caseInsensitive) then
            SQL = @"SELECT Email, PersonID FROM GovernanceHierarchy WHERE PersonID = (SELECT Parent from GovernanceHierarchy WHERE PersonID=?)"
        else
            fail
        end if,
        Stmt = ODBCConnection:execDirect(SQL, [integer(PersonID)]),
        try
            if oracle = getServerType(ODBCConnection) then
                Stmt:bindCol_string(1, 2048)
            end if,
            if Stmt:fetch_nd() then
                ResultEmail = Stmt:getColumnValue_string(1),
                ManagerOrHRId = Stmt:getColumnValue_integer(2)
            else
                fail
            end if
        finally
            Stmt:free()
        end try.

class predicates
    sendMailMessage : (string TItle, string* MailTo, string* MailCc, string From, string Subject, string Content).
clauses
    sendMailMessage(Title, MailToList, MailCcList, From, Subject, Content) :-
        /* OE -- do not send actual mails during development*/
        MailRelay = appSettings::getKeyValue("Authentication/MailServer"),
        SendMessage = sendMail_smtp::new(MailRelay, "127.0.0.1"),
        MailHeader =
            string::concatWithDelimiter(list::appendList([["text/html; charset=\"utf-8\"", "X-Auto-Response-Suppress: OOF, AutoReply, NDR"], []]),
                "\r\n"),
        SendMessage:contentType := MailHeader,
        try
            if true = isDebugBuild then
                ActMailTo =
                    [ M ||
                        M in MailToList,
                        (string::hasSuffix(M, "@pdc.dk") or string::hasSuffix(M, "@pdc.com"))
                    ],
                ActCC =
                    [ CC ||
                        CC in MailCCList,
                        (string::hasSuffix(CC, "@pdc.dk") or string::hasSuffix(CC, "@pdc.com"))
                    ]
            else
                ActMailTo = MailToList,
                ActCC = MailCCList
            end if,
            if list::length(ActMailTo) > 0 then
                SendMessage:send(ActMailTo, ActCC, From, Subject, Content, "")
            else
                log::writef(log::error, "Empty email list in notification job '%s'", Title)
            end if
        catch _ do
            serviceException::userError("Cannot send email.")
        end try.

class predicates
    getBodyFromHtml : (string) -> string.
clauses
    getBodyFromHtml(Contents) = BODY :-
        Pos = string::search(Contents, "<body", string::caseInsensitive),
        string::front(Contents, Pos + 5, _, Rest),
        BODY_TAG_LEN = string::search(Rest, ">", string::caseSensitive),
        string::front(Rest, BODY_TAG_LEN + 1, _, BodyStart),
        LEN = string::search(BodyStart, "</body>", string::caseInsensitive),
        !,
        string::front(BodyStart, LEN, BODY, _Rest).
    getBodyFromHtml(Contents) = Contents.

%=====================================================================================================
% Get Parameters
%=====================================================================================================
class predicates
    getLogParameters : (odbcConnection ODBCConnection, tuple{string Key, string Substitution}* MacroKeyValueList)
        -> tuple{integer PersonID, gmtTimeValue AbsensePeriodStart, integer ManagerId, string ManagerEmail, integer HRUnit, string HREmail}.
clauses
    getLogParameters(ODBCConnection, MacroKeyValueList) = tuple(PersonID, AbsensePeriodStart, ManagerId, ManagerEmail, HRUnit, HREmail) :-
        PersonID = if tuple("PersonID", EmployeeID) in MacroKeyValueList and Int = tryToTerm(integer, EmployeeID) then Int else dummyPerson end if,
        AbsensePeriodStart =
            if tuple("AbsensePeriodStart", StartPeriod) in MacroKeyValueList and not(string::isWhitespace(StartPeriod)) and
                Time = iso8601::tryGetFromISO8601DateTime(StartPeriod)
            then
                Time
            else
                time::getCurrentGmtTimeValue()
            end if,
        if PersonID <> dummyPerson then
            if tuple(ManagerId, ManagerEmail) = tryGetManagerOrHREmailForPersonID(ODBCConnection, "<Manager>", PersonID) and
                tuple(HRUnit, HREmail) = tryGetManagerOrHREmailForPersonID(ODBCConnection, "<HR>", PersonID)
            then
                succeed
            else
                ManagerId = -1,
                ManagerEmail = "",
                HRUnit = -1,
                HREmail = ""
            end if
        else
            % for "list" queries
            ManagerId = -1,
            ManagerEmail = "",
            HRUnit = -1,
            HREmail = ""
        end if.

%=====================================================================================================
% Check if Email needs to be sent about Person absense
%=====================================================================================================
constants
    sql_IsRecordExist = "SELECT count(*) FROM NotificationPersonLog WHERE PersonId=? AND NotificationJobId=? AND AbsensePeriodStart=?".

class predicates
    isEmailNeedsToBeSent : (odbcConnection ODBCConnection, integer PersonID, integer NotificationJobId, gmtTimeValue AbsensePeriodStart) determ.
clauses
    isEmailNeedsToBeSent(ODBCConnection, PersonID, NotificationJobId, AbsensePeriodStart) :-
        if PersonID = dummyPerson then
        else
            Stmt = ODBCConnection:execDirect(sql_IsRecordExist, [integer(PersonID), integer(NotificationJobId), gmtTimeValue(AbsensePeriodStart)]),
            try
                Stmt:fetch(),
                Count = Stmt:getColumnValue_integer(1),
                Count = 0
            finally
                Stmt:free()
            end try
        end if.

%=====================================================================================================
% Update Last Processed time
%=====================================================================================================
constants
    sql_InsertOrUpdateLog = @"if EXISTS (SELECT NotificationJobId FROM NotificationJobLastProcessedTime WHERE NotificationJobId = ?)
        UPDATE NotificationJobLastProcessedTime SET TimeStamp=? WHERE NotificationJobId = ?
    else
        INSERT INTO NotificationJobLastProcessedTime(NotificationJobId, TimeStamp) VALUES (?, ?)".

class predicates
    updateLastProcessedTime : (odbcConnection ODBCConnection, integer NotificationJobId, date LastDateProcessed).
clauses
    updateLastProcessedTime(ODBCConnection, NotificationJobId, LastDateProcessed) :-
        LastDateProcessed = tuple(Y, M, D),
        LastDateProcessedStr = string::format("%d-%d-%d", Y, M, D),
        ODBCConnection:timeFormatter := timeFormatter::new_UTC(),
        try
            ODBCConnection:execCommand(sql_InsertOrUpdateLog,
                [
                    integer(NotificationJobId),
                    string(LastDateProcessedStr),
                    integer(NotificationJobId),
                    integer(NotificationJobId),
                    string(LastDateProcessedStr)
                ])
        catch _ do
            serviceException::userError("Cannot update last processed time.")
        end try.

%=====================================================================================================
% Update NotificationLog
%=====================================================================================================
constants
    sql_InsertToLog = "INSERT INTO NotificationListLog (NotificationJobId, TimeStamp) VALUES (?,?)".
    sqlInsertEmails = "INSERT INTO NotificationListEmailLog (ListLogId, Email, ToCC) VALUES (?,?,?)".

class predicates
    updateNotificationListLog : (odbcConnection ODBCConnection, integer NotificationJobId, string* ToEmails, string* CCEmails).
clauses
    updateNotificationListLog(ODBCConnection, NotificationJobId, ToEmails, CCEmails) :-
        Now = time::getCurrentGmtTimeValue(),
        ODBCConnection:timeFormatter := timeFormatter::new_UTC(),
        try
            ODBCConnection:execCommand(sql_InsertToLog, [integer(NotificationJobId), gmtTimeValue(Now)]),
            Id = dbUtils::getIdentityValue(ODBCConnection, "NotificationListLog"),
            foreach ToEmail in ToEmails do
                ODBCConnection:execCommand(sqlInsertEmails, [integer(Id), string(ToEmail), string("To")])
            end foreach,
            foreach CCEmail in CCEmails do
                ODBCConnection:execCommand(sqlInsertEmails, [integer(Id), string(CCEmail), string("CC")])
            end foreach
        catch _ do
            serviceException::userError("Cannot insert to notification log list.")
        end try.

%=====================================================================================================
% Update NotificationPersonLog
%=====================================================================================================
constants
    sql_InsertToPersonLog =
        "INSERT INTO NotificationPersonLog (PersonId, NotificationJobId, AbsensePeriodStart, ManagerId, ManagerEmail, HRUnit, HREmail, TimeStamp) VALUES (?,?,?,?,?,?,?,?)".

class predicates
    updateNotificationPersonLog : (odbcConnection ODBCConnection, integer PersonID, integer NotificationJobId, gmtTimeValue AbsensePeriodStart,
        integer ManagerId, string ManagerEmail, integer HRUnit, string HREmail).
clauses
    updateNotificationPersonLog(ODBCConnection, PersonID, NotificationJobId, AbsensePeriodStart, ManagerId, ManagerEmail, HRUnit, HREmail) :-
        Now = time::getCurrentGmtTimeValue(),
        ODBCConnection:timeFormatter := timeFormatter::new_UTC(),
        try
            ODBCConnection:execCommand(sql_InsertToPersonLog,
                [
                    integer(PersonID),
                    integer(NotificationJobId),
                    gmtTimeValue(AbsensePeriodStart),
                    integer(ManagerId),
                    string(ManagerEmail),
                    integer(HRUnit),
                    string(HREmail),
                    gmtTimeValue(Now)
                ])
        catch _ do
            serviceException::userError("Cannot update Notification Person Log.")
        end try.

%=====================================================================================================
% Get Last Time processed time
%=====================================================================================================
constants
    sqlGetLastTimeProcessed = "SELECT TimeStamp FROM NotificationJobLastProcessedTime WHERE NotificationJobId=?".

class predicates
    getLastDateProcessed : (odbcConnection ODBCConnection, integer NotificationJobId) -> date Date.
clauses
    getLastDateProcessed(ODBCConnection, NotificationJobId) = LastTimeProcessed :-
        Stmt = ODBCConnection:execDirect(sqlGetLastTimeProcessed, [integer(NotificationJobId)]),
        try
            if not(Stmt:fetch()) then
                T = time::newZero(),
                T1 = T:gmtTimeValue,
                T2 = time::newFromGMT(T1),
                T2:getDate(Y, M, D),
                LastTimeProcessed = tuple(Y, M, D)
            else
                T = time::newFromGMT(Stmt:getColumnValue_gmtTimeValue(1)),
                T:getDate(Y, M, D),
                LastTimeProcessed = tuple(Y, M, D)
            end if
        finally
            Stmt:free()
        end try.

%=====================================================================================================
% Helpers
%=====================================================================================================
class predicates
    convertStrToWeekDay : (string Day) -> dayOfWeek WeekDay.
clauses
    convertStrToWeekDay("Sunday") = 0 :-
        !.
    convertStrToWeekDay("Monday") = 1 :-
        !.
    convertStrToWeekDay("Tuesday") = 2 :-
        !.
    convertStrToWeekDay("Wednesday") = 3 :-
        !.
    convertStrToWeekDay("Thursday") = 4 :-
        !.
    convertStrToWeekDay("Friday") = 5 :-
        !.
    convertStrToWeekDay("Saturday") = 6 :-
        !.
    convertStrToWeekDay(_) = _ :-
        serviceException::userError("Wrong weekday").

class predicates
    convertStrToWeekNumber : (string IndexStr) -> weekNumber Index.
clauses
    convertStrToWeekNumber("first") = first :-
        !.
    convertStrToWeekNumber("second") = second :-
        !.
    convertStrToWeekNumber("third") = third :-
        !.
    convertStrToWeekNumber("fourth") = fourth :-
        !.
    convertStrToWeekNumber("last") = last :-
        !.
    convertStrToWeekNumber(_) = _ :-
        serviceException::userError("Wrong week number").

class predicates
    getBeginEndDaysForWeekNumber : (integer Y, integer M, weekNumber WeekNumber) -> tuple{integer BeginDay, integer EndDay}.
clauses
    getBeginEndDaysForWeekNumber(Y, 2, last) = if time::isLeapYear(Y) then tuple(29, 29) else tuple(22, 28) end if :-
        !.
    getBeginEndDaysForWeekNumber(_, _, first) = tuple(1, 7) :-
        !.
    getBeginEndDaysForWeekNumber(_, _, second) = tuple(8, 14) :-
        !.
    getBeginEndDaysForWeekNumber(_, _, third) = tuple(15, 21) :-
        !.
    getBeginEndDaysForWeekNumber(_, _, fourth) = tuple(22, 28) :-
        !.
    getBeginEndDaysForWeekNumber(Y, M, last) = tuple(22, time::getDaysInMonth(Y, M)) :-
        !.

class predicates
    getDayList : (time* TL) -> date* DL.
clauses
    getDayList([]) = [].
        % we only need one element, which either today or last processed
    getDayList([H | _]) = [tuple(Y, M, D)] :-
        H:getDate(Y, M, D).

class predicates
    getToday : () -> date TodayDate.
clauses
    getToday() = TodayDate :-
        Now = time::now(),
        Now:getDate(Y, M, D),
        TodayDate = tuple(Y, M, D).

class predicates
    getToEmails : (odbcConnection ODBCConnection, integer NotificationJobId) -> string* ToEmails.
clauses
    getToEmails(ODBCConnection, NotificationJobId) = ToEmails :-
        SQL = @"SELECT Recipients.Email
                        FROM NotificationJob
                        left join NotificationToRecipients on NotificationJob.Id = NotificationToRecipients.NotificationJobID
                        left join Recipients on NotificationToRecipients.RecipientId = Recipients.Id
                        WHERE NotificationJob.Id=?",
        try
            Stmt = ODBCConnection:execDirect(SQL, [integer(NotificationJobId)]),
            try
                if oracle = getServerType(ODBCConnection) then
                    Stmt:bindCol_string(1, 1024)
                end if,
                ToEmails =
                    [ ToEmail ||
                        Stmt:fetch_nd(),
                        ToEmail = Stmt:tryGetColumnValue_string(1)
                    ]
            finally
                Stmt:free()
            end try
        catch Tr do
            exception::continue_unknown(Tr, "Error while finding To Emails")
        end try.

class predicates
    getCCEmails : (odbcConnection ODBCConnection, integer NotificationJobId) -> string* CCEmails.
clauses
    getCCEmails(ODBCConnection, NotificationJobId) = CCEmails :-
        SQL = @"SELECT Recipients.Email
                        FROM NotificationJob
                        left join NotificationCCRecipients on NotificationJob.Id = NotificationCCRecipients.NotificationJobID
                        left join Recipients on NotificationCCRecipients.RecipientId = Recipients.Id
                        WHERE NotificationJob.Id=?",
        try
            Stmt = ODBCConnection:execDirect(SQL, [integer(NotificationJobId)]),
            try
                if oracle = getServerType(ODBCConnection) then
                    Stmt:bindCol_string(1, 1024)
                end if,
                CCEmails =
                    [ CCEmail ||
                        Stmt:fetch_nd(),
                        CCEmail = Stmt:tryGetColumnValue_string(1)
                    ]
            finally
                Stmt:free()
            end try
        catch Tr do
            exception::continue_unknown(Tr, "Error which finding CC Emails")
        end try.

%=====================================================================================================
% Validators
%=====================================================================================================
constants
    sqlGetPredefined = @"SELECT Predefined FROM Recipients WHERE Id=?".
    notificationJobTypeList = 2.

class predicates
    checkIfManagerHRAreAllowedAsRecipients : (odbcConnection ODBCConnection, integer NotificationJobId, integer RecipientId).
clauses
    checkIfManagerHRAreAllowedAsRecipients(ODBCConnection, NotificationJobId, RecipientId) :-
        Type = getNotificationJobType(ODBCConnection, NotificationJobId),
        if Type = notificationJobTypeList then
            Stmt = ODBCConnection:execDirect(sqlGetPredefined, [integer(RecipientId)]),
            try
                if oracle = getServerType(ODBCConnection) then
                    Stmt:bindCol_boolean(1)
                end if,
                if Stmt:fetch() then
                    IsPredefined = Stmt:getColumnValue_boolean(1),
                    if IsPredefined = true then
                        serviceException::userError("To/CC Emails cannot be either Manager or HR.")
                    end if
                else
                    serviceException::userError("Recipient does not exist.")
                end if
            finally
                Stmt:free()
            end try
        end if.

constants
    sqlGetNotificationJobType = @"SELECT NotificationType FROM NotificationJob WHERE Id=?".

class predicates
    getNotificationJobType : (odbcConnection ODBCConnection, integer NotificationJobId) -> integer Type.
clauses
    getNotificationJobType(ODBCConnection, NotificationJobId) = Type :-
        Stmt = ODBCConnection:execDirect(sqlGetNotificationJobType, [integer(NotificationJobId)]),
        try
            if Stmt:fetch() then
                Type = Stmt:getColumnValue_integer(1)
            else
                serviceException::userError("Notification Job does not exist.")
            end if
        finally
            Stmt:free()
        end try.

end implement
