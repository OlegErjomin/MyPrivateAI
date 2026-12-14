implement enumFieldToken
    open core,  commonToken


 facts
    varSet : varSet := erroneous.
    name : string := erroneous.

clauses
    extentedProperties() = makeExtentedProperties([], varSet).

clauses
    new(dbtools::ee(Functor, DiscreteValue, LanguageKey, _, Comment, _)) :-
        name := Functor,
        varSet := [
                tuple(vENUMFIELDNAME, Functor),
                tuple(vENUMFIELDNAMEVALUE, toString(DiscreteValue)),
                tuple(vENUMFIELDTEXT, LanguageKey),
                tuple(vENUMFIELDCOMMENT, Comment)].

clauses
    replace(S) = doReplaceString(varSet, S).
    replaceFilename(S) = S.
    addVarSet(Set) :-
        varSet := list::append(varSet, Set).

end implement enumFieldToken
