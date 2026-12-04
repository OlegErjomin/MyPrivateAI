% Copyright PDC

interface redirectBindingParser

properties
    response : string.

predicates
    %processAssertions:() -> mapM{string,string*} determ.
    processLogout : () -> mapM{string, string*} determ.

end interface redirectBindingParser
