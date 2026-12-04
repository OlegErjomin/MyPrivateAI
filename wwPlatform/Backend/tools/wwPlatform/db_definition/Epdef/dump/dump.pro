implement dump
    open core, parse,   staffCrypt

class facts - symbols % ------------------------------------------------------------------------------

symbol : (string,string) nondeterm.

% -------------------------------------------------------------------------------------------------

class predicates
writestrlist : (string*) determ.
help : (string*,string*) multi (o,o) nondeterm(i,o).
license_nd : (string, string)   multi(o,o)  determ(i,o).
license_str_nd : (string)   multi(o).
license_str : (string, string)   procedure(i,o).


do_script : () determ.
strval_list : (string*) ->string*.
expandCommandline : (string) -> string.
do_cmd : (string* TokenList) determ.

clauses

% HELP INFORMATION ================================================================================


help(["help"],            ["help [<Topic>+]          List help information"]).

help(["symb"],            ["symb [<Var>=<Token>]     Define <Var> to be <Token>.",
                             "                         @<Var> will after that be substituted by <Token>"]).
help(["symbols"],         ["symbols                  Show symbol definitions"]).

help(["odbcBind"],             ["odbcBind [<Statement>]        Execute odbcBind statement"]).
help(["odbcBind","records"],   ["odbcBind records              Fetchnext all records in topmost statement.",
                           "                         Records are added to the value_list database"]).
help(["close","odbcBind"],     ["close odbcBind                Close topmost statement"]).

help(["tables"],          ["tables                   List all tables in table database"]).
help(["clear","tables"],  ["clear tables             Clear table database"]).
help(["table"],           ["table [<Table>]          Add <Table> to table database"]).
help(["remove","table"],  ["remove table [<Table>]   Remove <Table> from table database"]).
help(["extpro","tables"], ["extpro tables            Add all tables in extpro to table database",
                             "[<Filename>]"]).
help(["extpro","repair"], ["extpro repair            Openinvalid and close extpro database",
                             "[<Filename>]"]).
help(["extpro","dump"],   ["extpro dump              Dump extpro database"]).
help(["records"],         ["records                  List all records in value_list database"]).
help(["clear","records"], ["clear records            Clear value_list database"]).
help(["dump"],            ["dump [<Filename>]        Dump value_list database to file <Filename>"]).
help(["load"],            ["load [<Filename>]        Load value_list database from file <Filename>"]).
help(["prodb","records"], ["prodb records[<Filename>]Load records from extn. prolog database <Filename>"]).
help(["prodb","invalid","records"],
                          ["prodb invalid records    Load records from extn. prolog database <Filename>",
                           "[<Filename>              where the database is marked as invalid"]).

help(["extpro","create"], ["extpro create            Create an extpro database from text",
                             "[<Filename> <DefFilePath> <DefFile>+] descr. in <DefFile>'s"]).

help(["epro"],            ["epro [<Deffile>]         Connect to epro database - new topmost connection"]).
help(["odbcBind"],            ["odbcBind [<Datasource>]      Connect to odbcBind database - new topmost connection"]).
help(["disconnect"],      ["disconnect               Disconnect from topmost connection"]).
help(["connections"],     ["connections              Show all connections"]).

help(["export"],          ["export                   Export all records from the topmost connected database",
                           "                         to the internal value_list database"]).
help(["import"],          ["import                   Import all records in internal value_list database to",
                           "                         the topmost connected database"]).

help(["convert"],         ["convert                  Convert database to new database"]).

help(["commit"],          ["commit                   Commit topmost connection"]).

help(["rollback"],        ["rollback                 Rollback topmost connection"]).

help(["generate","constants"],
                          ["generate constants [<FileName>]"]).
help(["generate","constants7"],
                          ["generate constants7 [<FileName>] - dumps constant in class header"]).
help(["generate","code7"],
                          ["generate code7 [<FileName>] - dumps conversion code in class"]).
help(["textdump"],        ["textdump                dump records in buffer for import into eg. Access"]).
help(["license"], LicensListe) :-
  Lic1 = ["license <Installationsnavn> <Licens> <Egenskab> <Status>",
                         "  <Licens> :",
                         "\t* : All License"],
  XList = [X || license_str_nd(X)],
  Lic2 = [             "  <Egenskab>:",
				"\tn:	Ingen",
				"\tl<N>	Antal",
			"  <Status>:",
				"\tf:	Fuld licens",
				"\tt<D>:	Midlertidig licens indtil YYMMDD",
				"\tn:	Ingen licens"
			],
  L2 = list::append(Lic1, XList),
  LicensListe = list::append(L2, Lic2).

