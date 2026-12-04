% Copyright Prolog Development Center A/S.

class mailSupport

properties
    welcome_email_template : string.
    welcome_new_pw_email_template : string.
    logininfo_email_template : string.
    password_reset_email_template : string.

predicates
    init : (odbcConnection ODBCConnection).
    sendMessage : (string TemplateFileName, string* To, string* Cc, string From, string Subject, mapM{string, string} Subst).

end class mailSupport
