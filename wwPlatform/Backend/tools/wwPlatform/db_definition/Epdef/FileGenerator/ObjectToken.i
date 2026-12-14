interface objectToken supports  iToken
    open core
properties
    references : dbtools::tablereference*(o).
    fdl: dbtools::fieldDef_list(o).
    realSliceList: parse::perspectiveSlice* (o).
    virtualFdl: dbtools::fieldDef_list(o).
    ppl: parse::prologProperty*(o).
    tableName: string(o).
    tableProperties: string*(o).

end interface objectToken