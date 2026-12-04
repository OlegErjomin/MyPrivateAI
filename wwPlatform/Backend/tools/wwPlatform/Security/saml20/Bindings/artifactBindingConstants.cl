% Copyright PDC

class artifactBindingConstants
    open core

constants
    soapAction = "http://www.oasis-open.org/committees/security".
    %@short Soap action
    %@end
    artifactTypeCode : integer16 = 0x0004.
    %@short Default type code
    %@end
    artifactQueryStringName = "SAMLart".
    %@short Artifact query string name
    %@end
    artifactResolve = "ArtifactResolve".
    %@short Name of artifact resolve
    %@end
    artifactResponse = "ArtifactResponse".
    %@short Name of artifact response
    %@end

end class artifactBindingConstants
