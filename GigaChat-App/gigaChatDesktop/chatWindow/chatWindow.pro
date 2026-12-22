% Copyright (c) 2026 BestProlog

% The window holds one control, a WebView2 that shows the page of chatPage: the transcript of the
% conversation, rendered by Edge. The page sends requests (ready, ask, clear) as JSON messages,
% the window sends the events of the session the same way; see chatPage\ui\app.js for both shapes.
implement chatWindow inherits formWindow
    open core, json, vpiDomains, chatSession

constants
    title : string = "GigaChat".

facts
    session : chatSession := erroneous.
    view : webView2 := erroneous.
    pageReady : boolean := false. % the page has loaded and takes events
    pending : string* := []. % the messages that came before that, oldest first

class facts
    current : chatWindow := erroneous. % the window of the program; erroneous once it is closed

clauses
    new(Parent) :-
        formWindow::new(Parent),
        current := This,
        setText(title),
        setIcon(application_icon),
        setRect(rct(40, 30, 640, 560)),
        setDecoration(titlebar([frameDecoration::closeButton, frameDecoration::maximizeButton, frameDecoration::minimizeButton])),
        setBorder(frameDecoration::sizeBorder),
        setState([wsf_ClipSiblings, wsf_ClipChildren]),
        menuSet(noMenu),
        setCloseResponder(onClose),
        addDestroyListener(onDestroyed),
        View = webView2::new(This),
        view := View,
        View:dockStyle := control::dockFill,
        View:withWebView(onWebView).

clauses
    show() :-
        formWindow::show(),
        % the native window exists only now: it gets its size in pixels, relative to the screen, and
        % goes to the middle of it before the message loop runs
        sizeToScreen(),
        center().

predicates
    sizeToScreen : ().
    % the client area: 1100 x 860 pixels on a large screen; a small screen keeps a margin for the
    % window. The size is set once the native window exists: setClientRect takes pixels
clauses
    sizeToScreen() :-
        ScreenWidth = systemInformation_native::getSystemMetrics(systemInformation_native::sm_cxscreen),
        ScreenHeight = systemInformation_native::getSystemMetrics(systemInformation_native::sm_cyscreen),
        Width = if ScreenWidth < 1200 then ScreenWidth - 100 else 1100 end if,
        Height = if ScreenHeight < 980 then ScreenHeight - 120 else 860 end if,
        setClientRect(rct(0, 0, Width, Height)).

predicates
    onDestroyed : window::destroyListener.
clauses
    onDestroyed(_Source) :-
        % nothing is shown any more, unhandled exceptions only go to the log file
        current := erroneous.

% ---------------------------------------------------------------- Starting and ending
clauses
    start(Result) :-
        Session = chatSession::new(),
        session := Session,
        Session:dispatcher := postToWindow,
        Session:eventHandler := onEvent,
        if config(Config) = Result then
            Session:start(Config)
        else
            % the window stays open, so that the reason can be read
            deliver(json::asString(o(deadJson(problemOf(Result)))))
        end if.

class predicates
    problemOf : (configResult Result) -> string Problem.
    % the reason of a noConfig
clauses
    problemOf(noConfig(Problem)) = Problem :-
        !.
    problemOf(config(_Config)) = "".

clauses
    readConfig(FileName) = Result :-
        try
            Result = config(json::fromString(file::readString(FileName)))
        catch TraceId do
            Result = noConfig(string::format("Can't read configuration file %: %", FileName, agentLog::messageOf(TraceId)))
        end try.

clauses
    logFileOf(config(Config), Default) = agentSetup::logFileOf(Config, Default).
    logFileOf(noConfig(_Problem), Default) = Default.

clauses
    shutdown() :-
        session:shutdown().

% ---------------------------------------------------------------- Session events
predicates
    postToWindow : chatSession::dispatcher.
    % the dispatcher of the session: the GUI thread, and only while the window exists
clauses
    postToWindow(Action) :-
        postAction(Action).

predicates
    onEvent : (chatSession::chatEvent Event).
    % on the GUI thread: the event goes to the page
clauses
    onEvent(Event) :-
        deliver(json::asString(o(eventJson(Event)))).

predicates
    deliver : (string Text).
    % one JSON message for the page; until the page has loaded they wait in `pending`
clauses
    deliver(Text) :-
        if true = pageReady then
            view:withWebView({ (W) :- W:postWebMessageAsJson(Text) })
        else
            pending := list::append(pending, [Text])
        end if.

predicates
    flush : ().
    % the messages that came before the page was ready, oldest first
clauses
    flush() :-
        Waiting = pending,
        pending := [],
        foreach Text = list::getMember_nd(Waiting) do
            view:withWebView({ (W) :- W:postWebMessageAsJson(Text) })
        end foreach.

class predicates
    eventJson : (chatSession::chatEvent Event) -> jsonObject Json.
    % the messages the page handles; "event" names them
clauses
    eventJson(connected(Onec)) = J :-
        J = message("connected"),
        J:set_string("onec", onecName(Onec)).
    eventJson(user(Text)) = J :-
        J = message("user"),
        J:set_string("text", Text).
    eventJson(token(Text)) = J :-
        J = message("token"),
        J:set_string("text", Text).
    eventJson(answered()) = message("answered").
    eventJson(cleared()) = message("cleared").
    eventJson(line(Stamp, Text)) = lineJson(Stamp, Text).
    eventJson(note(Text)) = J :-
        J = message("note"),
        J:set_string("text", Text).
    eventJson(error(Text)) = J :-
        J = message("error"),
        J:set_string("text", Text).
    eventJson(dead(Text)) = deadJson(Text).

