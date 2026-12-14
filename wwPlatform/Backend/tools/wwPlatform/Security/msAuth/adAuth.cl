% Copyright PDC
%
% @short Implements User Store in Active Directory
% @end
%

namespace wwPlatform

class adAuth : msAuth

constructors
    new : (string Name, string LDAPServer, string LDAPPath, string UserName, string Password).
    % @short Create connection to AD directory service
    % #Name - the name of user store
    % #LDAPServer - the address of AD server
    % #LDAPPath - the path to AD OU with user accounts
    % #UserName - User name to connect to AD
    % #Password - Password to connect to AD
    % @end

end class adAuth
