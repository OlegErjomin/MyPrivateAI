% Copyright PDC

namespace wwPlatform

implement imageWebService
    open core, json, methodContext

%=====================================================================================================
% Object Initialization
%=====================================================================================================
class facts
    imageStorage : imageStorage := erroneous.

clauses
    init(Service, ImageStorage) :-
        imageStorage := ImageStorage,
        Service:setProc_name("image_Upload", image_Upload),
        Service:setProc_name("image_Delete", image_Delete),
        Service:setProc_name("image_Rename", image_Rename),
        Service:setProc_name("image_GetAllNames", image_GetAllNames).

%=====================================================================================================
%METHOD: image_Upload(Name:String, Kind:String, Image:String)  // Name has no extension!
%=====================================================================================================
class predicates
    image_Upload : wwMethod.
clauses
    image_Upload(Context, ArgMap) = n :-
        %ODBCConnection = Context:odbcConnection,
        Name = ArgMap:get_string("Name"),
        Kind = ArgMap:get_string("Kind"),
        Image = ArgMap:get_string("Image"),
        tuple(MIME, Data) = parseDataURI(Image),
        imageStorage:update(Name, Kind, MIME, Data, Context:userID).

constants
    dataUriRegEx : string = @"data\:([^\;]+)\;([^\,]+),(.+)".

class predicates
    parseDataURI : (string Code) -> tuple{string MIME, binary Data}.
clauses
    parseDataURI(Code) = tuple(MIME, Data) :-
        if regEx::matchFirst(dataUriRegEx, Code, true, _FoundPos, _FoundLen, List) and List = [_, MIME, _Encoding, DataB64] then
            Data = cryptography::base64_decode(DataB64)
        else
            serviceException::frontendError("Wrong image format")
        end if.

%=====================================================================================================
%METHOD: image_Delete(Name:String, Kind:String)  // Name has no extension!
%=====================================================================================================
class predicates
    image_Delete : wwMethod.
clauses
    image_Delete(_Context, ArgMap) = n :-
        %ODBCConnection = Context:odbcConnection,
        Name = ArgMap:get_string("Name"),
        Kind = ArgMap:get_string("Kind"),
        imageStorage:delete(Name, Kind).

%=====================================================================================================
%METHOD: image_Rename(OldName:String, Kind:String, NewName String) // Names has no extension!
%=====================================================================================================
class predicates
    image_Rename : wwMethod.
clauses
    image_Rename(Context, ArgMap) = n :-
        %ODBCConnection = Context:odbcConnection,
        OldName = ArgMap:get_string("OldName"),
        NewName = ArgMap:get_string("NewName"),
        Kind = ArgMap:get_string("Kind"),
        imageStorage:rename(OldName, Kind, NewName, Context:userID).

%=====================================================================================================
%METHOD: image_GetAll( Kind:String)->Name:String[]
%=====================================================================================================
class predicates
    image_GetAllNames : wwMethod.
clauses
    image_GetAllNames(_Context, ArgMap) = a(JSONNameList) :-
        %ODBCConnection = Context:odbcConnection,
        Kind = ArgMap:get_string("Kind"),
        NameList = imageStorage:getAll(Kind),
        JSONNameList = [ s(S) || S in NameList ].

end implement imageWebService
