% Copyright PDC
%
% @short Implementation of User Store for Windows NT authentication type
% @end

namespace wwPlatform

class ntAuth : msAuth
    open core

constructors
    new : (string Name, string Domain).
    %@short Creates the instance of the user store and connects it to specific Windows Domain
    %#Name - the name of User Store
    %@Domain - Windows NT Domain
    %@end

predicates
    convertSidStringToHex : (string SringSid) -> string SidHex.
    %@short Converts SID from string representation in to string Hex format
    %@end

predicates
    getUserNameAndDomain : (string Login) -> tuple{string Domain, string UserName}.
    %@short Extracts User Name and Domain from the string that user specified at Logon page/form
    %@detail The following forms of Login string are allowed
    % <DOMAIN>\<UserName> - converntional NT login string with SAM account name
    % <DOMAIN>/<UserName> - with another from of slash sign
    % userName@domain - user Principal Name
    % UserName - Domain Name is skipped. This case the default Domain name of the provider will be used.
    %#Login - login string as described above
    %@end

end class ntAuth
