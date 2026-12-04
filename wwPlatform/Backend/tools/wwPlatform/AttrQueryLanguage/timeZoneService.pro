% Copyright PDC

namespace wwPlatform

implement timeZoneService
    open json, methodContext

%=====================================================================================================
% Init
%=====================================================================================================
clauses
    init(Service) :-
        Service:setProc_Name("timeZone_GetNames", timeZone_GetNames).

%=====================================================================================================
%METHOD: timeZone_GetNames() -> {name:string}*
%=====================================================================================================
class predicates
    timeZone_GetNames : wwMethod.
clauses
    timeZone_GetNames(_Context, _ArgMap) =
            a(
                [ o(JO) ||
                    Name in TZIANAListSorted,
                    JO = jsonObject::new(),
                    JO:set_string("name", Name)
                ]) :-
        L =
            [ N ||
                Name in timeZones::names,
                Names = timeZones::getIANATZNamesFromWindowsTZName(Name),
                N in Names
            ],
        L1 = list::removeDuplicates(L),
        TZIANAListSorted = list::sort(L1).

end implement timeZoneService
