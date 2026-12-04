/*****************************************************************************

                        Copyright ©

******************************************************************************/

interface generator
    open core

domains
    line = tuple{string Line, integer Linenumber}.
    loop_arg = group_;  virtualobject_;object_; table_;  localtable_; slice_;slicefield_;allField_; field_; property_; virtualfield_;reference_;referenceelement_;enum_ ;enumelement_;index_;pkindex_;indexfield_.
    filedom =
        line(line);
        linelist(filedom*);
        ifelse(loop_arg ObjectType, integer LinenoIf, string Constraint, fileDom If ,fileDom Else);
        loop(loop_arg, string Constraint, string Delim, filedom, integer Lineno).

properties
    sys : systemToken.
    db : optional{databaseToken}.
    grp : optional{groupToken}.
    obj : optional{objectToken}.
    reference:optional{referenceToken}.
    referenceFieldPair :optional{referenceFieldPairToken}.
    field:optional{fieldToken}.
    pp:optional{ppToken}.
    slice:optional{sliceToken}.
    enum:optional{enumToken}.
    enumfield:optional{enumFieldToken}.
    index:optional{indexToken}.
    indexfield:optional{indexFieldToken}.


    src : string(o).
    dest : string(o).
    destfolder : string(o).

    out : outputStream_string(o).

predicates
    generate:().
predicates
    generate:(filedom).

end interface generator