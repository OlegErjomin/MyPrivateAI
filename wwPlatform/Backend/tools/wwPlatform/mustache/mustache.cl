%

namespace wwPlatform

class mustache
    open core

predicates
    instantiate : (string Template, tuple{string Key, string Substitution}* Params, string ErrorLocation = "") -> string Instantiated.

end class mustache
