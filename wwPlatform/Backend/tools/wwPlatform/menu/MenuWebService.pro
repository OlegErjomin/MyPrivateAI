% Copyright PDC

namespace wwPlatform

implement menuWebService
    open methodContext

%=====================================================================================================
% Object Initialization
%=====================================================================================================
clauses
    init(Service) :-
        Service:setProc_Name("menu_GetCustomMenu", menu_GetCustomMenu).

%=====================================================================================================
%METHOD: menu_GetCustomMenu() -> {menu:{id:integer,  parent:integer,  name:string , type:string, level:integer, refId:integer}
%=====================================================================================================
class predicates
    menu_GetCustomMenu : wwMethod.
clauses
    menu_GetCustomMenu(Context, _ArgMap) = Menu :-
        CurrentUser = Context:userID,
        ODBCConnection = Context:odbcConnection,
        appPermissions::checkPermission(ODBCConnection, CurrentUser, appPermissions::permission_ShowMenu),
        Menu = menu::getCustomMenu(Context:odbcConnection, CurrentUser).

end implement menuWebService
