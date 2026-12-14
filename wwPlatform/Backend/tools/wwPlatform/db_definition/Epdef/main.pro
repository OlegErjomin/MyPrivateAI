implement main
    open core

class predicates
    commandline:() determ.

clauses
    commandline() :-
        S = mainExe::getCommandLine(),
        not(S = ""),
        file::existExactFile(S),
        CmdLines = file::readString(S, _),
        dump::do_cmd_lines(CmdLines).

  clauses
    run():-
        console::init(),
        stdio::errorStream:setMode(stream::ansi(utf8)),
        stdio::outputStream:setMode(stream::ansi(utf8)),
        if commandline() then
        end if,
        succeed(). % place your own code here
end implement main

goal
    mainExe::run(main::run).
