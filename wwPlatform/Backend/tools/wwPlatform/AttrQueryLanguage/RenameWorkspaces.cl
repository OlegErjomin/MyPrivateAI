% Copyright PDC

namespace wwPlatform

class renameWorkspaces
    open core

predicates
    getRenameRules : () -> mapM{string OldEntityName, tuple{string NewEntityName, tuple{string OldAttr, string NewAttr}*}}.

end class reNameWorkspaces
