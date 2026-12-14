% Copyright PDC

namespace wwPlatform

implement objXRefMapWebService
    open core, json, methodContext

%=====================================================================================================
% Object Initialization
%=====================================================================================================
clauses
    init(Service) :-
        Service:setProc_name("objXrefMap_GetObjectMap", objXrefMap_GetObjectMap).

%=====================================================================================================
%METHOD: objXrefMap_GetObjectMap(objecttype:string, ObjIDs?:integer[]) : {}
%=====================================================================================================
class predicates
    objXrefMap_GetObjectMap : wwMethod.
clauses
    objXrefMap_GetObjectMap(Context, ArgMap) = o(JSONObjectResult) :-
        CurrentUser = Context:userId,
        ObjType = ArgMap:get_string("objecttype"),
        ObjIDs = if IDs = ArgMap:tryGet_array("ObjIDs") then [ math::floor(ID) || r(ID) in IDs ] else [] end if,
        ObjectMap = objXRefMap::getObjectMap(CurrentUser, ObjType, ObjIDs),
        List =
            [ o(O) ||
                tuple(ObjectType, ObjectTypeData) in ObjectMap,
                O = jsonObject::new(),
                List1 =
                    [ o(O1) ||
                        tuple(tuple(ObjName, _), ObjectNameData) in ObjectTypeData,
                        O1 = jsonObject::new(),
                        List2 =
                            [ o(O2) ||
                                tuple(Type, ID) in ObjectNameData,
                                O2 = jsonObject::new(),
                                O2:set_string(Type, ID)
                            ],
                        O1:set_array(ObjName, List2)
                    ],
                O:set_array(ObjectType, List1)
            ],
        JSONObjectResult = jsonObject::new(),
        JSONObjectResult:set_array("result", List).

end implement objXRefMapWebService
