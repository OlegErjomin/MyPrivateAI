% Copyright PDC

implement saml20AuthnRequest
    open core, saml_schema_protocol_2_0\saml

facts
    requestID : string := "".
    saml20Config : federationConfig\sAML20Federation := erroneous.
    authnRequest : saml_schema_protocol_2_0\samlp\authnRequestType := erroneous.

clauses
    new(Config) :-
        saml20Config := Config,
        authnRequest := saml_schema_protocol_2_0\samlp\authnRequestType::new(),
        authnRequest:version := saml20Constants::version,
        authnRequest:iD := string::format("id%", saml20utils::guidToHex(guid::create())),
        requestID := authnRequest:iD,
        % ???
        %NameID:sPProvidedID := SPID,
        if some(SPID) = saml20Config:serviceProvider:id then
            authnRequest:issuer := some(nameIDType::new(SPID)),
            NameIDPolicy = saml_schema_protocol_2_0\samlp\nameIdPolicyType::new(),
            %NameIDPolicy:allowCreate:=some(true),
            %NameIDPolicy:format:=some("urn:oasis:names:tc:SAML:1.1:nameid-format:emailAddress"),
            authnRequest:nameIDPolicy := NameIDPolicy,
            % For XML serializer the DateTime format must be yyyy-MM-ddTHH:mm:ss
            Now = time::now(),
            authnRequest:issueInstant := saml20utils::formatDateXML(Now),
            AudienceRestrictions = audienceRestrictionType::new([SPID]),
            AudienceChoice = \saml_schema_protocol_2_0\repository::saml_conditionsType_audienceRestriction(AudienceRestrictions),
            Conditions = conditionsType::new(),
            Conditions:choice := [AudienceChoice],
            authnRequest:conditions := some(Conditions)
        else
            exception::raise_error("The Service Provider is not defined")
        end if.

clauses
    setDestination(Dest) :-
        authnRequest:destination := Dest.

    setIsPassive(IsPassive) :-
        authnRequest:isPassive := IsPassive.

    setForceAuthn(Force) :-
        authnRequest:forceAuthn := Force.

    setProtocolBinding(Binding) :-
        authnRequest:protocolBinding := Binding.

clauses
    getXML() = XMLString :-
        XMLString = saml_schema_protocol_2_0\saml_schema_protocol_2_0_toXmlDom::new_samlp_authnRequestType(authnRequest):xml.

end implement saml20AuthnRequest