help(["password"], ["Engangspassword genereres med crypt\n\tcrypt \"Installationsnavn\" YYMMDD"]).
help(["do"],              ["do [<Filename>]          Execute script in <Filename>", "\t<Filename> er *.cmd.txt", "\t<Filename> på kommandolinien udføres default ved programstart"]).


license_nd("S", "Vagtplan (skal have egenskab antal (licenser)). Taget i brug fra  juni 2009.").
license_nd("s", "Løn. Ingen egenskab. Bruges ikke 8/1-02. ").
license_nd("c", "Omkostning. Ingen egenskab.").
license_nd("w", "Web. Ingen egenskab.").
license_nd("m", "Kapacitet. Ingen egenskab.").
license_nd("h", "Kapacitetshistogram. Ingen egenskab.").
license_nd("i", "Simulation. Ingen egenskab.").
license_nd("u", "Stedfortræder. Ingen egenskab.").
license_nd("k", "Komme/gå modulet. Ingen egenskab.").
license_nd("a", "Sammenkædning af aktiviteter og vagter. Ingen egenskab.").
license_nd("b", "Batchserver. Ingen egenskab.").
license_nd("p", "Ekstern password validering. Ingen egenskab.").
license_nd("A", "Automatisk planlægning. Ingen egenskab.").
license_nd("f", "Nøgletalssystemet (budgetmodul). Ingen egenskab.").
license_nd("W", "Datawarehouse. Ingen egenskab.").
license_nd("d", "Behovsberegning. Ingen egenskab.").

license_str_nd(S) :-
  license_nd(L, T),
  S = string::format("\t%: %", L,T).

license_str(Key, Value) :-
  license_nd(Key, Value),
  !.
license_str(Key, Value) :-
  Value = string::format("Unknown License '%'", Key).


class predicates
  database_output_format_parse : (string, database_output_format)
  procedure (i,o).

