% Copyright (c) 2026 BestProlog

implement main
    open core, json

class facts
    config : string := "config.json".

clauses
    run() :-
        CP = commandLineParser::new(),
        CP:acceptEmpty := true,
        CP:addOption_help("-help"),
        CP:addOption_1("-config", @<Load configuration file. Default "config.json">, "Config", { (ConfigFile) :- config := ConfigFile }),
        % define command line options here
        if ErrorMessage = CP:parse():isSome() then
            stdio::errorStream:write(ErrorMessage),
            programControl::setApplicationExitCode(2)
        else
            % place your own code here
            console::initUtf8(),
            Config = getConfig(),
            agentLog::init(agentSetup::logFileOf(Config, agentLog::defaultLogFile)),
            try
                runSession(Config)
            finally
                agentLog::close()
            end try
        end if.

class predicates
    getConfig : () -> jsonValue.
clauses
    getConfig() = ConfigObj :-
        try
            ConfigText = file::readString(config),
            ConfigObj = json::fromString(ConfigText)
        catch _ do
            console::writef("Can't read configuration file %", config),
            ConfigObj = json::n
        end try.

% One session with the GigaChat service and the MCP server. The log file lives as long as the session.
class predicates
    runSession : (jsonValue Config).
clauses
    runSession(Config) :-
        GigaChat = gigaChatApi::new(),
        GigaChat:init(Config),
        _Token = GigaChat:auth(),
        % mcpGetClient starts the server and performs the MCP handshake (initialize) itself
        MCP = GigaChat:mcpGetClient(),
        try
            % optional "onec" section of the configuration: the connection lives as long as the MCP server process
            OnecState = agentSetup::connectOnec(MCP, Config, showOnec),
            Agent = gigaChatAgent::new(GigaChat, MCP, agentSetup::instructions(OnecState)),
            Agent:diagnostic := agentSetup::diagnosticEnabled(Config),
            conversationLoop(Agent)
        finally
            % always stop the MCP server process, even if the loop ends with an exception
            MCP:close()
        end try.

% The records of the 1C connection are printed as they come
class predicates
    showOnec : agentSetup::reporter.
clauses
    showOnec(Text) :-
        console::writef("%\n", Text).

class predicates
    conversationLoop : (gigaChatAgent Agent).
clauses
    conversationLoop(Agent) :-
        console::write("\n>> "),
        Question = console::readLine(),
        string::toLowerCase(Question) <> "quit",
        !,
        ask(Agent, Question),
        conversationLoop(Agent).
    conversationLoop(_Agent).

% One question. A failure (network error, HTTP error, ...) is reported and the conversation continues.
class predicates
    ask : (gigaChatAgent Agent, string Question).
clauses
    ask(Agent, Question) :-
        try
            Answer = Agent:run(Question),
            if false = Agent:streaming then
                % in streaming mode the timestamp comes with the first token (gigaChatAgent::writeToken)
                console::writef("[%] %\n", utils::timeStamp(), Answer)
            end if
        catch TraceId do
            console::write("\n", agentLog::report("Error", TraceId), "\n")
        end try.

end implement main

goal
    console::runUtf8(main::run).
