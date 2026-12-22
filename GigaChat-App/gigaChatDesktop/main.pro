% Copyright (c) 2026 BestProlog

implement main
    open core

class facts
    config : string := "config.json".

constants
    defaultLogFile : string = "gigaChatDesktop.log".

clauses
    run() :-
        CP = commandLineParser::new(),
        CP:acceptEmpty := true,
        CP:addOption_help("-help"),
        CP:addOption_1("-config", @<Load configuration file. Default "config.json">, "Config", { (ConfigFile) :- config := ConfigFile }),
        if ErrorMessage = CP:parse():isSome() then
            stdio::errorStream:write(ErrorMessage),
            programControl::setApplicationExitCode(2)
        else
            runWindow()
        end if.

% The window, the session and the message loop. Closing the window ends the loop.
% The log file is the first thing that lives and the last that dies, so that whatever goes wrong
% in between is in it: a window program has no console to print an exception to.
class predicates
    runWindow : ().
clauses
    runWindow() :-
        % an exception that escapes a window event would otherwise be dumped to a console that does not exist
        mainExe::exceptionDumper := chatWindow::unhandled,
        ConfigResult = chatWindow::readConfig(config),
        agentLog::init(chatWindow::logFileOf(ConfigResult, defaultLogFile)),
        try
            Form = chatWindow::new(gui::getScreenWindow()),
            Form:show(),
            Form:start(ConfigResult),
            messageLoop::run(),
            Form:shutdown()
        finally
            agentLog::close()
        end try.

end implement main

goal
    formWindow::run(main::run).
