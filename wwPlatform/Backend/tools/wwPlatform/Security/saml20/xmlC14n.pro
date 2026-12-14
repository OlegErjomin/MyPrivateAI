% Copyright PDC
%
% Exclusive XML canonicalization (http://www.w3.org/TR/xml-exc-c14n/)
%

implement xmlC14n
    open core, pfc\web\xmlSupport2\xmlSupport

domains
    nsdecl = ns(string Prefix, string NamespaceURI).

facts
    accum : outputStream_string := erroneous.
    inclusiveNamespaces : string* := [].
    doc : iXMLDOMDocument := erroneous.

clauses
    new(Document) :-
        accum := outputStream_string::new(),
        doc := Document.

    loadXML(Document) :-
        if Doc = tryLoadXML(Document) then
            new(Doc)
        else
            exception::raise_error("Can't load XML document")
        end if.

clauses
    transform() = Transformed :-
        loopThroughNodes(doc, [], ""),
        Transformed = accum:getString().

    transform8() = string8::toUtf8(transform()).

predicates
    loopThroughNodes : (iXMLDOMNode Node, nsdecl* PrefixesInScope, string DefaultNameSpace).
clauses
    loopThroughNodes(Node, PrefixesInScope, DefaultNameSpace) :-
        foreach ChildNode = getChild_nd(Node) do
            if "xml" = ChildNode:nodeName then
            elseif "#text" = ChildNode:nodeName then
                accum:write(ChildNode:text)
            else
                accum:write("<"),
                accum:write(ChildNode:nodeName),
                tuple(NSLocal, NewPrefixesInScope, NewDefaultNameSpace) = renderNameSpaces(ChildNode, PrefixesInScope, DefaultNameSpace),
                Attributes = renderAttributes(ChildNode),
                accum:write(NSLocal),
                accum:write(Attributes),
                accum:write(">"),
                loopThroughNodes(ChildNode, NewPrefixesInScope, NewDefaultNameSpace),
                accum:write("</"),
                accum:write(ChildNode:nodeName),
                accum:write(">")
            end if
        end foreach.

predicates
    renderNamespaces : (iXMLDOMNode Node, nsdecl* PrefixesInScope, string DefaultNamespace)
        -> tuple{string NSLocal, nsdecl* NewPrefixesInScope, string NewDefaultNameSpace}.

class predicates
    renderAttributes : (iXMLDOMNode Node) -> string Attributes.
    formatAttributes : (iXMLDOMNode* Nodes, string Buff) -> string.
    formatNamespaces : (nsdecl* Namespaces, string Buff) -> string.

clauses
    % See sample algorithm in https://github.com/deoxxa/xml-c14n/blob/master/lib/algorithm/exclusive-canonicalisation.js
    renderNamespaces(Node, PrefixesInScope, DefaultNamespace) = tuple(NSLocal, NewPrefixesInScope, NewDefaultNamespace) :-
        CurrentNamespace = Node:namespaceURI,
        NewPrefixesInScopeM = varM{nsdecl*}::new(PrefixesInScope),
        NewDefaultNamespaceM = varM{string}::new(DefaultNamespace),
        NsListToRenderM = varM{nsdecl*}::new([]),
        % reduce namespaces
        if string::length(Node:prefix) > 0 then
            FilteredPrefixes = list::filter(PrefixesInScope, { (ns(Prefix, _NsURI)) :- Prefix = Node:prefix }),
            if FilteredPrefixes = [FoundPrefix | RestPrefixes] then
                FoundPrefix = ns(_FoundPrefixNS, FoundPrefixURI),
                if not(FoundPrefixURI = Node:namespaceURI) then
                    RestPrefixes2 = list::filter(RestPrefixes, { (ns(ElemPrefix, _)) :- ElemPrefix <> Node:prefix }),
                    NotFoundPrefixes = true,
                    NewPrefixesInScopeM:value := RestPrefixes2
                else
                    NotFoundPrefixes = false,
                    NewPrefixesInScopeM:value := FilteredPrefixes
                end if
            else
                NotFoundPrefixes = true
            end if,
            if NotFoundPrefixes = true then
                NsListToRenderM:value := [ns(Node:prefix, Node:namespaceURI)],
                NewPrefixesInScopeM:value := [ns(Node:prefix, Node:namespaceURI) | NewPrefixesInScopeM:value]
            end if
        elseif not(DefaultNamespace = CurrentNamespace) then
            NewDefaultNamespaceM:value := CurrentNamespace,
            NsListToRenderM:value := [ns("", NewDefaultNamespaceM:value)]
        end if,
        % loop through attributes
        foreach Idx = std::iterate(Node:attributes:length) do
            Attr = Node:attributes:get_Item(Idx),
            if string::length(Attr:prefix) > 0 and not(Attr:prefix = "xmlns") then
                FilteredPrefixesA = list::filter(NewPrefixesInScopeM:value, { (ns(ElemPrefix, _)) :- ElemPrefix = Attr:prefix }),
                % remove found prefixes
                if [FoundPrefixA | RestPrefixA] = FilteredPrefixesA and FoundPrefixA = ns(_NS_A, NsURI_A) and not(NsURI_A = Attr:namespaceURI) then
                    FilteredPrefixesA_2 = list::filter(RestPrefixA, { (ns(ElemPrefix, _)) :- ElemPrefix <> Attr:prefix }),
                    NewPrefixesInScopeM:value := FilteredPrefixesA_2
                else
                    NewPrefixesInScopeM:value := FilteredPrefixesA
                end if,
                NotFoundPrefix_A = true
            else
                NotFoundPrefix_A = false
            end if,
            if NotFoundPrefix_A = true and string::length(Attr:prefix) > 0 and not(Attr:prefix = "xmlns") then
                NsListToRenderM:value := [ns(Attr:prefix, Attr:namespaceURI) | NsListToRenderM:value],
                NewPrefixesInScopeM:value := [ns(Attr:prefix, Attr:namespaceURI) | NewPrefixesInScopeM:value]
            elseif Attr:prefix = "xmlns" and list::exists(inclusiveNamespaces, { (Elem) :- Elem = Attr:baseName }) then
                if Attr:nodeValue = comDomains::string(NodeValue) then
                    NsListToRenderM:value := [ns(Attr:baseName, NodeValue) | NsListToRenderM:value]
                end if
            end if
        end foreach,
        NsListToRenderM:value :=
            list::sortBy(
                { (Left, Right) = CompareResult :-
                    Left = ns(NS_L, NsURI_L),
                    Right = ns(NS_R, NsURI_R),
                    CompareResult = compare(string::concat(NS_L, NsURI_L), string::concat(NS_R, NsURI_R))
                },
                NsListToRenderM:value),
        NSLocal = formatNameSpaces(NsListToRenderM:value, ""),
        NewPrefixesInScope = NewPrefixesInScopeM:value,
        NewDefaultNamespace = NewDefaultNamespaceM:value,
        !.

    renderAttributes(Node) = Attributes :-
        AttrList = varM{iXMLDOMNode*}::new([]),
        foreach Idx = std::iterate(Node:attributes:length) do
            Attr = Node:attributes:get_Item(Idx),
            if not(_ = string::search(Attr:nodeName, "xmlns")) then
                AttrList:value := [Attr | AttrList:value]
            end if
        end foreach,
        AttrListSorted = list::sortBy({ (Left, Right) = compare(Left:nodeName, Right:nodeName) }, AttrList:value),
        Attributes = formatAttributes(AttrListSorted, "").

    formatNamespaces([], Buff) = Buff :-
        !.

    formatNamespaces([ns(NS, NsURI) | T], Buff) = formatNamespaces(T, Next) :-
        if NS = "" then
            NsDecl = string::format("xmlns=\"%\"", NsURI)
        else
            NsDecl = string::format("xmlns:%=\"%\"", NS, NsURI)
        end if,
        Next = string::concat(Buff, " ", NsDecl).

    formatAttributes([], Buff) = Buff :-
        !.

    formatAttributes([H | T], Buff) = formatAttributes(T, Next) :-
        if H:nodeValue = comDomains::string(NodeValue) then
            Attr = string::format("%=\"%\"", H:nodeName, NodeValue),
            Next = string::concat(Buff, " ", Attr)
        else
            Next = Buff
        end if.

end implement xmlC14n
