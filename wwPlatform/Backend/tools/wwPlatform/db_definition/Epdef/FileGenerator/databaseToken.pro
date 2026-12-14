implement databaseToken
    open core, commonToken


facts
    varSet : varSet := erroneous.
    databaseFormat : parse::database_output_format := erroneous.
    name : string := erroneous.

clauses
    extentedProperties() = makeExtentedProperties([], varSet).

clauses
    new(DatabaseFormat) :-
        databaseFormat := DatabaseFormat,
        name := database_output_format_str(DatabaseFormat),
        varSet := [tuple(vDatabasename, database_output_format_Str(DatabaseFormat))].

clauses
    replace(S) = doReplaceString(varSet, S).
    replaceFilename(S) = doReplaceFilenameString(fDatabase, strings::initCap(name), S).

    addVarSet(Set) :-
        varSet := list::append(varSet, Set).

 predicates
    database_output_format_str:(parse::database_output_format) -> string.

clauses
    database_output_format_Str(parse::oracle_format) = "Oracle" :-
        !.
    database_output_format_Str(_) = "MsSqlServer".

end implement databaseToken
