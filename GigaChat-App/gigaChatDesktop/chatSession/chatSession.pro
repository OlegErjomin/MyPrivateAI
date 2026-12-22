% Copyright (c) 2026 BestProlog

% The session of a window with the GigaChat service and the MCP server: the same work as
% runSession, conversationLoop and ask of gigaAgent\main.pro, cut into pieces that a window can use.
% Nothing here blocks the caller: the opening and every question run on a worker thread, and what
% happens is reported as events.
% The state lives on the dispatcher thread (the GUI thread of the window); the worker threads only
% run the agent and hand their results over through the dispatcher.
implement chatSession
    open core, json

domains
    state = opening; ready; answering; dead; closed.
    % opening: a worker thread sets the session up; ready: takes questions;
    % answering: a worker thread answers a question; dead: cannot work; closed: shut down

facts
    dispatcher : dispatcher := runHere.
    eventHandler : eventCallback := ignore.
    state : state := closed.
    config : jsonValue := json::n.
    agent : gigaChatAgent := erroneous.
    mcp : mcpClient := erroneous.
    worker : thread := erroneous.
    tokenSeen : boolean := false. % a fragment of the current answer went to the eventHandler

clauses
    new().

class predicates
    runHere : dispatcher.
    % the default dispatcher: at once, on the calling thread
clauses
    runHere(Action) :-
        Action().

class predicates
    ignore : (chatEvent Event).
clauses
    ignore(_Event).

predicates
    emit : (chatEvent Event).
    % hands `Event` to the eventHandler through the dispatcher, so that the events arrive in order
clauses
    emit(Event) :-
        dispatcher({ :- eventHandler(Event) }).

% ---------------------------------------------------------------- Opening
clauses
    start(Config) :-
        config := Config,
        state := opening,
        worker := thread::start(connect).

predicates
    connect : ().
    % the worker thread of start: everything that can take long
clauses
    connect() :-
        try
            GigaChat = gigaChatApi::new(),
            GigaChat:init(config),
            _Token = GigaChat:auth(),
            % mcpGetClient starts the server and performs the MCP handshake (initialize) itself
            Mcp = GigaChat:mcpGetClient(),
            % the optional "onec" section of the configuration: the connection lives as long as the
            % MCP server process, and a 1C server that does not answer holds this for minutes
            OnecState = agentSetup::connectOnec(Mcp, config, reportOnec),
            Agent = gigaChatAgent::new(GigaChat, Mcp, agentSetup::instructions(OnecState)),
            Agent:diagnostic := agentSetup::diagnosticEnabled(config),
            % the agent reports on the thread that runs it; the session passes it on
            Agent:tokenHandler := onToken,
            Agent:lineHandler := reportLine,
            Agent:diagnosticHandler := onNote,
            dispatcher({ :- opened(Agent, Mcp, OnecState) })
        catch TraceId do
            % the window gets the message of the exception, the call stack only goes to the log file
            Text = agentLog::report("Can't start the session", TraceId),
            dispatcher({ :- died(Text) })
        end try.

predicates
    opened : (gigaChatAgent Agent, mcpClient Mcp, agentSetup::onecState OnecState).
    % on the dispatcher
clauses
    opened(_Agent, Mcp, _OnecState) :-
        closed = state,
        !,
        % the window was closed while the session was being opened
        Mcp:close().
    opened(Agent, Mcp, OnecState) :-
        agent := Agent,
        mcp := Mcp,
        state := ready,
        emit(connected(OnecState)).

predicates
    died : (string Text).
    % on the dispatcher
clauses
    died(Text) :-
        if closed <> state then
            state := dead,
            emit(dead(Text))
        end if.

% ---------------------------------------------------------------- Questions
clauses
    ask(Text) = accepted :-
        ready = state,
        !,
        state := answering,
        tokenSeen := false,
        % said before the first fragment: the question is on the transcript when the answer starts
        emit(user(Text)),
        worker := thread::start({ :- answer(Text) }).
    ask(_Text) = notReady :-
        opening = state,
        !.
    ask(_Text) = busy :-
        answering = state,
        !.
    ask(_Text) = dead.

predicates
    answer : (string Text).
    % the worker thread of ask
clauses
    answer(Text) :-
        try
            Answer = agent:run(Text),
            dispatcher({ :- answered(Answer) })
        catch TraceId do
            Reason = agentLog::report("Error", TraceId),
            dispatcher({ :- failed(Reason) })
        end try.

predicates
    answered : (string Answer).
    % on the dispatcher
clauses
    answered(Answer) :-
        if answering = state then
            state := ready,
            % without streaming the whole answer comes back here instead of in fragments
            if false = tokenSeen and "" <> Answer then
                emit(token(Answer))
            end if,
            emit(chatSession::answered())
        end if.

predicates
    failed : (string Text).
    % on the dispatcher
clauses
    failed(Text) :-
        if answering = state then
            state := ready,
            emit(error(Text))
        end if.

clauses
    clear() = accepted :-
        ready = state,
        !,
        agent:reset(),
        emit(cleared()).
    clear() = notReady :-
        opening = state,
        !.
    clear() = busy :-
        answering = state,
        !.
    clear() = dead.

clauses
    isAnswering() :-
        answering = state.

% ---------------------------------------------------------------- What the agent reports
% These run on the worker threads, while the agent answers.
predicates
    onToken : gigaChatAgent::tokenCallback.
clauses
    onToken(Text) :-
        tokenSeen := true,
        emit(token(Text)).

predicates
    reportLine : gigaChatAgent::lineCallback.
    % a service record of the agent, with the stamp of the agent
clauses
    reportLine(Stamp, Text) :-
        emit(line(Stamp, Text)).

predicates
    reportOnec : agentSetup::reporter.
    % a record of the 1C connection, stamped here
clauses
    reportOnec(Text) :-
        emit(line(utils::logTimeStamp(), Text)).

predicates
    onNote : gigaChatAgent::tokenCallback.
clauses
    onNote(Text) :-
        emit(note(Text)).

% ---------------------------------------------------------------- Shutdown
clauses
    shutdown() :-
        if answering = state, Worker = notErroneous(worker) then
            % an answer cannot be interrupted: give it three seconds, the caller ends the program anyway
            _ = Worker:wait(3000)
        end if,
        state := closed,
        if Mcp = notErroneous(mcp) then
            mcp := erroneous,
            Mcp:close()
        end if.

end implement chatSession