clauses
    % COMMAND EXECUTION ===============================================================================
    do_cmd(["symb",Symb,"=",Val]) :-
        retractall(symbol(Symb,_)),
        assertz(symbol(Symb,Val)),
        !.
    do_cmd(["pause"]) :-
        !,
        stdio::write("enter return\n"),
        _ = stdio::readLine().
    do_cmd(["parse","database", ProFile|DefL]) :-
        !,
        parse_epdblist_dt(DefL, ProFile),
        succeed.
    do_cmd(["format", ScopeStr, Type, PostFix, File]) :-
        database_output_format_parse(Type, DBfm),
        Scope = tryToScope(ScopeStr,["format", ScopeStr, Type, PostFix, File]),
        !,
        format_db_sql(DBfm, Scope, PostFix, File, normal, false).
    do_cmd(["formatsimulation", ScopeStr, Type, PostFix, File]) :-
        database_output_format_parse(Type, DBfm),
        parse::filenameSuffix := "_simulation",
        Scope = tryToScope(ScopeStr,["format", ScopeStr, Type, PostFix, File]),
        !,
        format_db_sql(DBfm, Scope, PostFix, File, normal, true).

    do_cmd(["formathist", ScopeStr, Type, File]) :-
        database_output_format_parse(Type, DBfm),
        Scope = tryToScope(ScopeStr,["formathist", ScopeStr, Type, File]),
        !,
        format_db_sql(DBfm, Scope,  "", File, historic, false).

    do_cmd(["generate", "files",  ScopeStr, SrcFolder, DestFolder]) :-
        Scope = tryToScope(ScopeStr, ["generate", "files",  ScopeStr, SrcFolder, DestFolder]),
        !,
        fileGenerator::generateFiles_dt(Scope, SrcFolder, DestFolder).

    do_cmd(["formatblob",ScopeStr, Type, File]) :-
        database_output_format_parse(Type, DBfm),
        Scope = tryToScope(ScopeStr, ["formatblob",ScopeStr, Type, File]),
        !,
        format_db_sql(DBfm, Scope, "", File, blob, false).

    do_cmd(["generate","constants7", StaffScopeStr, FN]) :-
        parse::generatorScope := tryToTerm(StaffScopeStr),
        constants_generate(FN),
        !.
    do_cmd(["generate","domains7",FN]) :-
        domains_generate(FN),
        !.


    do_cmd(["generate","code7",FN]) :- % Scope = staff
        code_generate(FN),
        !.
    do_cmd(["generate","csharp",FN]) :- % Scope = staff
        code_generate_csharp(FN),
        !.
    do_cmd(["generate","csharpdb",FN]) :- % Scope = staff
        code_generate_csharpdb(FN),
        !.

    do_cmd(["generate","tablefieldlist",FN]) :-
        code_generate_tablefieldlist(FN),
        !.


    do_cmd(["do",FileName]) :-
        file5x::write("\n"),
        file5x::openread(fileSelector::stdin,FILENAME),
        file5x::readdevice(fileSelector::stdin),
        do_script(),
        !,
        file5x::closefile(fileSelector::stdin),
        file5x::write("\n").

    do_cmd(["help"|L]) :-
        file5x::write("Legal commands:\n---------------\n\n"),
        help(L,StrL),
            writestrlist(StrL),
        fail.
    do_cmd(["help"]) :-
        file5x::write("Legal commands:\n---------------\n\n"),
        help(_,StrL),
            writestrlist(StrL),
        fail.
    do_cmd(["help"]) :-
        file5x::write("---------------\n\n"),
        !.

    do_cmd(["site",OldSite,Newsite]) :-
        InstChange = string::concat("Su",NewSite),
        crypt_string(crypt_super, legalChars_key_generation, OldSite,"", InstChange, CryptInstChange),
        !,
        file5x::write("\n",CryptInstChange,"\n---------------\n\n"),
        decrypt_string(crypt_super, legalChars_key_generation, OldSite,"",CryptInstChange, IC),
        file5x::write("IC=",IC),file5x::nl.

    do_cmd(["license",Site,"*",AttbrStr,StatusStr]) :-
        !,
        LicList = [Lic || license_nd(Lic,_)],
        List = string::concatList(LicList),
        do_cmd(["license",Site,List,AttbrStr,StatusStr]).
    do_cmd(["license",Site,LicStr,AttbrStr,StatusStr]) :-
        L = string::length(LicStr),
        L > 1,
        !,
        string5x::frontstr(1, LicStr, Lic1, LicRest),
        do_cmd(["license",Site,Lic1,AttbrStr,StatusStr]),
        do_cmd(["license",Site,LicRest,AttbrStr,StatusStr]).

    do_cmd(["license",Site,LicStr,AttbrStr,StatusStr]) :-
        LicenseChange = string::concatList(["Li",StatusStr,LicStr,AttbrStr]),
        crypt_string(crypt_super, legalChars_key_generation, Site,"", LicenseChange, CryptLicenseChange),
        !,
        license_str(LicStr, S),
        file5x::write(CryptLicenseChange," : ", S),
        decrypt_string(crypt_super, legalChars_key_generation, Site,"",CryptLicenseChange, LC),
        file5x::write("LC=",LC),file5x::nl.

    do_cmd(["crypttest",Key,Str1]) :-
        Str = list::getMember_nd([Str1,"","x","x","x","xx","xxx","y","S100","W100"]),
            crypt_string(crypt_super, legalChars_key_generation, Key,"", Str, CryptStr),
            file5x::write("\n\nString: ",Str),file5x::nl,
            file5x::write("Supercrypt: ",CryptStr,"\n"),file5x::nl,
            decrypt_string(crypt_super, legalChars_key_generation, Key,"",CryptStr, DeCryptStr),
            file5x::write("Superdecrypt: ",DeCryptStr,"\n"),
            Str=DeCryptStr,
            file5x::write("Super decrypt ok"),file5x::nl,
            file5x::write("---------------\n\n"),
        Str = "W100",
        !.
    do_cmd(["crypttest",Key,Str]) :-
        !,
        platformSupport5x::beep,
        file5x::write("\nError superdecrypting ",Str,", with ",Key,": Could not superdecrypt"),file5x::nl.
        do_cmd(["crypt",Key,Str]) :-
        crypt_string(crypt_super, legalChars_key_generation, Key,"", Str, CryptStr),
        file5x::write("\n\nString: ",Str),file5x::nl,
        file5x::write("Supercrypt: ",CryptStr,"\n"),file5x::nl,
        decrypt_string(crypt_super, legalChars_key_generation, Key,"",CryptStr, DeCryptStr),
        file5x::write("Superdecrypt: ",DeCryptStr,"\n"),
        Str=DeCryptStr,
        !,
        file5x::write("Super decrypt ok"),file5x::nl,
        file5x::write("---------------\n\n").
    do_cmd(["crypt",Key,Str]) :-
        !,
        platformSupport5x::beep,
        file5x::write("\nError superdecrypting ",Str,", with ",Key,": Could not superdecrypt"),file5x::nl.
    do_cmd(["decrypt",Key,CryptStr]) :-
        decrypt_string(crypt_super, legalChars_key_generation, Key,"", CryptStr, Str),
        file5x::write("\nSupercrypt: ",CryptStr,"\n"),file5x::nl,
        file5x::write("\nString: ",Str),file5x::nl,
        crypt_string(crypt_super, legalChars_key_generation, Key,"", Str, CryptStr0),
        file5x::write("Supercrypt: ",CryptStr0,"\n"),
        decrypt_string(crypt_super, legalChars_key_generation, Key,"", CryptStr0, Str2),
        Str = Str2,
        !,
        file5x::write("Super decrypt ok"),file5x::nl,
        file5x::write("---------------\n\n").
    do_cmd(["decrypt",Key1, Key2,CryptStr]) :-
        file5x::write("\ntry decrypt: ",Key1, ",",Key2,",", CryptStr,"\n"),file5x::nl,
        decrypt_string(crypt_super, legalChars_key_generation, Key1, Key2, CryptStr, Str),
        file5x::write("\nSupercrypt: ",CryptStr,"\n"),file5x::nl,
        file5x::write("\nString: ",Str),file5x::nl,
        crypt_string(crypt_super, legalChars_key_generation, Key1, Key2, Str, CryptStr0),
        file5x::write("Supercrypt: ",CryptStr0,"\n"),
        decrypt_string(crypt_super, legalChars_key_generation, Key1, Key2, CryptStr0, Str2),
        Str = Str2,
        !,
        file5x::write("Super decrypt ok"),file5x::nl,
        file5x::write("---------------\n\n").
    do_cmd(["decrypt",Key,Str]) :-
        !,
        platformSupport5x::beep,
        file5x::write("\nError supercrypting ",Str,", with ",Key,": Could not supercrypt"),file5x::nl.
    do_cmd(Line) :-
        platformSupport5x::beep,
        file5x::write("\nUnknown Command: ", Line, "\n\ntype help for a list\n").

