% Copyright (c) 2026 BestProlog

implement onecConnection
    open core

constants
    % how often a waiting request checks that the connection thread is still alive
    livenessInterval : unsigned = 1000.
    shutdownTimeout : unsigned = 5000.

% ---------------------------------------------------------------------------
% The connection thread
%
% COM objects belong to the thread that created them, and requests are served by
% different pool threads. So one dedicated thread owns the cached connection:
% it creates it, runs every job that uses it and releases it. The request thread
% hands the job over through a queue and waits for an event.
class facts
    % Read and changed by the request threads. Requests are served one at a time,
    % so they never do it concurrently.
    jobs : waitableQueue{runnable} := waitableQueue{runnable}::new().
    worker : optional{thread} := none.
    % Belong to the connection thread: only the closures it runs may touch them.
    infobase : optional{comDispInterface} := none.
    savedParameters : tuple{string ConnectionString, string Usr, string Pwd} := tuple("", "", "").

clauses
    connect(ConnectionString, Usr, Pwd) = perform({ () = openInfobase(ConnectionString, Usr, Pwd) }).

clauses
    run(Job) = perform({ () = runConnected(Job) }).

clauses
    shutdown() :-
        if some(Worker) = worker then
            worker := none,
            % the release runs on the connection thread, like every other use of the connection;
            % closing the queue afterwards ends the thread loop
            jobs:insert({ () :- releaseInfobase() }),
            jobs:close(),
            _ = Worker:wait(shutdownTimeout)
        end if.

class predicates
    ensureWorker : ().
clauses
    ensureWorker() :-
        if none = worker then
            jobs := waitableQueue{runnable}::new(),
            % the thread gets the same COM mode (STA) as the request threads; what matters is that
            % one thread creates the connection and runs every job for it
            worker := some(thread::start(workerLoop, thread::defaultStackSize, exe_api::ole))
        end if.

class predicates
    workerLoop : ().
clauses
    workerLoop() :-
        % fails once the queue is closed and empty; the thread then ends and COM is uninitialized
        if Work = jobs:getFirst() then
            Work(),
            workerLoop()
        end if.

class predicates
    perform : (function{onecQuery::outcome} Work) -> onecQuery::outcome Outcome.
clauses
    perform(Work) = Outcome :-
        ensureWorker(),
        Slot = varM{onecQuery::outcome}::new_erroneous(),
        Done = event::create(),
        % the closure signals Done on every path, so the caller never waits for good
        jobs:insert({ () :- Slot:value := safely(Work), Done:setSignaled(true) }),
        waitDone(Done),
        Outcome = Slot:value.

class predicates
    safely : (function{onecQuery::outcome} Work) -> onecQuery::outcome Outcome.
    % connection thread: an exception must not leave the caller waiting forever
clauses
    safely(Work) = Outcome :-
        try
            Outcome = Work()
        catch TraceId do
            Outcome = onecQuery::failed("Internal error on the 1C connection thread", exceptionDump::dumpToString(TraceId))
        end try.

class predicates
    waitDone : (event Done).
clauses
    waitDone(Done) :-
        if multiThread_native::wait_timeout = Done:wait(livenessInterval) then
            % a long 1C call is fine, a dead connection thread is not
            if some(Worker) = worker, Worker:isActive() then
                waitDone(Done)
            else
                exception::raise_user("The 1C connection thread is not running", [])
            end if
        end if.

% ---------------------------------------------------------------------------
% Jobs of the connection thread
class predicates
    runConnected : (job Job) -> onecQuery::outcome Outcome.
clauses
    runConnected(Job) = Job(Ib) :-
        some(Ib) = infobase,
        !.
    runConnected(_Job) = onecQuery::failed("Not connected to the 1C infobase. Call onec_connect first.", "").

class predicates
    openInfobase : (string ConnectionString, string Usr, string Pwd) -> onecQuery::outcome Outcome.
clauses
    openInfobase(ConnectionString, Usr, Pwd) = Outcome :-
        tuple(SavedConnectionString, SavedUsr, SavedPwd) = savedParameters,
        % an omitted parameter keeps the value of the earlier call, so the tool can reconnect
        NewConnectionString = if "" = ConnectionString then SavedConnectionString else ConnectionString end if,
        NewUsr = if "" = Usr then SavedUsr else Usr end if,
        NewPwd = if "" = Pwd then SavedPwd else Pwd end if,
        if "" = NewConnectionString then
            Outcome = onecQuery::failed("Missing required argument: connection_string", "")
        elseif "" = NewUsr then
            Outcome = onecQuery::failed("Missing required argument: usr", "")
        else
            % kept even when the attempt fails, so that it can be repeated without the arguments
            savedParameters := tuple(NewConnectionString, NewUsr, NewPwd),
            Outcome = replaceInfobase(NewConnectionString, NewUsr, NewPwd)
        end if.

class predicates
    replaceInfobase : (string ConnectionString, string Usr, string Pwd) -> onecQuery::outcome Outcome.
    % the cached connection goes first, so a failed attempt leaves nothing stale behind
clauses
    replaceInfobase(ConnectionString, Usr, Pwd) = Outcome :-
        releaseInfobase(),
        try
            % CLSID of V83.COMConnector: {181E893D-73A4-4722-B61D-D604B3D67D47}
            ClassId = core::nativeGuid(0x181E893D, 0x73A4, 0x4722, 0xB6, 0x1D, 0xD6, 0x04, 0xB3, 0xD6, 0x7D, 0x47),
            Unknown = comCreation::createInstance(ClassId, iDispatch::iid),
            Connector = comDispInterface::new(uncheckedConvert(iDispatch, Unknown)),
            try
                ConnectionLine = string::format("%;Usr=\"%\";Pwd=\"%\";", withoutFinalSemicolon(ConnectionString), Usr, Pwd),
                Infobase = onecQuery::objectOf(onecQuery::callMethod(Connector, "Connect", [comDomains::string(ConnectionLine)])),
                infobase := some(Infobase),
                % the password and the connection string stay in this process
                Data = jsonObject::new(),
                Data:set_string("user", Usr),
                Outcome = onecQuery::ok(Data)
            finally
                Connector:release()
            end try
        catch ConnectTrace do
            % the details may describe the server and user: log only
            Outcome = onecQuery::failed("Cannot connect to the 1C infobase, see the server log", exceptionDump::dumpToString(ConnectTrace))
        end try.

class predicates
    withoutFinalSemicolon : (string ConnectionString) -> string Base.
    % the parameters are separated by ";", so the connection string may come with or without a final one
clauses
    withoutFinalSemicolon(ConnectionString) = Base :-
        if string::hasSuffix(string::trim(ConnectionString), ";", Rest) then
            Base = withoutFinalSemicolon(Rest)
        else
            Base = string::trim(ConnectionString)
        end if.

class predicates
    releaseInfobase : ().
    % close the 1C connection deterministically instead of waiting for GC
clauses
    releaseInfobase() :-
        if some(Ib) = infobase then
            infobase := none,
            Ib:release()
        end if.

end implement onecConnection
