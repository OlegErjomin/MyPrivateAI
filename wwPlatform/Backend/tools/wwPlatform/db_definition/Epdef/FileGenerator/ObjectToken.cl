class objectToken : objectToken
    open core

constructors
    new:(string ObjectName, string Responsible, string TableName, dbtools::tablereference*References, string* TableProperties,  dbtools::timeDimension, parse::perspectiveSlice* SliceFIeldListlIst, parse::prologProperty*, dbtools::fieldDef_list, dbtools::fieldDef_list VirtualFieldDefList).
    newVirtualObject:(string ObjectName, string Responsible, dbtools::tablereference*References, string* ObjectProperties, dbtools::timeDimension, parse::prologProperty*, dbtools::fieldDef_list FDL, dbtools::fieldDef_list VFDL).
end class objectToken