class predicates
    message : (string Name) -> jsonObject Json.
clauses
    message(Name) = J :-
        J = jsonObject::new(),
        J:set_string("event", Name).

class predicates
    lineJson : (string Stamp, string Text) -> jsonObject Json.
clauses
    lineJson(Stamp, Text) = J :-
        J = message("line"),
        J:set_string("stamp", Stamp),
        J:set_string("text", Text).

class predicates
    deadJson : (string Text) -> jsonObject Json.
clauses
    deadJson(Text) = J :-
        J = message("dead"),
        J:set_string("text", Text).

class predicates
    rejectedJson : (chatSession::askResult Reason, string Text) -> jsonObject Json.
    % the page asked for something the session could not do; it gets its text back
clauses
    rejectedJson(Reason, Text) = J :-
        J = message("rejected"),
        J:set_string("reason", askResultName(Reason)),
        J:set_string("text", Text).

class predicates
    onecName : (agentSetup::onecState State) -> string Name.
clauses
    onecName(agentSetup::connected) = "connected".
    onecName(agentSetup::failed) = "failed".
    onecName(agentSetup::notConfigured) = "notConfigured".

class predicates
    askResultName : (chatSession::askResult Result) -> string Name.
clauses
    askResultName(chatSession::accepted) = "accepted".
    askResultName(chatSession::notReady) = "notReady".
    askResultName(chatSession::busy) = "busy".
    askResultName(chatSession::dead) = "dead".

% ---------------------------------------------------------------- The page
predicates
    onWebView : webView2::withWebViewAction.
    % runs on the GUI thread once the WebView2 control exists
clauses
    onWebView(W) :-
        _ = W:add_WebMessageReceived(onMessage),
        _ = W:add_NewWindowRequested(onNewWindow),
        Settings = W:settings,
        % the transcript is the whole window: no status bar, and F5 must not throw the conversation away
        Settings:isStatusBarEnabled := b_false,
        Settings3 = Settings:getInterface(iCoreWebView2Settings3::iid),
        Settings3:areBrowserAcceleratorKeysEnabled := b_false,
        W:navigateToString(chatPage::html()).

predicates
    onMessage : predicate{iCoreWebView2WebMessageReceivedEventArgs}.
    % a request of the page; runs on the GUI thread
clauses
    onMessage(Args) :-
        try
            handle(json::fromString(Args:webMessageAsJson))
        catch TraceId do
            report("Can't handle a request of the page", TraceId)
        end try.

predicates
    handle : (jsonValue Request).
    % the requests of the page (chatPage\ui\app.js): ready, ask, clear
clauses
    handle(o(Request)) :-
        Method = Request:get_string_default("method"),
        if "ready" = Method then
            pageReady := true,
            flush()
        elseif "ask" = Method then
            Text = Request:get_string_default("text"),
            Session = session,
            Result = Session:ask(Text),
            if chatSession::accepted <> Result then
                deliver(json::asString(o(rejectedJson(Result, Text))))
            end if
        elseif "clear" = Method then
            Session = session,
            Result = Session:clear(),
            if chatSession::accepted <> Result then
                deliver(json::asString(o(rejectedJson(Result, ""))))
            end if
        end if,
        !.
    handle(Message) :-
        % not a JSON object: nothing can be done with it, but it must not disappear without a trace
        Text = json::asString(Message),
        showLine(utils::logTimeStamp(), string::concat("error: unexpected message from the page: ", string::truncate(Text, 200))).

predicates
    onNewWindow : predicate{iCoreWebView2NewWindowRequestedEventArgs}.
    % a link of the page that wants a window of its own (every link of an answer is target=_blank):
    % an http(s) address goes to the default browser, anything else is dropped. A request that is
    % not handled would open a second, bare WebView2 window instead
clauses
    onNewWindow(Args) :-
        Uri = Args:uri,
        Args:handled := b_true,
        if string::hasPrefix(Uri, "https://") orelse string::hasPrefix(Uri, "http://") then
            shell_api::shellExecute(nullHandle, "open", Uri)
        end if.

% ---------------------------------------------------------------- Closing
predicates
    onClose : frameDecoration::closeResponder.
    % an answer cannot be interrupted: ask before it is lost
clauses
    onClose(_Source) = frameDecoration::acceptClose :-
        Session = session,
        not(Session:isAnswering()),
        !.
    onClose(_Source) = Response :-
        messageBox::displayYesNo_dt(This, "Ответ ещё готовится. Закрыть окно и прервать его?", title),
        !,
        Response = frameDecoration::acceptClose.
    onClose(_Source) = frameDecoration::denyClose.

% ---------------------------------------------------------------- Exceptions
% showLine is declared in the interface: the class predicate unhandled reaches it through the window
clauses
    showLine(Stamp, Text) :-
        deliver(json::asString(o(lineJson(Stamp, Text)))).

predicates
    report : (string Context, exception::traceId TraceId).
    % the call stack goes to the log file, the transcript gets the one line of agentLog::report
clauses
    report(Context, TraceId) :-
        showLine(utils::logTimeStamp(), agentLog::report(Context, TraceId)).

clauses
    unhandled(TraceId) :-
        Text = agentLog::report("Unhandled exception", TraceId),
        if Window = notErroneous(current) then
            % posted, so that the record is shown on the GUI thread whatever thread dumped the exception
            Window:postAction({ :- Window:showLine(utils::logTimeStamp(), Text) })
        end if.

end implement chatWindow
