#requires @"tools\wwPlatform\Security\sessionStore\sessionStore.pack"
% publicly used packages
#include @"tools\wwPlatform\Security\userStore\userStore.ph"
#include @"pfc\odbc\Odbc.ph"
#include @"pfc\core.ph"
#include @"pfc\cryptography\nCryptKey\nCryptKey.ph"

% exported interfaces
% exported classes
#include @"tools\wwPlatform\Security\sessionStore\sessionStore.cl"
#include @"tools\wwPlatform\Security\sessionStore\jwt.cl"
