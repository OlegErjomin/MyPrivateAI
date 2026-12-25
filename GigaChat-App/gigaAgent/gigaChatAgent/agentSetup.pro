% Copyright (c) 2026 BestProlog

implement agentSetup
    open core, json

constants
    baseInstructions : string =
        "Ты квалифицированный пользователь 1С. Используй MCP сервер для выполнения запросов к информационной базе, и другие инструменты когда это нужно.".

clauses
    logFileOf(Config, Default) = LogFile :-
        if o(ConfigObj) = Config and some(s(Configured)) = ConfigObj:get_optional("logFile") and "" <> Configured then
            LogFile = Configured
        else
            LogFile = Default
        end if.

clauses
    diagnosticEnabled(Config) = Enabled :-
        if o(ConfigObj) = Config and some(true) = ConfigObj:get_boolean_optional("diagnostic") then
            Enabled = true
        else
            Enabled = false
        end if.

class predicates
    onecArguments : (jsonObject Onec) -> optional{jsonObject} Arguments.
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

clauses
    connectOnec(Mcp, Config, Reporter) = State :-
        if o(ConfigObj) = Config and some(o(Onec)) = ConfigObj:get_optional("onec") and some(Arguments) = onecArguments(Onec) then
            try
                % said before the call: a 1C server that does not answer holds this record for a long time
                Reporter(string::format("1C: connecting to the infobase as user %...", Arguments:get_string("usr"))),
                Text = Mcp:callTool("onec_connect", Arguments, IsError),
                Reporter(string::concat("1C: ", Text)),
                State = if true = IsError then failed else connected end if
            catch TraceId do
                % callTool raises when the server rejects the call itself (e.g. the tool is unknown)
                Reporter(string::concat("1C: ", agentLog::report("Can't connect", TraceId))),
                State = failed
            end try
        else
            State = notConfigured
        end if.

clauses
    instructions(connected) =
        string::concat(baseInstructions,
            " Подключение к информационной базе 1С уже установлено и действует до конца сеанса."
            " Вызывай onec_query и onec_exec напрямую. Не вызывай onec_connect"
            " и не проси у пользователя строку подключения, имя пользователя или пароль."
            " Обязательно извлекай параметры запроса из промпта.").
    instructions(failed) =
        string::concat(baseInstructions,
            " Подключиться к информационной базе 1С не удалось, сообщение об ошибке агент только что показал пользователю,"
            " а параметры подключения задаются в его файле config.json."
            " Сообщи пользователю об этом: параметры нужно исправить в config.json и перезапустить агента."
            " Сам параметры подключения не запрашивай. Если пользователь попросит повторить подключение,"
            " вызови onec_connect без аргументов: сервер повторит попытку с теми же параметрами.").
    instructions(notConfigured) =
        string::concat(baseInstructions,
            " Подключения к информационной базе 1С сейчас нет. Если для ответа нужны данные 1С,"
            " попроси у пользователя строку подключения, имя пользователя и пароль и вызови onec_connect,"
            " затем onec_query и onec_exec.").

end implement agentSetup
