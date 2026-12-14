% Copyright PDC

namespace wwPlatform

implement menu
    open core, json, appSettings, pfc\log

class facts
    defaultMenuItems : jsonValue* := erroneous.
    menuObjectSave : jsonObject := erroneous.
    menuCache : mapM{integer User, jsonValue JSONMenu} := mapM_redBlack_cas::new().
    menus : mapM{integer GroupId, jsonValue* JSONMenu} := mapM_redBlack_cas::new().
    userstore : userstore := erroneous.

%=====================================================================================================
% Init
%=====================================================================================================
clauses
    init(ODBCConnection, UserStore) :-
        userstore := UserStore,
        log::write(log::debug, "Init Menu"),
        appSettings::register(ODBCConnection,
            [
                setting("custommenu/orientation",
                    multiField([select([optlist("values", ["Vertical", "Horizontal"]), optlist("display", ["Vertical", "Horizontal"])])],
                        [layout("menuorientation", "Menu Orientation", appSettings::null)], @!{"menuorientation":"Vertical"}!, menu::validateAndApply),
                    layout("menu", "Menu", help(appSettings::null, "Whether the main menu runs down the left side or across the top of the window."))),
                setting("custommenu/usetabs", bool([default(true)]),
                    layout("menu", "Menu",
                        help(onelineelem("Open workspaces in tabs"),
                            "On: opening a workspace adds a tab, so several stay open at once. Off: each workspace replaces the previous one."))),
                setting("custommenu/default", customMenu([default(@<{"menu":[
                    {"type":"favorites","id":1,"name":"Favorites","parent":null,"level":0},
                    {"type":"recent","id":2,"name":"Recent","parent":null,"level":0},
                    {"type":"myFolder","id":3,"name":"My Folder","parent":null,"level":0}]}>),
                            apply(applyMenu)
                        ]),
                    layout("menu", "Menu",
                        help(appSettings::null,
                            "The menu every user starts with - which of Favorites, Recent and My Folder appear, and in what order. Users can still personalise their own menu afterwards.")))
            ]),
        tableDispatcher::addListener(ODBCConnection, ww_dataModelConstants::systable_wwUsers, clearCache),
        tableDispatcher::addListener(ODBCConnection, ww_dataModelConstants::systable_wwDirPermissions, clearCache),
        tableDispatcher::addListener(ODBCConnection, ww_dataModelConstants::systable_wwUserGroups, clearCache),
        tableDispatcher::addListener(ODBCConnection, ww_dataModelConstants::systable_wwWorkspaces, clearCache),
        tableDispatcher::addListener(ODBCConnection, ww_dataModelConstants::systable_wwDirTree, clearCache),
        dirManager::addDeleteListener(onDeleteDir),
        wsManager::addDeleteListener(onDeleteWS),
        UserStore:addUserDeleteListener(onUserDelete),
        UserStore:addUserGroupDeleteListener(onUserGroupChange),
        UserStore:addUserGroupUpdateListener(onUserGroupChange).

class predicates
    validateAndApply : (string Config, boolean IsService) -> optional{string ErrorMesage}.
clauses
    validateAndApply(_Config, _IsService) = none.

%=====================================================================================================
% Listeners
%=====================================================================================================
class predicates
    clearCache : (odbcConnection).
clauses
    clearCache(_) :-
        menuCache:clear().

class predicates
    onDeleteDir : dirManager::listner.
clauses
    onDeleteDir(_, _) :-
        menuCache:clear().

class predicates
    onDeleteWS : (odbcConnection, integer WSID).
clauses
    onDeleteWS(_, _) :-
        menuCache:clear().

class predicates
    onUserDelete : (odbcConnection, integer UserID, integer CurrentUser).
clauses
    onUserDelete(_, UserID, _) :-
        menuCache:removeKey(UserID).

class predicates
    onUserGroupChange : (odbcConnection, integer UserID).
clauses
    onUserGroupChange(_, _) :-
        menuCache:clear().

%=====================================================================================================
% Apply menu
%=====================================================================================================
class predicates
    applyMenu : (odbcConnection, string Arg).
