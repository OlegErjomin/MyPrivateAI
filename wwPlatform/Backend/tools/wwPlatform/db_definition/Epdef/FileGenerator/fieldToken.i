interface fieldToken supports iToken
    open core

constants
    vtList : val::valueType* = [val::integers, val::strings, val::binaries, val::reals, val::datetime,val::pointer].
    vList : string* = ["int", "str", "bin", "real", "localTime", "pointer"].
    vTypenameList : string* = ["Integer", "String",  "Binary", "Real", "LocalTimeValue", "*pointer*"].

 properties
    fieldProperties: string* (o).

end interface fieldToken