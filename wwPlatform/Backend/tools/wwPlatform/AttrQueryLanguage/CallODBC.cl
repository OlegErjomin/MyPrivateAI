% Copyright PDC

namespace wwPlatform

class callODBC : callODBC

predicates
    reorderToLongFieldsLast : (T*, boolean* IsLongFieldList) -> T*.
    getInputParameterList : (core::tuple{string* NewAttributeList, json::jsonValue* NewValues, attribute::attributetype* NewTypes})
        -> core::value* ParameterList.

end class callODBC