clauses
    applyMenu(ODBCConnection, Arg) :-
        o(Menu) == json::fromString(Arg),
        menuObjectSave := Menu,
        defaultMenuItems := Menu:get_array("menu"),
        menus:set(-1, defaultMenuItems),
        if NamedMenus = Menu:tryGet_array("namedMenus") then
            foreach o(NamedMenu) in NamedMenus do
                GroupId = NamedMenu:get_integer("groupID"),
                menus:set(GroupId, NamedMenu:get_array("menu"))
            end foreach
        end if,
        clearCache(ODBCConnection).

%=====================================================================================================
% Get custom menu
% We just return a flat array with references to parents
%=====================================================================================================
clauses
    getCustomMenu(ODBCConnection, UserID) = o(Menu) :-
        if o(Menu) = menuCache:tryGet(UserID) then
        else
            GroupFullList = userstore:getGroupsWhereMemberBelongs(ODBCConnection, UserID),
            Groups =
                [ X ||
                    X in GroupFullList,
                    X <> userStore::group_everyone,
                    X <> userStore::group_administrators,
                    _ = menus:tryGet(X)
                ],
            if Groups <> [] then
                Groups == [H | _],
                Group = H
            elseif userStore::group_administrators in GroupFullList then
                Group = userStore::group_administrators
            else
                Group = -1
            end if,
            if MenuItems = menus:tryGet(Group) then
            else
                MenuItems = menus:get(-1)
            end if,
            PermittedMenuItems =
                [ o(MenuItem) ||
                    o(MenuItem) in MenuItems,
                    Type = MenuItem:get_string("type"),
                    if Type in ["dirBrowser", "folderws", "ws"] then
                        RefID = MenuItem:get_integer("refId"),
                        dbUtils::transactionDeterm(ODBCConnection,
                            {  :-
                                if "ws" = Type then
                                    wsManager::doesExist(ODBCConnection, RefID),
                                    DirID = wsManager::getDir(ODBCConnection, RefID)
                                else
                                    DirID = RefID
                                end if,
                                dirManager::doesExist(ODBCConnection, DirID),
                                Permissions = dirPermissions::getForUser(ODBCConnection, DirID, UserID),
                                0 >< dirPermissions::permission_ViewFolder ** Permissions
                            })
                    elseif Type = "myFolder" then
                        if not(appPermissions::hasPermission(ODBCConnection, UserID, appPermissions::permission_ShowMyOwn)) then
                            fail
                        else
                            DirId = wsHomeDir::get(ODBCConnection, UserID),
                            DirId <> -1
                        end if
                    elseif Type = "recent" then
                        if not(appPermissions::hasPermission(ODBCConnection, UserID, appPermissions::permission_ShowRecent)) then
                            fail
                        end if
                    elseif Type = "favorites" then
                        if not(appPermissions::hasPermission(ODBCConnection, UserID, appPermissions::permission_ShowFavourites)) then
                            fail
                        end if
                    end if
                ],
            % Exclude empty submenus
            VisibleMenuItems =
                [ o(MenuItem) ||
                    o(MenuItem) in PermittedMenuItems,
                    isNotEmptySubFolder(MenuItem, PermittedMenuItems)
                ],
            Menu = jsonObject::new(),
            Menu:set_boolean("expandMenuOnMouseOver", menuObjectSave:get_boolean_default("expandMenuOnMouseOver")),
            Menu:set_boolean("hideMenuItemIcons", menuObjectSave:get_boolean_default("hideMenuItemIcons")),
            Menu:set_integer("treeMode", menuObjectSave:get_integer_default("treeMode", 0)),
            Menu:set_array("menu", VisibleMenuItems),
            menuCache:set(UserID, o(Menu))
        end if.

class predicates
    isNotEmptySubFolder : (jsonObject ParentFolder, jsonValue* MenuItems) determ.
clauses
    isNotEmptySubFolder(MenuItem, MenuItems) :-
        "submenu" >< MenuItem:get_string("type"),
        !
        or
        Parent = MenuItem:get_integer("id"),
        ListOfChilds =
            [ Child ||
                o(Item) in MenuItems,
                not(Item:isNull("parent")),
                Child = Item:get_integer("parent"),
                Child = Parent,
                isNotEmptySubFolder(Item, MenuItems)
            ],
        ListOfChilds <> [],
        !.

end implement menu
