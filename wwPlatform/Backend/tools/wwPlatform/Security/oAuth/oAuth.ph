#requires @"tools\wwPlatform\Security\oAuth\oAuth.pack"

% publicly used packages
#include @"pfc\web\json\json.ph"

% exported interfaces
#include @"tools\wwPlatform\Security\oAuth\oAuth.i"
#include @"tools\wwPlatform\Security\oAuth\userProfile.i"

% exported classes
#include @"tools\wwPlatform\Security\oAuth\authFacebook.cl"
#include @"tools\wwPlatform\Security\oAuth\authGoogle.cl"
#include @"tools\wwPlatform\Security\oAuth\authOpenID.cl"
#include @"tools\wwPlatform\Security\oAuth\oAuth.cl"
#include @"tools\wwPlatform\Security\oAuth\userProfile.cl"


