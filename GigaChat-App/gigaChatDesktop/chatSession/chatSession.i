% Copyright (c) 2026 BestProlog

interface chatSession
    open core, json

domains
    chatEvent =
        connected(agentSetup::onecState Onec);
            % the session is open and takes questions; `Onec` says whether the 1C infobase is connected
        user(string Text);
            % the question was accepted
        token(string Text);
            % a fragment of the answer; the fragments of one answer come in order
        answered();
            % the answer is complete
        cleared();
            % the conversation was forgotten: the transcript can go
        line(string Stamp, string Text);
            % a service record, shaped like the records of the log files: a failed tool call,
            % the reasons after the run, the 1C connection
        note(string Text);
            % a diagnostic record: a tool call or its result (only with "diagnostic": true)
        error(string Text);
            % the question could not be answered; the session goes on
        dead(string Text).
            % the session cannot work (no GigaChat, no MCP server); it takes no questions any more

domains
    askResult = accepted; notReady; busy; dead.
    % the answer of ask and clear: the work is started; the session is still opening;
    % a question is being answered; the session cannot work

domains
    dispatcher = (runnable Action).
    % where the state of the session is changed and its events are raised

    eventCallback = (chatEvent Event).

properties
    dispatcher : dispatcher.
    % @short Runs `Action`, in order, each exactly once. A window posts it to its GUI thread, so that
    % its eventHandler is called there. Default: `Action` runs at once on the calling thread.
    % An `Action` that arrives after the window is gone is dropped, and so are its events.
    % @end

properties
    eventHandler : eventCallback.
    % @short Receives the events of the session, in order, on the dispatcher. Default ignores them.
    % @end

predicates
    start : (jsonValue Config).
    % @short Opens the session with `Config` (the parsed config.json) and returns at once: the GigaChat
    % token, the MCP server and the 1C connection are dealt with on a worker thread. connected or
    % dead ends the opening.
    % @end

predicates
    ask : (string Text) -> askResult Result.
    % @short Starts answering `Text` on a worker thread and returns at once. user, then the fragments
    % of the answer, then answered (or error) report what happens.
    % @end

predicates
    clear : () -> askResult Result.
    % @short Forgets the conversation so far, like reset of gigaChatAgent, and raises cleared.
    % Only while no question is being answered.
    % @end

predicates
    isAnswering : () determ.
    % @short Succeeds while a question is being answered.
    % @end

predicates
    shutdown : ().
    % @short Ends the session and stops the MCP server process. Call it on the dispatcher.
    % @end

end interface chatSession
