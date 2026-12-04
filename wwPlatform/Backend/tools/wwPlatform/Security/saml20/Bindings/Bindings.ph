#requires @"tools\wwPlatform\Security\saml20\Bindings\Bindings.pack"

% publicly used packages
#include @"pfc\collection\collection.ph"
#include @"pfc\core.ph"
#include @"pfc\stream\stream.ph"
#include @"tools\wwPlatform\Security\x509certificates\x509certificates.ph"

% exported interfaces
#include @"tools\wwPlatform\Security\saml20\Bindings\postBindingBuilder.i"
#include @"tools\wwPlatform\Security\saml20\Bindings\postBindingParser.i"
#include @"tools\wwPlatform\Security\saml20\Bindings\redirectBindingBuilder.i"
#include @"tools\wwPlatform\Security\saml20\Bindings\redirectBindingParser.i"
#include @"tools\wwPlatform\Security\saml20\Bindings\soapBindingParser.i"

% exported classes
#include @"tools\wwPlatform\Security\saml20\Bindings\artifactBindingConstants.cl"
#include @"tools\wwPlatform\Security\saml20\Bindings\bindingConstants.cl"
#include @"tools\wwPlatform\Security\saml20\Bindings\postBindingBuilder.cl"
#include @"tools\wwPlatform\Security\saml20\Bindings\postBindingParser.cl"
#include @"tools\wwPlatform\Security\saml20\Bindings\redirectBindingBuilder.cl"
#include @"tools\wwPlatform\Security\saml20\Bindings\redirectBindingParser.cl"
#include @"tools\wwPlatform\Security\saml20\Bindings\soapBindingParser.cl"
#include @"tools\wwPlatform\Security\saml20\Bindings\soapConstants.cl"


