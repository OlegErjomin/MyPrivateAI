% Copyright (c) PDC A/S

namespace wwPlatform

class meta
    open core

predicates
    getMeta : (string Data) -> tuple{string HttpEquiv, string Content}*.

end class meta
