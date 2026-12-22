% Copyright (c) 2026 BestProlog

implement chatPage
    open core

constants
    % the tags of ui\index.html that load the other files of ui; index.html stays a complete page
    % that can be opened in a browser, the program gets one document with the files inlined
    stylesheetTag : string = "<link rel=\"stylesheet\" href=\"app.css\">".
    libraryTag : string = "<script src=\"markdown-it.min.js\"></script>".
    scriptTag : string = "<script src=\"app.js\"></script>".

clauses
    html() = Html :-
        Html0 = string8::fromUtf8_binary(#bininclude(@"chatPage\ui\index.html")),
        Html1 = inline(Html0, stylesheetTag, "style", string8::fromUtf8_binary(#bininclude(@"chatPage\ui\app.css"))),
        Html2 = inline(Html1, libraryTag, "script", string8::fromUtf8_binary(#bininclude(@"chatPage\ui\markdown-it.min.js"))),
        Html = inline(Html2, scriptTag, "script", string8::fromUtf8_binary(#bininclude(@"chatPage\ui\app.js"))).

class predicates
    inline : (string Document, string Tag, string Element, string Text) -> string Document.
    % replaces the one `Tag` of `Document`, which loads a file next to it, by an element that carries
    % the file's `Text`. A document that lost the tag is a programming error: it must not pass silently
clauses
    inline(Document, Tag, Element, Text) = Inlined :-
        Inlined = string::replaceAll(Document, Tag,
            string::concat("<", Element, ">", Text, string::concat("</", Element, ">")), string::caseSensitive, Replaced),
        if 1 <> Replaced then
            exception::raise_definiteUser(
                string::format("chatPage: ui\\index.html contains the tag % % times, once is needed", Tag, Replaced))
        end if.

end implement chatPage
