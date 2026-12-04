% Copyright PDC

implement saml20LogoutRequest
    open core, saml_schema_protocol_2_0\saml

facts
    saml20Config : federationConfig\sAML20Federation := erroneous.
    logoutRequest : saml_schema_protocol_2_0\samlp\logoutRequestType := erroneous.
    requestID : string := erroneous.

clauses
    new(Config) :-
        saml20Config := Config,
        logoutRequest := saml_schema_protocol_2_0\samlp\logoutRequestType::new(),
        logoutRequest:version := saml20Constants::version,
        logoutRequest:iD := string::format("id%", saml20utils::guidToHex(guid::create())),
        requestID := logoutRequest:iD,
        logoutRequest:reason := some(saml20Constants::logoutReason_User),
        logoutRequest:consent := some("urn:oasis:names:tc:SAML:2.0:consent:unspecified"),
        if some(SPID) = saml20Config:serviceProvider:id then
            logoutRequest:issuer := some(nameIDType::new(SPID)),
            % For XML serializer the DateTime format must be yyyy-MM-ddTHH:mm:ss
            Now = time::now(),
            logoutRequest:issueInstant := saml20utils::formatDateXML(Now)
        else
            exception::raise_error("The Service Provider is not defined")
        end if.

clauses
    setDestination(Dest) :-
        logoutRequest:destination := Dest.

    setSession(Sessions) :-
        logoutRequest:sessionIndex := Sessions.

    setSubjectToLogout(Subject) :-
        tuple(NameIDFormat, NameIDValue) = toTerm(Subject),
        NameID = saml_schema_protocol_2_0\saml\nameIDType::new(NameIDValue),
        NameID:format := some(NameIDFormat),
        logoutRequest:seq_choice1 := saml_schema_protocol_2_0\repository::samlp_logoutRequestType_choice1_nameID(NameID).
        /*
c
<ns1:LogoutRequest xmlns:ns1="urn:oasis:names:tc:SAML:2.0:protocol"
ID="id5B2DB09EB4841CB829AD0FDC245738F"
 xmlns:ns2="http://www.w3.org/2001/XMLSchema-instance"
 Version="2.0"
 IssueInstant="2015-09-21T16:20:01Z"
 Destination="https://alamgir.pdc.spb.su/adfs/ls/"
 Consent="urn:oasis:names:tc:SAML:2.0:consent:unspecified"
 Reason="urn:oasis:names:tc:SAML:2.0:logout:user"
 xmlns:ns3="urn:oasis:names:tc:SAML:2.0:assertion">
 <ns3:Issuer>https://oemac.pdc.spb.su</ns3:Issuer>
 <ns3:NameID Format="urn:oasis:names:tc:SAML:1.1:nameid-format:emailAddress">OE@pdc.spb.su</ns3:NameID>
 <ns1:SessionIndex>_116becbc-04f9-4085-8047-6f0ee8165236</ns1:SessionIndex>
 </ns1:LogoutRequest>
*/

clauses
    getXML() = XMLString :-
        XMLString = saml_schema_protocol_2_0\saml_schema_protocol_2_0_toXmlDom::new_samlp_logoutRequestType(logoutRequest):xml.

end implement saml20LogoutRequest
