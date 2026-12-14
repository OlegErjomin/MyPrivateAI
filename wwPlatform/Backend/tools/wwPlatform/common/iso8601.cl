% Copyright PDC

namespace wwPlatform

class iso8601
    open core

predicates
    tryGetFromISO8601Date : (string Input, integer Year [out], integer Month [out], integer Day [out]) determ.
    tryGetFromISO8601Time : (string Input, integer Hour [out], integer Minute [out], real SecsInReal [out]) determ.
    tryGetFromISO8601DateTime : (string) -> gmttimevalue determ.

predicates
    getFromISO8601Date : (string Input, integer Year [out], integer Month [out], integer Day [out]).
    getFromISO8601Time : (string Input, integer Hour [out], integer Minute [out], real SecsInReal [out]).
    getFromISO8601DateTime : (string) -> gmttimevalue.

predicates
    formatAsISO8601DateTime : (gmttimevalue) -> string ISO8601Format.

predicates
    tryParseDate : (string Input, integer Year [out], integer Month [out], integer Day [out], string Rest [out]) determ.
    tryParseTime : (string Input, integer Hours [out], integer Minutes [out], real Seconds [out], string Rest [out]) determ.

end class iso8601
