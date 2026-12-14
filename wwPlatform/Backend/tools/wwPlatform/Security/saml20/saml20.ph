#requires @"tools\wwPlatform\Security\saml20\saml20.pack"

% publicly used packages
#include @"pfc\web\http\httpServerApi\requestQueue\requestQueue.ph"
#include @"pfc\web\http\httpServerApi\session\session.ph"
#include @"pfc\core.ph"
#include @"pfc\multiThread\threadpool\threadpool.ph"
#include @"pfc\time\time.ph"
#include @"pfc\web\http\httpServerApi\httpServerApi.ph"
#include @"pfc\windowsApi\msXML_api\msXML_DOM_api\import\msxml_DOM_api_import.ph"
#include @"tools\wwPlatform\Security\saml20\Config\federationConfig.ph"
#include @"tools\wwPlatform\Security\x509certificates\x509certificates.ph"

% exported interfaces
#include @"tools\wwPlatform\Security\saml20\saml20AuthnRequest.i"
#include @"tools\wwPlatform\Security\saml20\saml20LogoutRequest.i"
#include @"tools\wwPlatform\Security\saml20\saml20MetadataDocument.i"
#include @"tools\wwPlatform\Security\saml20\saml20ServiceProvider.i"
#include @"tools\wwPlatform\Security\saml20\xmlC14n.i"

% exported classes
#include @"tools\wwPlatform\Security\saml20\saml20AuthnRequest.cl"
#include @"tools\wwPlatform\Security\saml20\saml20Constants.cl"
#include @"tools\wwPlatform\Security\saml20\saml20LogoutRequest.cl"
#include @"tools\wwPlatform\Security\saml20\saml20MetadataDocument.cl"
#include @"tools\wwPlatform\Security\saml20\saml20ServiceProvider.cl"
#include @"tools\wwPlatform\Security\saml20\saml20utils.cl"
#include @"tools\wwPlatform\Security\saml20\signedXML.cl"
#include @"tools\wwPlatform\Security\saml20\xmlC14n.cl"
#include @"tools\wwPlatform\Security\saml20\xmlEncConstants.cl"


