% Copyright PDC

interface saml20ServiceProvider

predicates
    start : (httpServerApi\session Session, string BaseUrl).
    %@short Starts the service provider. Opens the endpoints (request queues), specified in Federation Config.
    %@end
    shutdown : ().
    %@short Stops the service provider. Closes all open request queues.
    %@end
    getEndPointHandler : (federationConfig\repository::endPointType) -> httpServerApi\requestHandler Handler.
    %@short return endpoint handler
    %@end

end interface saml20ServiceProvider
