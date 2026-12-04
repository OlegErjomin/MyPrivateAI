#requires @"tools\wwPlatform\Security\x509certificates\x509certificates.pack"
% publicly used packages
#include @"pfc\windowsApi\crypt_api\crypt_api.ph"
#include @"tools\wwPlatform\Security\x509certificates\x509certificates.ph"
#include @"pfc\windowsApi\time_api\time_api.ph"
#include @"pfc\memory\memory.ph"
#include @"pfc\core.ph"

% exported interfaces
#include @"tools\wwPlatform\Security\x509certificates\x509Store.i"

% exported classes
#include @"tools\wwPlatform\Security\x509certificates\x509api_native.cl"
#include @"tools\wwPlatform\Security\x509certificates\x509Store.cl"
