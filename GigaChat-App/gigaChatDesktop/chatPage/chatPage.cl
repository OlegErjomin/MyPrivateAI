% Copyright (c) 2026 BestProlog

class chatPage
    open core

predicates
    html : () -> string Html.
    % @short The chat page as one HTML document: ui\index.html with the style sheet and the scripts
    % it refers to inlined. The files are embedded in the executable when it is built (see
    % chatPage.pro), the program needs no ui folder at run time.
    % @end

end class chatPage
