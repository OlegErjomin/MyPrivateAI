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
            agentLog::init(logFileOf(Config)),
            try
                runSession(Config)
            finally
                agentLog::close()
            end try
        end if.

class predicates
    logFileOf : (jsonValue Config) -> string LogFile.
    % the "logFile" value of the configuration; the default when it is missing, empty or not a string
clauses
    logFileOf(Config) = LogFile :-
        if o(ConfigObj) = Config, some(s(Configured)) = ConfigObj:get_optional("logFile"), "" <> Configured then
            LogFile = Configured
        else
            LogFile = agentLog::defaultLogFile
        end if.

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
            connectOnec(MCP, Config),
            Agent =
                gigaChatAgent::new(GigaChat, MCP,
                    "Ты квалифицированный пользователь 1С. Используй MCP сервер для выполнения запросов к информационной базе, и другие инструменты когда это нужно."),
            Agent:diagnostic := diagnosticEnabled(Config),
            conversationLoop(Agent)
        finally
            % always stop the MCP server process, even if the loop ends with an exception
            MCP:close()
        end try.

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

class predicates
    diagnosticEnabled : (jsonValue Config) -> boolean Enabled.
clauses
    diagnosticEnabled(Config) = Enabled :-
        if o(ConfigObj) = Config, some(true) = ConfigObj:get_boolean_optional("diagnostic") then
            Enabled = true
        else
            Enabled = false
        end if.

% Connects the MCP server to the 1C infobase when the configuration has an "onec" section
% with a connection string and a user. The server keeps the connection until it is stopped below.
% A failure is reported and the session goes on: onec_query then answers with an error.
class predicates
    connectOnec : (mcpClient Mcp, jsonValue Config).
    onecArguments : (jsonObject Onec) -> optional{jsonObject} Arguments.
clauses
    connectOnec(Mcp, Config) :-
        if o(ConfigObj) = Config, some(o(Onec)) = ConfigObj:get_optional("onec"), some(Arguments) = onecArguments(Onec) then
            try
                % said before the call: a 1C server that does not answer holds this line for a long time
                console::writef("1C: connecting to the infobase as user %...\n", Arguments:get_string("usr")),
                Text = Mcp:callTool("onec_connect", Arguments, _IsError),
                console::writef("1C: %\n", Text)
            catch TraceId do
                % callTool raises when the server rejects the call itself (e.g. the tool is unknown)
                console::writef("1C: %\n", agentLog::report("Can't connect", TraceId))
            end try
        end if.

clauses
    onecArguments(Onec) = Arguments :-
        ConnectionString = Onec:get_string_default("connectionString"),
        Usr = Onec:get_string_default("usr"),
        if "" = ConnectionString orelse "" = Usr then
            Arguments = none % the section is there, but there is nothing to connect with
        else
            Args = jsonObject::new(),
            Args:set_string("connection_string", ConnectionString),
            Args:set_string("usr", Usr),
            Args:set_string("pwd", Onec:get_string_default("pwd")),
            Arguments = some(Args)
        end if.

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
