% Copyright PDC

namespace wwPlatform

class mailSupport

predicates
    init : (odbcConnection ODBCConnection).
    sendMessage : (string Template, string* To, string* Cc, string From, string Subject, map{string, string} Subst).
    sendEmailMessage : (string TemplateFileName, string* To, string* Cc, string From, string MailServer, boolean Authenticate, string UserName,
        string Password, integer SMTPPort, string Subject, map{string, string} Subst).

end class mailSupport
