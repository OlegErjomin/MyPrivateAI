class fieldToken : fieldToken
    open core


constructors
    new:(optional{parse::database_output_format},  string Tablename,  string Objectname,  dbtools::fieldDef).


predicates
    getExtendedProperties:(dbtools::fieldDef, string OptTable) -> string*.

end class fieldToken