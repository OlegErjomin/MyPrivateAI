% Copyright PDC

namespace wwPlatform

implement diagnosticsWebService
    open core, json, methodContext

%=====================================================================================================
% Object Initialization
%=====================================================================================================
clauses
    init(Service) :-
        Service:setProc_name("diag_Check", diag_Check),
        Service:setProc_Name("diag_Ping", diag_Ping).

%=====================================================================================================
% Cache operations
%=====================================================================================================
class facts
    registeredMissingFiles : mapM{string FileName, gmtTimeValue Time} := mapM_redBlack_cas::new().

clauses
    addMissingFile(FileName) :-
        registeredMissingFiles:set(FileName, performanceCounter::getTick()).

clauses
    checkRemoveMissingFile(FileName) :-
        registeredMissingFiles:removeKey(FileName).

%=====================================================================================================
%METHOD: diag_Check() : string
%=====================================================================================================
class predicates
    diag_Check : wwMethod.
clauses
    diag_Check(_Context, _ArgMap) = s(Data) :-
        TL =
            [ T ||
                Now = performanceCounter::getTick(),
                T = registeredMissingFiles:getValue_nd(),
                Now - T < 90000
            ],
        if TL = [] then
            Data = "Success",
            registeredMissingFiles:clear()
        else
            Data = "Some requested files could not be found. Check Event Log"
        end if.

%=====================================================================================================
%METHOD: diag_Ping()   For testing Roundtrip performance
%=====================================================================================================
class predicates
    diag_Ping : wwMethod.
clauses
    diag_Ping(_, _) = n.

end implement diagnosticsWebService
