implement staffrel
    open core

% These clauses are maintained automatically, do not update them manually.  by
    getEnum_nd(DomainName,_,_, _,_,_) :-
        exception::raise_error("Enumeration name unknown! ",DomainName).


clauses
    toTermOptInteger_OptEnumDomain(EnumName, OptStr) = _ :-
       exception::raise_error("Enum doesnt have conversion: ", EnumName, " : ", OptStr).


clauses
    toStrOptInteger_OptEnumDomain(EnumName, OptInteger) = _ :-
       exception::raise_error("Enum doesnt have conversion: ", EnumName, " : ", OptInteger).


% optional enum
class facts
    optional_enum_fact:(string Domain, string Enum).

clauses

clauses
    optional_enum_nd(Domain, Enum) :-
        optional_enum_fact(Domain, Enum).

clauses

clauses


end implement staffrel
