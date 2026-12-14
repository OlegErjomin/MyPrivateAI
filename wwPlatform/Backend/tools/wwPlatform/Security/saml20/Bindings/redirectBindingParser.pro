% Copyright PDC

implement redirectBindingParser
    open core, pfc\web\xmlSupport2\xmlSupport, saml_schema_protocol_2_0

facts
    response : string := "".

clauses
    processLogout() = Assertions :-
        ResponseBin = cryptography::base64_decode(response),
        ResponseByteStream = saml20utils::inflate(ResponseBin),
        ResponseUTF8 = uncheckedConvert(string8, convert(pointer, ResponseByteStream)),
        Response = string8::fromUtf8(ResponseUTF8),
        if XmlDoc = tryLoadXML(Response) then
            ResponseObject = saml_schema_protocol_2_0_fromXmlDom::new():fromXmlDomElem_samlp_statusResponseType(XmlDoc:documentElement),
            %checkStatus (ResponseObject:status),
            %!,
            Assertions = getInResponseAssertion(ResponseObject)
        else
            fail
        end if.

class predicates
    getInResponseAssertion : (samlp\statusResponseType ResponseObject) -> mapM{string, string*}.
clauses
    getInResponseAssertion(ResponseObject) = Assertions :-
        Assertions = mapM_redBlack{string, string*}::new(),
        if some(InresonseTo) = ResponseObject:inResponseTo then
            Assertions:set("inResponseTo", [InresonseTo])
        end if.

end implement redirectBindingParser
