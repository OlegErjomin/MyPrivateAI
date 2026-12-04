% Copyright PDC

namespace wwPlatform

implement resourceManagerWebService
    open core, dbUtils, json, methodContext

%=====================================================================================================
% Object Initialization
%=====================================================================================================
clauses
    init(Service) :-
        Service:setProc_name("resource_GetRootDir", resource_GetRootDir),
        Service:setProc_name("resource_GetDirContent", resource_GetDirContent),
        Service:setProc_name("resource_Get", resource_Get),
        Service:setProc_name("resource_GetData", resource_GetData),
        Service:setProc_name("resource_UploadData", resource_UploadData),
        Service:setProc_name("resource_Create", resource_Create),
        Service:setProc_name("resource_Delete", resource_Delete),
        Service:setProc_name("resource_Move", resource_Move),
        Service:setProc_name("resource_Copy", resource_Copy),
        Service:setProc_name("resource_Rename", resource_Rename).

%=====================================================================================================
%METHOD: resource_GetRootDir() : {dirid:integer}
%=====================================================================================================
class predicates
    resource_GetRootDir : wwMethod.
clauses
    resource_GetRootDir(Context, _ArgMap) = o(O) :-
        ODBCConnection = Context:odbcConnection,
        DirId = resourceManager::getRootDir(ODBCConnection),
        O = jsonObject::new(),
        O:set_integer("dirid", DirId).

%=====================================================================================================
%METHOD: resource_GetDirContent(dirid:integer) : {resid:string, name:string, mimetype:string, date:ISO8601dt, size:real, thumbnail:string}
%=====================================================================================================
class predicates
    resource_GetDirContent : wwMethod.
clauses
    resource_GetDirContent(Context, ArgMap) = a(List) :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        DirID = ArgMap:get_integer("dirid"),
        ResList = resourceManager::getDirContent(ODBCConnection, DirID, CurrentUser),
        List =
            [ o(Object) ||
                tuple(ResId, ResName, MimeType, TimeStamp, Length, ThumbnailUrl) in ResList,
                Object = jsonObject::new(),
                Object:set_string("resid", ResId),
                Object:set_string("name", ResName),
                Object:set_string("mimetype", MimeType),
                Object:set_string("date", iso8601::formatAsISO8601DateTime(TimeStamp)),
                Object:set_real("size", Length),
                Object:set_string("thumbnail", ThumbnailUrl)
            ].

%=====================================================================================================
%METHOD: resource_Get(resid: string)
%    -> {resid: string, dirid: integer, name: string, mimetype:string, date:ISO8601dt, size:real}
%=====================================================================================================
class predicates
    resource_Get : wwMethod.
    createJsonResource : (resourceManager::resource ResourceDescriptor) -> jsonObject.

clauses
    resource_Get(Context, ArgMap) = o(ResourceDescriptorJson) :-
        CurrentUser = Context:userId,
        ResID = ArgMap:get_string("resid"),
        ResourceDescriptor = resourceManager::get(Context:odbcConnection, ResID, CurrentUser),
        ResourceDescriptorJson = createJsonResource(ResourceDescriptor).

    createJsonResource(resourceManager::resource(ResId, DirId, Name, MimeType, TimeStamp, Length)) = O :-
        O = jsonObject::new(),
        O:set_string("resid", ResId),
        O:set_integer("dirid", DirId),
        O:set_string("name", Name),
        O:set_string("mimetype", MimeType),
        %T = time::new(TimeStamp),
        O:set_string("date", iso8601::formatAsISO8601DateTime(TimeStamp)),
        O:set_real("size", Length).

%=====================================================================================================
%METHOD: resource_GetData(resid:string) -> { mimeType: string, data: string }
% data returned as base64 string
%=====================================================================================================
class predicates
    resource_GetData : wwMethod.
clauses
    resource_GetData(Context, ArgMap) = o(Result) :-
        CurrentUser = Context:userId,
        ResId = ArgMap:get_string("resid"),
        tuple(MimeType, Data) = resourceManager::getData(Context:odbcConnection, ResId, CurrentUser),
        Result = jsonObject::new(),
        Result:set_string("mimetype", MimeType),
        Result:set_string("data", cryptography::base64_encode(Data)).

%=====================================================================================================
%METHOD: resource_UploadData(resid:string, mimeType: string, data: string)
% data is represented as base64 string
%=====================================================================================================
class predicates
    resource_UploadData : wwMethod.
