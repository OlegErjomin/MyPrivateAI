% Copyright PDC

namespace wwPlatform

interface imageStorage
    open core

predicates
    update : (string Name, string Kind, string MIME, binary Data, integer CurrentUser).
    delete : (string Name, string Kind).
    rename : (string OldName, string Kind, string NewName, integer CurrentUser).
    getAll : (string Kind) -> string* NameList.
    get : (string Name, string Kind) -> tuple{string MIME, binary Data}.

end interface imageStorage
