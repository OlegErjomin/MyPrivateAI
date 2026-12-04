% Copyright (c) PDC A/S

namespace wwPlatform

class googleReCaptcha
    open core

predicates
    verify : (string APP_SECRET_KEY, string Token) -> tuple{boolean Suceeded, string Error}.

end class googleReCaptcha