clauses
    resource_UploadData(Context, ArgMap) = n :-
        CurrentUser = Context:userId,
        ResId = ArgMap:get_string("resid"),
        MimeType = ArgMap:get_string("mimetype"),
        DataUriData = ArgMap:get_string("data"),
        tuple(_, Data) = parseDataUri(DataUriData),
        ODBCConnection = Context:odbcConnection,
        appPermissions::checkPermission(ODBCConnection, CurrentUser, appPermissions::permission_EditResources),
        resourceManager::resource(_, _, Name, _, _, _) = resourceManager::get(ODBCConnection, ResId, CurrentUser),
        transaction(ODBCConnection, {  :- resourceManager::updateData(ODBCConnection, Name, ResId, CurrentUser, MimeType, Data) }).

constants
    dataUriRegEx : string = @"data\:([^\;]+)\;([^\,]+),(.+)".

class predicates
    parseDataURI : (string Code) -> tuple{string MIME, binary Data}.
clauses
    parseDataURI(Code) = tuple(MIME, Data) :-
        if regEx::matchFirst(dataUriRegEx, Code, true, _FoundPos, _FoundLen, List) and List = [_, MIME, _Encoding, DataB64] then
            Data = cryptography::base64_decode(DataB64)
        else
            serviceException::frontendError("Wrong data format")
        end if.

%=====================================================================================================
%METHOD: resource_Create(dirid: integer, name: string)
%    -> {resid: string, dirid: integer, name: string, mimetype:string, date:ISO8601dt, size:real}
%=====================================================================================================
class predicates
    resource_Create : wwMethod.
clauses
    resource_Create(Context, ArgMap) = o(ResourceDescriptorJson) :-
        CurrentUser = Context:userId,
        DirId = ArgMap:get_integer("dirid"),
        Name = ArgMap:get_string("name"),
        ODBCConnection = Context:odbcConnection,
        appPermissions::checkPermission(ODBCConnection, CurrentUser, appPermissions::permission_EditResources),
        ResourceDescriptor = transactionFunc(ODBCConnection, {  = resourceManager::create(ODBCConnection, DirId, Name, CurrentUser) }),
        ResourceDescriptorJson = createJsonResource(ResourceDescriptor).

%=====================================================================================================
%METHOD: resource_Delete(resid: string)
%=====================================================================================================
class predicates
    resource_Delete : wwMethod.
clauses
    resource_Delete(Context, ArgMap) = n :-
        CurrentUser = Context:userId,
        ResId = ArgMap:get_string("resid"),
        ODBCConnection = Context:odbcConnection,
        appPermissions::checkPermission(ODBCConnection, CurrentUser, appPermissions::permission_EditResources),
        transaction(ODBCConnection, {  :- resourceManager::delete(ODBCConnection, ResId, CurrentUser) }).

%=====================================================================================================
%METHOD: resource_Move(resid: string, dirid: integer)
%=====================================================================================================
class predicates
    resource_Move : wwMethod.
clauses
    resource_Move(Context, ArgMap) = n :-
        CurrentUser = Context:userId,
        ResId = ArgMap:get_string("resid"),
        NewDir = ArgMap:get_integer("dirid"),
        ODBCConnection = Context:odbcConnection,
        appPermissions::checkPermission(ODBCConnection, CurrentUser, appPermissions::permission_EditResources),
        transaction(ODBCConnection, {  :- resourceManager::move(ODBCConnection, ResId, NewDir, CurrentUser) }).

%=====================================================================================================
%METHOD: resource_Copy(resid: string, dirid: integer)
%=====================================================================================================
class predicates
    resource_Copy : wwMethod.
clauses
    resource_Copy(Context, ArgMap) = n :-
        CurrentUser = Context:userId,
        ResId = ArgMap:get_string("resid"),
        NewDir = ArgMap:get_integer("dirid"),
        ODBCConnection = Context:odbcConnection,
        appPermissions::checkPermission(ODBCConnection, CurrentUser, appPermissions::permission_EditResources),
        transaction(ODBCConnection, {  :- resourceManager::copy(ODBCConnection, ResId, NewDir, CurrentUser) }).

%=====================================================================================================
%METHOD: resource_Rename(resid: string, name: string)
%=====================================================================================================
class predicates
    resource_Rename : wwMethod.
clauses
    resource_Rename(Context, ArgMap) = n :-
        CurrentUser = Context:userId,
        ResId = ArgMap:get_string("resid"),
        Name = ArgMap:get_string("name"),
        ODBCConnection = Context:odbcConnection,
        appPermissions::checkPermission(ODBCConnection, CurrentUser, appPermissions::permission_EditResources),
        transaction(ODBCConnection, {  :- resourceManager::rename(ODBCConnection, ResId, CurrentUser, Name) }).

end implement resourceManagerWebService
