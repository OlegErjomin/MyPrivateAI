% Copyright PDC

namespace wwPlatform

implement renameWorkspaces
    open core

class facts - renames
    e : (string OldEntityName, string NewEntityName, tuple{string OldAttrName, string NewAttrName}*).

clauses
    getRenameRules() = RenameRules :-
        file::consult("dd.dat", renames),
        RenameRules = mapM_redBlack::new(),
        foreach e(N1, N2, N3) do
            RenameRules:set(N1, tuple(N2, N3))
        end foreach.

end implement renameWorkspaces
