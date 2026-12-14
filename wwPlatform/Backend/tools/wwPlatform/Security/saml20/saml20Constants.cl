% Copyright PDC

class saml20Constants

constants
    version = "2.0".
    assertion = "urn:oasis:names:tc:SAML:2.0:assertion".
    %@short The XML namespace of the SAML 2.0 assertion schema.
    %@end
    protocol = "urn:oasis:names:tc:SAML:2.0:protocol".
    %@short The XML namespace of the SAML 2.0 protocol schema
    %@end
    metadata = "urn:oasis:names:tc:SAML:2.0:metadata".
    %@short The XML namespace of the SAML 2.0 metadata schema
    %@end
    saml_namespaces : string* = [assertion, protocol, metadata].
    %@short All the namespaces defined and reserved by the SAML 2.0 standard
    %@end
    xmldsig = "http://www.w3.org/2000/09/xmldsig#".
    %@short The XML namespace of XmlDSig
    %@end
    xenc = "http://www.w3.org/2001/04/xmlenc#".
    %@short The XML namespace of XmlEnc
    %@end
    defaultnameidformat = "urn:oasis:names:tc:SAML:1.0:nameid-format:unspecified".
    %@short The default value of the Format property for a NameID element
    %@end
    metadata_mimetype = "application/samlmetadata+xml".
    %@short The mime type that must be used when publishing a metadata document.
    %@end
    dksaml20_claimtype_prefix = "dksaml20/".
    % A mandatory prefix for translating arbitrary saml2.0 claim names to saml1.1 attributes
    % Name Identifiers Formats
    % ------------------------
    nameidFormat_Unspecified = "urn:oasis:names:tc:SAML:1.1:nameid-format:unspecified".
    %@short urn for Unspecified name identifier format
    %@end
    nameidFormat_Email = "urn:oasis:names:tc:SAML:1.1:nameid-format:emailAddress".
    %@short urn for Email name identifier format
    %@end
    nameidFormat_X509SubjectName = "urn:oasis:names:tc:SAML:1.1:nameid-format:X509SubjectName".
    %@short urn for X509SubjectName name identifier format
    %@end
    nameidFormat_Windows = "urn:oasis:names:tc:SAML:1.1:nameid-format:WindowsDomainQualifiedName".
    %@short urn for Windows name identifier format
    %@end
    nameidFormat_Kerberos = "urn:oasis:names:tc:SAML:2.0:nameid-format:kerberos".
    %@short urn for Kerberos name identifier format
    %@end
    nameidFormat_Entity = "urn:oasis:names:tc:SAML:2.0:nameid-format:entity".
    %@short urn for Entity name identifier format
    %@end
    nameidFormat_Persistent = "urn:oasis:names:tc:SAML:2.0:nameid-format:persistent".
    %@short urn for Persistent name identifier format
    %@end
    nameidFormat_Transient = "urn:oasis:names:tc:SAML:2.0:nameid-format:transient".
    %@short urn for Transient name identifier format
    %@end
    % Protocol Bindings
    % -----------------
    binding_HTTP_Redirect = "urn:oasis:names:tc:SAML:2.0:bindings:HTTP-Redirect".
    %@short HTTP Redirect protocol binding
    %@end
    binding_HTTP_Post = "urn:oasis:names:tc:SAML:2.0:bindings:HTTP-POST".
    %@short HTTP Post protocol binding
    %@end
    binding_HTTP_Artifact = "urn:oasis:names:tc:SAML:2.0:bindings:HTTP-Artifact".
    %@short HTTP Artifact protocol binding
    %@end
    binding_HTTP_SOAP = "urn:oasis:names:tc:SAML:2.0:bindings:SOAP".
    %@short HTTP SOAP  protocol binding
    %@end
    holderOfKey = "urn:oasis:names:tc:SAML:2.0:cm:holder-of-key".
    %@short Holder of key confirmation method
    %@end
    % Logout reasons
    % --------------
    logoutReason_User = "urn:oasis:names:tc:SAML:2.0:logout:user".
    %@short Specifies that the message is being sent because the principal wishes to terminate the indicated session
    %@end
    logoutReason_Admin = "urn:oasis:names:tc:SAML:2.0:logout:admin".
    %@short Specifies that the message is being sent because an administrator wishes to terminate the indicated
    % session for that principal
    %@end
    % Status codes
    % ------------
    status_Success = "urn:oasis:names:tc:SAML:2.0:status:Success".
    %@short The request succeeded.
    %@end
    status_Requester = "urn:oasis:names:tc:SAML:2.0:status:Requester".
    %@short The request could not be performed due to an error on the part of the requester.
    %@end
    status_Responder = "urn:oasis:names:tc:SAML:2.0:status:Responder".
    %@short The request could not be performed due to an error on the part of the SAML responder or SAML authority.
    %@end
    status_VersionMismatch = "urn:oasis:names:tc:SAML:2.0:status:VersionMismatch".
    %@short The SAML responder could not process the request because the version of the request message was incorrect.
    %@end
    status_AuthnFailed = "urn:oasis:names:tc:SAML:2.0:status:AuthnFailed".
    %@short The responding provider was unable to successfully authenticate the principal.
    %@end
    status_InvalidAttrNameOrValue = "urn:oasis:names:tc:SAML:2.0:status:InvalidAttrNameOrValue".
    %@short Unexpected or invalid content was encountered within a &lt.saml:Attribute&gt. or &lt.saml:AttributeValue&gt. element.
    %@end
    status_InvalidNameIdPolicy = "urn:oasis:names:tc:SAML:2.0:status:InvalidNameIDPolicy".
    %@short The responding provider cannot or will not support the requested name identifier policy.
    %@end
    status_NoAuthnContext = "urn:oasis:names:tc:SAML:2.0:status:NoAuthnContext".
    %@short The specified authentication context requirements cannot be met by the responder.
    %@end
    status_NoAvailableIDP = "urn:oasis:names:tc:SAML:2.0:status:NoAvailableIDP".
    %@short Used by an intermediary to indicate that none of the supported identity provider &lt.Loc&gt. elements in an
    % &lt.IDPList&gt. can be resolved or that none of the supported identity providers are available.
    %@end
    status_NoPassive = "urn:oasis:names:tc:SAML:2.0:status:NoPassive".
    %@short Indicates the responding provider cannot authenticate the principal passively, as has been requested.
    %@end
    status_NoSupportedIDP = "urn:oasis:names:tc:SAML:2.0:status:NoSupportedIDP".
    %@short Used by an intermediary to indicate that none of the identity providers in an &lt.IDPList&gt. are
    % supported by the intermediary.
    %@end
    status_PartialLogout = "urn:oasis:names:tc:SAML:2.0:status:PartialLogout".
    %@short Used by a session authority to indicate to a session participant that it was not able to propagate logout
    % to all other session participants.
    %@end
    status_ProxyCountExceeded = "urn:oasis:names:tc:SAML:2.0:status:ProxyCountExceeded".
    %@short Indicates that a responding provider cannot authenticate the principal directly and is not permitted to
    % proxy the request further.
    %@end
    status_RequestDenied = "urn:oasis:names:tc:SAML:2.0:status:RequestDenied".
    %@short  The SAML responder or SAML authority is able to process the request but has chosen not to respond.
    % This status code MAY be used when there is concern about the security context of the request
    % message or the sequence of request messages received from a particular requester.
    %@end
    status_RequestUnsupported = "urn:oasis:names:tc:SAML:2.0:status:RequestUnsupported".
    %@short The SAML responder or SAML authority does not support the request.
    %@end
    status_RequestVersionDeprecated = "urn:oasis:names:tc:SAML:2.0:status:RequestVersionDeprecated".
    %@short The SAML responder cannot process any requests with the protocol version specified in the request.
    %@end
    status_RequestVersionTooHigh = "urn:oasis:names:tc:SAML:2.0:status:RequestVersionTooHigh".
    %@short The SAML responder cannot process the request because the protocol version specified in the
    % request message is a major upgrade from the highest protocol version supported by the responder.
    %@end
    status_RequestVersionTooLow = "urn:oasis:names:tc:SAML:2.0:status:RequestVersionTooLow".
    %@short The SAML responder cannot process the request because the protocol version specified in the
    % request message is too low.
    %@end
    status_ResourceNotRecognized = "urn:oasis:names:tc:SAML:2.0:status:ResourceNotRecognized".
    %@short The resource value provided in the request message is invalid or unrecognized.
    %@end
    status_TooManyResponses = "urn:oasis:names:tc:SAML:2.0:status:TooManyResponses".
    %@short The response message would contain more elements than the SAML responder is able to return.
    %@end
    status_UnknownAttrProfile = "urn:oasis:names:tc:SAML:2.0:status:UnknownAttrProfile".
    %@short An entity that has no knowledge of a particular attribute profile has been presented with an attribute
    % drawn from that profile.
    %@end
    status_UnknownPrincipal = "urn:oasis:names:tc:SAML:2.0:status:UnknownPrincipal".
    %@short The responding provider does not recognize the principal specified or implied by the request.
    %@end
    status_UnsupportedBinding = "urn:oasis:names:tc:SAML:2.0:status:UnsupportedBinding".
    %@short The SAML responder cannot properly fulfill the request using the protocol binding specified in the request.
    %@end

end class saml20Constants