clauses
  database_output_format_parse(Type, oracle_format) :-
    string::frontToken(Type,Token,_),
    string5x::frontstr(1,Token,StartStr,_),
    StartStrLower = string::toLowerCase(StartStr),
    StartStrLower = "o",
    !.
  database_output_format_parse(_, ms_sql_format).


  class predicates
    do_cmd_line : (string Command) determ.

clauses
    do_cmd_line(S) :-
        S1 = expandCommandline(S),
        tools::tokenlist_fast(S1, Tl),
        Tl1 = strval_list(Tl),
        % file5x::write("Doing ",S, "\n"),
        do_cmd(Tl1).
class predicates
    tryToScope:(string Scope, string* CommandLine) -> dbtools::scope determ.
clauses
    tryToScope(ScopeStr, _) = Scope :-
        Scope = tryToTerm(ScopeStr),
        !.
    tryToScope(_,CommandLine) = _ :-
        file5x::write("Error in scope: ", CommandLine, "\n\n"),
        fail.

clauses
    do_cmd_lines(S) :-
        Line = string::trim(list::getMember_nd(string::split_delimiter(S, "\n"))),
            not(Line = ""),
            not(do_cmd_line(Line)),
            !,
            file5x::write("ERROR in command line ", Line,"\nScript Stopped!!\n").
    do_cmd_lines(_).

  do_script() :-
          file5x::readln(Str),!,
            file5x::write("read: ",Str,"\n"),
          do_cmd_line(Str),
          do_script.


% AUX PREDICATES ==================================================================================

writestrlist([]).
writestrlist([H|T]) :- file5x::write(H,"\n"),writestrlist(T).


% STRINGS (TOKENS,EXPANSION) ======================================================================

clauses
    strval_list([H|T]) = [Hm|Tm] :-
        string::frontToken(H,QT,H1),
        list::isMember(QT, ["'", "\""]),
        L1 = string::length(H1),
        Len = L1-1,
        string5x::frontstr(Len,H1,Hm,_),
        !,
        Tm = strval_list(T).
    strval_list([H|T]) =[H|Tm]  :-
        !,
        Tm = strval_list(T).
    strval_list([]) = [].

clauses
    expandCommandline(Str) = Res :-
        string5x::searchchar(Str,'@',Pos), P1 = Pos-1,
        string5x::frontstr(P1,Str, S1,S2),
        string5x::frontchar(S2,'@',S3),
        string::frontToken(S3, Symb,S4),
        symbol(Symb,Val),
        !,
        S5 = expandCommandline(S4),
        Res = string::concat(S1, Val, S5).
    expandCommandline(S) =S.


end implement dump
